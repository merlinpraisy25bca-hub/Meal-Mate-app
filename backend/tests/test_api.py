import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.db.database import Base, get_db
from app.main import app


@pytest.fixture()
def client():
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    Base.metadata.create_all(bind=engine)

    def override_get_db():
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as c:
        yield c
    app.dependency_overrides.clear()


def test_full_meal_flow(client: TestClient):
    reg = client.post(
        "/api/v1/auth/register",
        json={
            "email": "foodie@example.com",
            "password": "password123",
            "display_name": "Alex",
        },
    )
    assert reg.status_code == 201
    token = reg.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    rest = client.post(
        "/api/v1/restaurants",
        json={
            "name": "Noodle House",
            "cuisine": "Ramen",
            "address": "123 Main St",
            "price_tier": 2,
        },
        headers=headers,
    )
    assert rest.status_code == 201
    rest_id = rest.json()["id"]

    meal = client.post(
        "/api/v1/meals",
        json={
            "restaurant_id": rest_id,
            "meal_type": "Dinner",
            "overall_rating": 4.5,
            "total_cost": 28.5,
            "notes": "Rich broth and fast service.",
            "dishes": [
                {"name": "Tonkotsu Ramen", "rating": 5.0, "price": 18.0, "would_order_again": True}
            ],
            "tags": ["cozy", "ramen"],
        },
        headers=headers,
    )
    assert meal.status_code == 201
    data = meal.json()
    assert data["restaurant_name"] == "Noodle House"
    assert len(data["dishes"]) == 1
    assert len(data["tags"]) == 2

    stats = client.get("/api/v1/stats/summary", headers=headers)
    assert stats.status_code == 200
    assert stats.json()["total_meals"] == 1
    assert stats.json()["total_spend"] == 28.5
