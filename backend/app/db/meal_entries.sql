-- Single-table SQLite schema for storing restaurant meal logs
CREATE TABLE IF NOT EXISTS meal_entries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    restaurant_name VARCHAR(200) NOT NULL,
    food_name VARCHAR(200) NOT NULL,
    meal_date DATE NOT NULL DEFAULT (DATE('now')),
    notes TEXT,
    rating REAL NOT NULL CHECK (rating >= 1.0 AND rating <= 5.0),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS ix_meal_entries_restaurant_name ON meal_entries (restaurant_name);
CREATE INDEX IF NOT EXISTS ix_meal_entries_meal_date ON meal_entries (meal_date);
