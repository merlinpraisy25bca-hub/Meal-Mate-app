import argparse

from sqlalchemy import select

from app.core.security import hash_password
from app.db.database import Base, SessionLocal, engine
from app.models.models import Dish, MealLog, Restaurant, Tag, User


def init_db(seed: bool = False) -> None:
    """Create all SQLite tables and optionally insert sample Meal Mate data."""
    Base.metadata.create_all(bind=engine)
    if not seed:
        return

    with SessionLocal() as db:
        existing = db.scalar(select(User).where(User.email == "demo@mealmate.app"))
        if existing is not None:
            return

        demo_user = User(
            email="demo@mealmate.app",
            password_hash=hash_password("demo1234"),
            display_name="Demo Foodie",
        )
        db.add(demo_user)
        db.flush()

        noodle_house = Restaurant(
            user_id=demo_user.id,
            name="Noodle House",
            cuisine="Ramen",
            address="123 Market St",
            price_tier=2,
        )
        bistro = Restaurant(
            user_id=demo_user.id,
            name="Olive & Vine",
            cuisine="Mediterranean",
            address="45 Oak Ave",
            price_tier=3,
            is_wishlist=True,
        )
        db.add_all([noodle_house, bistro])
        db.flush()

        cozy_tag = Tag(name="cozy")
        ramen_tag = Tag(name="ramen")
        db.add_all([cozy_tag, ramen_tag])
        db.flush()

        meal = MealLog(
            user_id=demo_user.id,
            restaurant_id=noodle_house.id,
            meal_type="Dinner",
            overall_rating=4.5,
            total_cost=26.50,
            notes="Rich tonkotsu broth and quick counter service.",
            dishes=[
                Dish(
                    name="Tonkotsu Ramen",
                    rating=5.0,
                    price=18.00,
                    would_order_again=True,
                ),
                Dish(
                    name="Pork Gyoza",
                    rating=4.0,
                    price=8.50,
                    would_order_again=True,
                ),
            ],
            tags=[cozy_tag, ramen_tag],
        )
        db.add(meal)
        db.commit()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Initialize Meal Mate SQLite database.")
    parser.add_argument("--seed", action="store_true", help="Insert demo user and meal data.")
    args = parser.parse_args()
    init_db(seed=args.seed)
    print("Meal Mate SQLite database initialized.")
