-- Migration 0002: Gaming Domain

CREATE TABLE IF NOT EXISTS players (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  email TEXT NOT NULL,
  server TEXT NOT NULL DEFAULT 'main',
  account_id INTEGER,
  char_id INTEGER,
  vip_until INTEGER,
  metadata TEXT NOT NULL DEFAULT '{}',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  shopwaive_customer_id TEXT,
  shopwaive_data TEXT,
  loyalty_points INTEGER NOT NULL DEFAULT 0,
  vip_tier TEXT,
  UNIQUE(email, server)
);

CREATE TABLE IF NOT EXISTS game_orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  shopify_order_id TEXT NOT NULL UNIQUE,
  shopify_order_number TEXT,
  customer_email TEXT NOT NULL,
  server TEXT NOT NULL DEFAULT 'main',
  status TEXT NOT NULL DEFAULT 'pending',
  payment_status TEXT,
  total_price REAL NOT NULL DEFAULT 0,
  currency TEXT NOT NULL DEFAULT 'THB',
  error_message TEXT,
  raw_data TEXT NOT NULL DEFAULT '{}',
  processed_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS game_order_line_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  game_order_id INTEGER NOT NULL,
  shopify_line_item_id TEXT NOT NULL,
  product_id TEXT,
  variant_id TEXT,
  sku TEXT,
  title TEXT,
  quantity INTEGER NOT NULL DEFAULT 1,
  unit_price REAL NOT NULL DEFAULT 0,
  currency TEXT,
  delivery_status TEXT NOT NULL DEFAULT 'pending',
  error_message TEXT,
  raw_payload TEXT NOT NULL DEFAULT '{}',
  delivered_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(game_order_id, shopify_line_item_id),
  FOREIGN KEY (game_order_id) REFERENCES game_orders(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS delivery_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  game_order_id INTEGER NOT NULL,
  game_order_line_item_id INTEGER NOT NULL,
  player_id INTEGER,
  status TEXT NOT NULL DEFAULT 'pending',
  item_data TEXT NOT NULL DEFAULT '{}',
  metafields TEXT NOT NULL DEFAULT '{}',
  error_message TEXT,
  delivered_at TEXT,
  failed_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  shopwaive_event_tracked INTEGER NOT NULL DEFAULT 0,
  loyalty_points_awarded INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (game_order_id) REFERENCES game_orders(id) ON DELETE CASCADE,
  FOREIGN KEY (game_order_line_item_id) REFERENCES game_order_line_items(id) ON DELETE CASCADE,
  FOREIGN KEY (player_id) REFERENCES players(id) ON DELETE SET NULL
);
