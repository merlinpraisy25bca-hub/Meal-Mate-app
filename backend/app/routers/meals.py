import uuid
from datetime import datetime, timezone
from pathlib import Path

from fastapi import APIRouter, Depends, File, Form, HTTPException, Query, UploadFile, status
from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.core.config import settings
from app.core.deps import get_current_user
from app.db.database import get_db
from app.models.models import Dish, MealLog, Photo, Restaurant, Tag, User
from app.schemas.schemas import MealLogCreate, MealLogOut, MealLogUpdate, PhotoOut

router = APIRouter(prefix="/meals", tags=["meals"])


def _get_or_create_tags(db: Session, tag_names: list[str]) -> list[Tag]:
    cleaned = []
    seen = set()
    for raw in tag_names:
        name = raw.strip().lower()
        if name and name not in seen:
            seen.add(name)
            cleaned.append(name)

    tags: list[Tag] = []
    for name in cleaned:
        tag = db.scalar(select(Tag).where(Tag.name == name))
        if tag is None:
            tag = Tag(name=name)
            db.add(tag)
            db.flush()
        tags.append(tag)
    return tags


def _serialize_meal(meal: MealLog) -> MealLogOut:
    return MealLogOut(
        id=meal.id,
        restaurant_id=meal.restaurant_id,
        restaurant_name=meal.restaurant.name if meal.restaurant else "",
        restaurant_cuisine=meal.restaurant.cuisine if meal.restaurant else "",
        visited_at=meal.visited_at,
        meal_type=meal.meal_type,
        overall_rating=meal.overall_rating,
        total_cost=meal.total_cost,
        notes=meal.notes,
        created_at=meal.created_at,
        dishes=meal.dishes,
        photos=meal.photos,
        tags=meal.tags,
    )


def _get_owned_meal(db: Session, meal_id: int, user_id: int) -> MealLog:
    meal = db.scalar(
        select(MealLog)
        .options(
            joinedload(MealLog.restaurant),
            joinedload(MealLog.dishes),
            joinedload(MealLog.photos),
            joinedload(MealLog.tags),
        )
        .where(MealLog.id == meal_id, MealLog.user_id == user_id)
    )
    if meal is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Meal log not found")
    return meal


@router.get("", response_model=list[MealLogOut])
def list_meals(
    q: str | None = Query(default=None),
    cuisine: str | None = Query(default=None),
    meal_type: str | None = Query(default=None),
    min_rating: float | None = Query(default=None, ge=1.0, le=5.0),
    tag: str | None = Query(default=None),
    restaurant_id: int | None = Query(default=None),
    sort_by: str = Query(
        default="date_desc",
        pattern="^(date_desc|date_asc|rating_desc|rating_asc|restaurant_asc|restaurant_desc)$",
    ),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[MealLogOut]:
    stmt = (
        select(MealLog)
        .join(Restaurant)
        .options(
            joinedload(MealLog.restaurant),
            joinedload(MealLog.dishes),
            joinedload(MealLog.photos),
            joinedload(MealLog.tags),
        )
        .where(MealLog.user_id == current_user.id)
    )

    if restaurant_id is not None:
        stmt = stmt.where(MealLog.restaurant_id == restaurant_id)
    if cuisine:
        stmt = stmt.where(Restaurant.cuisine.ilike(f"%{cuisine.strip()}%"))
    if meal_type:
        stmt = stmt.where(MealLog.meal_type.ilike(meal_type.strip()))
    if min_rating is not None:
        stmt = stmt.where(MealLog.overall_rating >= min_rating)
    if tag:
        stmt = stmt.where(MealLog.tags.any(Tag.name == tag.strip().lower()))
    if q:
        pattern = f"%{q.strip()}%"
        stmt = stmt.where(
            Restaurant.name.ilike(pattern)
            | MealLog.notes.ilike(pattern)
            | MealLog.dishes.any(Dish.name.ilike(pattern))
        )

    order_map = {
        "date_desc": MealLog.visited_at.desc(),
        "date_asc": MealLog.visited_at.asc(),
        "rating_desc": MealLog.overall_rating.desc(),
        "rating_asc": MealLog.overall_rating.asc(),
        "restaurant_asc": Restaurant.name.asc(),
        "restaurant_desc": Restaurant.name.desc(),
    }
    stmt = stmt.order_by(order_map[sort_by], MealLog.visited_at.desc()).offset(offset).limit(limit)
    meals = db.scalars(stmt).unique().all()
    return [_serialize_meal(m) for m in meals]


@router.post("", response_model=MealLogOut, status_code=status.HTTP_201_CREATED)
def create_meal(
    payload: MealLogCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> MealLogOut:
    restaurant = db.scalar(
        select(Restaurant).where(
            Restaurant.id == payload.restaurant_id,
            Restaurant.user_id == current_user.id,
        )
    )
    if restaurant is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Restaurant not found")

    meal = MealLog(
        user_id=current_user.id,
        restaurant_id=payload.restaurant_id,
        visited_at=payload.visited_at or datetime.now(timezone.utc),
        meal_type=payload.meal_type,
        overall_rating=payload.overall_rating,
        total_cost=payload.total_cost,
        notes=payload.notes,
        dishes=[Dish(**d.model_dump()) for d in payload.dishes],
        tags=_get_or_create_tags(db, payload.tags),
    )
    db.add(meal)
    db.commit()
    return _serialize_meal(_get_owned_meal(db, meal.id, current_user.id))


@router.get("/{meal_id}", response_model=MealLogOut)
def get_meal(
    meal_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> MealLogOut:
    return _serialize_meal(_get_owned_meal(db, meal_id, current_user.id))


@router.put("/{meal_id}", response_model=MealLogOut)
def update_meal(
    meal_id: int,
    payload: MealLogUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> MealLogOut:
    meal = _get_owned_meal(db, meal_id, current_user.id)

    if payload.restaurant_id is not None:
        restaurant = db.scalar(
            select(Restaurant).where(
                Restaurant.id == payload.restaurant_id,
                Restaurant.user_id == current_user.id,
            )
        )
        if restaurant is None:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Restaurant not found")
        meal.restaurant_id = payload.restaurant_id

    for field in ("visited_at", "meal_type", "overall_rating", "total_cost", "notes"):
        value = getattr(payload, field)
        if value is not None:
            setattr(meal, field, value)

    if payload.dishes is not None:
        meal.dishes.clear()
        meal.dishes.extend(Dish(**d.model_dump()) for d in payload.dishes)

    if payload.tags is not None:
        meal.tags = _get_or_create_tags(db, payload.tags)

    db.commit()
    return _serialize_meal(_get_owned_meal(db, meal.id, current_user.id))


@router.delete("/{meal_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_meal(
    meal_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> None:
    meal = _get_owned_meal(db, meal_id, current_user.id)
    for photo in meal.photos:
        file_name = Path(photo.file_path).name
        target = settings.UPLOAD_DIR / file_name
        if target.exists():
            target.unlink(missing_ok=True)
    db.delete(meal)
    db.commit()


@router.post("/{meal_id}/photos", response_model=PhotoOut, status_code=status.HTTP_201_CREATED)
async def upload_meal_photo(
    meal_id: int,
    file: UploadFile = File(...),
    caption: str | None = Form(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> PhotoOut:
    meal = _get_owned_meal(db, meal_id, current_user.id)
    suffix = Path(file.filename or "photo.jpg").suffix.lower() or ".jpg"
    filename = f"{uuid.uuid4().hex}{suffix}"
    destination = settings.UPLOAD_DIR / filename

    content = await file.read()
    destination.write_bytes(content)

    photo = Photo(
        meal_log_id=meal.id,
        file_path=f"/uploads/{filename}",
        caption=caption,
    )
    db.add(photo)
    db.commit()
    db.refresh(photo)
    return PhotoOut.model_validate(photo)
