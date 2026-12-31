-- Meal Mate SQLite Schema
PRAGMA journal_mode = WAL;
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(120) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_users_email ON users (email);

CREATE TABLE IF NOT EXISTS restaurants (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(200) NOT NULL,
    cuisine VARCHAR(100) NOT NULL DEFAULT 'General',
    address VARCHAR(300),
    price_tier INTEGER NOT NULL DEFAULT 2,
    is_wishlist BOOLEAN NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_restaurants_user_id ON restaurants (user_id);
CREATE INDEX IF NOT EXISTS ix_restaurants_name ON restaurants (name);

CREATE TABLE IF NOT EXISTS meal_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    visited_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    meal_type VARCHAR(40) NOT NULL DEFAULT 'Dinner',
    overall_rating FLOAT NOT NULL,
    total_cost FLOAT,
    notes TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_meal_logs_user_id ON meal_logs (user_id);
CREATE INDEX IF NOT EXISTS ix_meal_logs_restaurant_id ON meal_logs (restaurant_id);
CREATE INDEX IF NOT EXISTS ix_meal_logs_visited_at ON meal_logs (visited_at);

CREATE TABLE IF NOT EXISTS dishes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    meal_log_id INTEGER NOT NULL REFERENCES meal_logs(id) ON DELETE CASCADE,
    name VARCHAR(200) NOT NULL,
    rating FLOAT NOT NULL,
    price FLOAT,
    would_order_again BOOLEAN NOT NULL DEFAULT 1,
    notes TEXT
);
CREATE INDEX IF NOT EXISTS ix_dishes_meal_log_id ON dishes (meal_log_id);

CREATE TABLE IF NOT EXISTS photos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    meal_log_id INTEGER NOT NULL REFERENCES meal_logs(id) ON DELETE CASCADE,
    file_path VARCHAR(500) NOT NULL,
    caption VARCHAR(250)
);
CREATE INDEX IF NOT EXISTS ix_photos_meal_log_id ON photos (meal_log_id);

CREATE TABLE IF NOT EXISTS tags (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(60) NOT NULL UNIQUE
);
CREATE INDEX IF NOT EXISTS ix_tags_name ON tags (name);

CREATE TABLE IF NOT EXISTS meal_tags (
    meal_log_id INTEGER NOT NULL REFERENCES meal_logs(id) ON DELETE CASCADE,
    tag_id INTEGER NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    PRIMARY KEY (meal_log_id, tag_id)
);
