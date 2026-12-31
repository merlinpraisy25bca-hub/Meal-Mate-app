from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.deps import get_current_user
from app.db.database import get_db
from app.models.models import MealLog, Restaurant, User
from app.schemas.schemas import RestaurantCreate, RestaurantOut, RestaurantUpdate

router = APIRouter(prefix="/restaurants", tags=["restaurants"])


def _to_restaurant_out(db: Session, restaurant: Restaurant) -> RestaurantOut:
    stats = db.execute(
        select(
            func.count(MealLog.id),
            func.avg(MealLog.overall_rating),
        ).where(MealLog.restaurant_id == restaurant.id)
    ).one()
    visit_count = int(stats[0] or 0)
    avg_rating = round(float(stats[1]), 2) if stats[1] is not None else None
    return RestaurantOut(
        id=restaurant.id,
        name=restaurant.name,
        cuisine=restaurant.cuisine,
        address=restaurant.address,
        price_tier=restaurant.price_tier,
        is_wishlist=restaurant.is_wishlist,
        created_at=restaurant.created_at,
        visit_count=visit_count,
        avg_rating=avg_rating,
    )


@router.get("", response_model=list[RestaurantOut])
def list_restaurants(
    q: str | None = Query(default=None),
    wishlist: bool | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[RestaurantOut]:
    stmt = select(Restaurant).where(Restaurant.user_id == current_user.id)
    if q:
        pattern = f"%{q.strip()}%"
        stmt = stmt.where(
            Restaurant.name.ilike(pattern) | Restaurant.cuisine.ilike(pattern)
        )
    if wishlist is not None:
        stmt = stmt.where(Restaurant.is_wishlist == wishlist)
    stmt = stmt.order_by(Restaurant.name.asc())
    restaurants = db.scalars(stmt).all()
    return [_to_restaurant_out(db, r) for r in restaurants]


@router.post("", response_model=RestaurantOut, status_code=status.HTTP_201_CREATED)
def create_restaurant(
    payload: RestaurantCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> RestaurantOut:
    restaurant = Restaurant(user_id=current_user.id, **payload.model_dump())
    db.add(restaurant)
    db.commit()
    db.refresh(restaurant)
    return _to_restaurant_out(db, restaurant)


@router.get("/{restaurant_id}", response_model=RestaurantOut)
def get_restaurant(
    restaurant_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> RestaurantOut:
    restaurant = db.scalar(
        select(Restaurant).where(
            Restaurant.id == restaurant_id,
            Restaurant.user_id == current_user.id,
        )
    )
    if restaurant is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Restaurant not found")
    return _to_restaurant_out(db, restaurant)


@router.patch("/{restaurant_id}", response_model=RestaurantOut)
def update_restaurant(
    restaurant_id: int,
    payload: RestaurantUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> RestaurantOut:
    restaurant = db.scalar(
        select(Restaurant).where(
            Restaurant.id == restaurant_id,
            Restaurant.user_id == current_user.id,
        )
    )
    if restaurant is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Restaurant not found")

    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(restaurant, field, value)

    db.commit()
    db.refresh(restaurant)
    return _to_restaurant_out(db, restaurant)
