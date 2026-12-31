from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.deps import get_current_user
from app.db.database import get_db
from app.models.models import Dish, MealLog, Restaurant, User
from app.schemas.schemas import CuisineStat, StatsSummaryOut, TopDishStat

router = APIRouter(prefix="/stats", tags=["stats"])


@router.get("/summary", response_model=StatsSummaryOut)
def get_summary(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> StatsSummaryOut:
    totals = db.execute(
        select(
            func.count(MealLog.id),
            func.coalesce(func.sum(MealLog.total_cost), 0.0),
            func.avg(MealLog.overall_rating),
        ).where(MealLog.user_id == current_user.id)
    ).one()

    total_restaurants = db.scalar(
        select(func.count(Restaurant.id)).where(Restaurant.user_id == current_user.id)
    ) or 0

    cuisine_rows = db.execute(
        select(
            Restaurant.cuisine,
            func.count(MealLog.id).label("visits"),
            func.avg(MealLog.overall_rating).label("avg_rating"),
        )
        .join(MealLog, MealLog.restaurant_id == Restaurant.id)
        .where(MealLog.user_id == current_user.id)
        .group_by(Restaurant.cuisine)
        .order_by(func.count(MealLog.id).desc())
        .limit(5)
    ).all()

    top_dish_rows = db.execute(
        select(Dish.name, Restaurant.name, Dish.rating)
        .join(MealLog, Dish.meal_log_id == MealLog.id)
        .join(Restaurant, MealLog.restaurant_id == Restaurant.id)
        .where(MealLog.user_id == current_user.id)
        .order_by(Dish.rating.desc())
        .limit(5)
    ).all()

    return StatsSummaryOut(
        total_meals=int(totals[0] or 0),
        total_restaurants=int(total_restaurants),
        total_spend=round(float(totals[1] or 0.0), 2),
        avg_rating=round(float(totals[2]), 2) if totals[2] is not None else None,
        top_cuisines=[
            CuisineStat(
                cuisine=row[0],
                visits=int(row[1]),
                avg_rating=round(float(row[2]), 2),
            )
            for row in cuisine_rows
        ],
        top_dishes=[
            TopDishStat(
                dish_name=row[0],
                restaurant_name=row[1],
                rating=float(row[2]),
            )
            for row in top_dish_rows
        ],
    )
