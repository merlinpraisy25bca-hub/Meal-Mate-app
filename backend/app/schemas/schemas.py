from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator

MealTypeLiteral = Literal["Breakfast", "Lunch", "Dinner", "Snack", "Dessert"]


# --- Auth ---
class UserCreate(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    email: EmailStr
    password: str = Field(min_length=6, max_length=128)
    display_name: str = Field(min_length=2, max_length=120)

    @field_validator("display_name")
    @classmethod
    def _non_blank_name(cls, v: str) -> str:
        if not v.strip():
            raise ValueError("Display name cannot be blank")
        return v.strip()


class UserLogin(BaseModel):
    email: EmailStr
    password: str


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    email: EmailStr
    display_name: str
    created_at: datetime


class TokenOut(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserOut


# --- Restaurants ---
class RestaurantBase(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    name: str = Field(min_length=1, max_length=200)
    cuisine: str = Field(default="General", min_length=1, max_length=100)
    address: str | None = Field(default=None, max_length=300)
    price_tier: int = Field(default=2, ge=1, le=4)
    is_wishlist: bool = False


class RestaurantCreate(RestaurantBase):
    pass


class RestaurantUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=200)
    cuisine: str | None = Field(default=None, max_length=100)
    address: str | None = Field(default=None, max_length=300)
    price_tier: int | None = Field(default=None, ge=1, le=4)
    is_wishlist: bool | None = None


class RestaurantOut(RestaurantBase):
    model_config = ConfigDict(from_attributes=True)

    id: int
    created_at: datetime
    visit_count: int = 0
    avg_rating: float | None = None


# --- Dishes & Photos & Tags ---
class DishIn(BaseModel):
    name: str = Field(min_length=1, max_length=200)
    rating: float = Field(ge=1.0, le=5.0)
    price: float | None = Field(default=None, ge=0)
    would_order_again: bool = True
    notes: str | None = None


class DishOut(DishIn):
    model_config = ConfigDict(from_attributes=True)

    id: int


class PhotoOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    file_path: str
    caption: str | None = None


class TagOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str


# --- Meal Logs ---
class MealLogBase(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    restaurant_id: int = Field(gt=0)
    visited_at: datetime | None = None
    meal_type: MealTypeLiteral = "Dinner"
    overall_rating: float = Field(ge=1.0, le=5.0)
    total_cost: float | None = Field(default=None, ge=0)
    notes: str | None = Field(default=None, max_length=2000)


class MealLogCreate(MealLogBase):
    dishes: list[DishIn] = Field(default_factory=list)
    tags: list[str] = Field(default_factory=list)


class MealLogUpdate(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    restaurant_id: int | None = Field(default=None, gt=0)
    visited_at: datetime | None = None
    meal_type: MealTypeLiteral | None = None
    overall_rating: float | None = Field(default=None, ge=1.0, le=5.0)
    total_cost: float | None = Field(default=None, ge=0)
    notes: str | None = Field(default=None, max_length=2000)
    dishes: list[DishIn] | None = None
    tags: list[str] | None = None


class MealLogOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    restaurant_id: int
    restaurant_name: str = ""
    restaurant_cuisine: str = ""
    visited_at: datetime
    meal_type: str
    overall_rating: float
    total_cost: float | None
    notes: str | None
    created_at: datetime
    dishes: list[DishOut] = []
    photos: list[PhotoOut] = []
    tags: list[TagOut] = []


# --- Insights ---
class CuisineStat(BaseModel):
    cuisine: str
    visits: int
    avg_rating: float


class TopDishStat(BaseModel):
    dish_name: str
    restaurant_name: str
    rating: float


class StatsSummaryOut(BaseModel):
    total_meals: int
    total_restaurants: int
    total_spend: float
    avg_rating: float | None
    top_cuisines: list[CuisineStat]
    top_dishes: list[TopDishStat]
