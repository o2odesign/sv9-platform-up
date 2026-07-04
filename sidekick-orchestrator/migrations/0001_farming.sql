-- Migration 0001: Farming Domain

CREATE TABLE IF NOT EXISTS farmers (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT UNIQUE NOT NULL,
  email TEXT,
  password_hash TEXT NOT NULL,
  lat REAL,
  lng REAL,
  farm_size_rai REAL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  push_token TEXT
);

CREATE TABLE IF NOT EXISTS products (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  npk_ratio TEXT,
  price_per_kg REAL NOT NULL,
  stock_quantity INTEGER NOT NULL DEFAULT 0,
  description TEXT,
  image_url TEXT,
  is_active INTEGER DEFAULT 1,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  farmer_id TEXT REFERENCES farmers(id)
);

CREATE TABLE IF NOT EXISTS insurance_plans (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  premium_rate REAL NOT NULL,
  coverage_amount REAL NOT NULL,
  min_area REAL DEFAULT 1.0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS policies (
  id TEXT PRIMARY KEY,
  farmer_id TEXT REFERENCES farmers(id),
  plan_id TEXT REFERENCES insurance_plans(id),
  crop_type TEXT NOT NULL,
  area_size REAL NOT NULL,
  start_date TEXT NOT NULL,
  end_date TEXT NOT NULL,
  premium_amount REAL NOT NULL,
  status TEXT CHECK(status IN ('pending', 'active', 'claimed', 'expired', 'cancelled')) DEFAULT 'pending',
  tx_hash TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS claims (
  id TEXT PRIMARY KEY,
  policy_id TEXT REFERENCES policies(id),
  reason TEXT NOT NULL,
  weather_condition TEXT,
  payout_amount REAL,
  status TEXT CHECK(status IN ('pending', 'approved', 'rejected', 'paid')) DEFAULT 'pending',
  approved_at DATETIME,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
