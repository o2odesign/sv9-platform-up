CREATE TABLE _cf_KV (
        key TEXT PRIMARY KEY,
        value BLOB
      ) WITHOUT ROWID;

CREATE TABLE farmers (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT UNIQUE NOT NULL,
    email TEXT,
    password_hash TEXT NOT NULL,
    lat REAL,
    lng REAL,
    farm_size_rai REAL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
, push_token TEXT);

CREATE TABLE products (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    npk_ratio TEXT,
    price_per_kg REAL NOT NULL,
    stock_quantity INTEGER NOT NULL DEFAULT 0,
    description TEXT,
    image_url TEXT,
    is_active INTEGER DEFAULT 1, -- 1 for True, 0 for False
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
, farmer_id TEXT REFERENCES farmers(id));

CREATE TABLE insurance_plans (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    premium_rate REAL NOT NULL,
    coverage_amount REAL NOT NULL,
    min_area REAL DEFAULT 1.0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE policies (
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

CREATE TABLE claims (
    id TEXT PRIMARY KEY,
    policy_id TEXT REFERENCES policies(id),
    reason TEXT NOT NULL,
    weather_condition TEXT, -- Store as JSON string
    payout_amount REAL,
    status TEXT CHECK(status IN ('pending', 'approved', 'rejected', 'paid')) DEFAULT 'pending',
    approved_at DATETIME,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE d1_migrations(
		id         INTEGER PRIMARY KEY AUTOINCREMENT,
		name       TEXT UNIQUE,
		applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

CREATE TABLE players (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  email TEXT NOT NULL,
  server TEXT NOT NULL DEFAULT 'main',
  account_id INTEGER,
  char_id INTEGER,
  vip_until INTEGER,
  metadata TEXT NOT NULL DEFAULT '{}',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, shopwaive_customer_id TEXT, shopwaive_data TEXT, loyalty_points INTEGER NOT NULL DEFAULT 0, vip_tier TEXT,
  UNIQUE(email, server)
);

CREATE TABLE game_orders (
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

CREATE TABLE game_order_line_items (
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

CREATE TABLE delivery_logs (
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
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, shopwaive_event_tracked INTEGER NOT NULL DEFAULT 0, loyalty_points_awarded INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (game_order_id) REFERENCES game_orders(id) ON DELETE CASCADE,
  FOREIGN KEY (game_order_line_item_id) REFERENCES game_order_line_items(id) ON DELETE CASCADE,
  FOREIGN KEY (player_id) REFERENCES players(id) ON DELETE SET NULL
);

CREATE TABLE shops (
  id             TEXT PRIMARY KEY, -- LINE `destination` (bot userId)
  name           TEXT NOT NULL,
  template       TEXT NOT NULL,     -- fashion/food/beauty/property/furniture
  promptpay_id   TEXT NOT NULL,
  account_name   TEXT NOT NULL,
  admin_line_id  TEXT NOT NULL,
  shipping_fee   INTEGER DEFAULT 50,
  active         INTEGER DEFAULT 1,
  created_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at     DATETIME DEFAULT CURRENT_TIMESTAMP
, shopify_domain TEXT, shopify_admin_token_enc TEXT);

CREATE TABLE conversations (
  id          TEXT PRIMARY KEY, -- {shop_id}:{user_id}
  shop_id     TEXT NOT NULL REFERENCES shops(id),
  user_id     TEXT NOT NULL,    -- LINE userId
  state       TEXT NOT NULL DEFAULT 'idle',
  data        TEXT NOT NULL DEFAULT '{}',
  updated_at  DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
  id               TEXT PRIMARY KEY, -- {shop_id}:{timestamp}:{user_id}
  shop_id          TEXT NOT NULL REFERENCES shops(id),
  user_id          TEXT NOT NULL,
  status           TEXT NOT NULL DEFAULT 'pending_slip',
  items            TEXT NOT NULL,     -- JSON
  total            INTEGER NOT NULL,
  shipping_fee     INTEGER NOT NULL,
  customer_name    TEXT NOT NULL,
  customer_phone   TEXT NOT NULL,
  customer_address TEXT NOT NULL,
  slip_url         TEXT,
  shopify_order_id TEXT,
  created_at       DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME DEFAULT CURRENT_TIMESTAMP
, followup_sent INTEGER DEFAULT 0);

CREATE TABLE users (
  id TEXT PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  name TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'user',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_credits (user_id TEXT PRIMARY KEY, balance INTEGER DEFAULT 0, plan TEXT DEFAULT 'starter', updated_at DATETIME DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE clients (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, email TEXT, phone TEXT, company TEXT, created_at DATETIME DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE projects (id INTEGER PRIMARY KEY AUTOINCREMENT, client_id INTEGER, name TEXT NOT NULL, description TEXT DEFAULT '', package_type TEXT DEFAULT 'pay_per_image', image_count INTEGER DEFAULT 10, resolution TEXT DEFAULT '4k', use_face_ref INTEGER DEFAULT 0, revisions INTEGER DEFAULT 2, delivery_time TEXT DEFAULT '48h', total_price REAL DEFAULT 0, status TEXT DEFAULT 'new', created_at DATETIME DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY (client_id) REFERENCES clients(id));

CREATE TABLE quotes (id INTEGER PRIMARY KEY AUTOINCREMENT, client_id INTEGER, project_id INTEGER, package_type TEXT, image_count INTEGER, resolution TEXT, use_face_ref INTEGER DEFAULT 0, revisions INTEGER, delivery_time TEXT, total_price REAL, status TEXT DEFAULT 'draft', created_at DATETIME DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY (client_id) REFERENCES clients(id));

CREATE TABLE CustomerQuotes (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      clientName TEXT,
      clientEmail TEXT,
      clientPhone TEXT,
      projectType TEXT,
      budget TEXT,
      description TEXT,
      status TEXT DEFAULT 'Pending',
      metadata TEXT,
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
    );

CREATE TABLE PortfolioProjects (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      categoryId TEXT,
      category TEXT,
      summary TEXT,
      image TEXT,
      website TEXT,
      year TEXT,
      platform TEXT,
      industry TEXT,
      client TEXT,
      services TEXT,
      duration TEXT,
      techStack TEXT,
      tags TEXT,
      highlights TEXT,
      resultMetrics TEXT,
      gallery TEXT,
      overview TEXT,
      challenge TEXT,
      solution TEXT,
      showIframe INTEGER DEFAULT 0,
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
    );

CREATE TABLE usage_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    request_id TEXT UNIQUE,
    client_ip TEXT,
    model TEXT,
    prompt_tokens INTEGER,
    completion_tokens INTEGER,
    cost REAL,
    response_time INTEGER,
    created_at TEXT
);

CREATE TABLE tool_usage (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tool_name TEXT,
    input_data TEXT,
    output_data TEXT,
    execution_time_ms INTEGER,
    created_at TEXT
);

CREATE TABLE ai_search_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    query TEXT,
    result_count INTEGER,
    retrieval_type TEXT,
    created_at TEXT
);

CREATE TABLE ai_chat_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    query TEXT,
    response_tokens INTEGER,
    model TEXT,
    created_at TEXT
);

CREATE TABLE indexed_documents (
    id TEXT PRIMARY KEY,
    content TEXT,
    metadata TEXT,
    created_at TEXT
);

CREATE TABLE hardware_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    shop TEXT NOT NULL,
    event TEXT NOT NULL,
    timestamp INTEGER NOT NULL,
    metadata TEXT
);

CREATE TABLE email_verifications (id INTEGER PRIMARY KEY AUTOINCREMENT, email TEXT, token TEXT, user_id TEXT, expires_at TEXT, verified_at TEXT, created_at TEXT);

CREATE TABLE shop_proposals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  shop_id TEXT NOT NULL,
  services TEXT NOT NULL, -- JSON array
  body TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (shop_id) REFERENCES shops(id)
);

CREATE TABLE shop_services (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  shop_id TEXT NOT NULL,
  title TEXT NOT NULL,
  title_th TEXT NOT NULL,
  service_type TEXT NOT NULL,
  -- 'multi-market','seo','flow','analytics','ig-shopping','migration'
  state TEXT NOT NULL DEFAULT 'todo',
  -- 'todo','doing','done'
  notes TEXT DEFAULT '',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (
    shop_id
  ) REFERENCES shops (
    id
  )
);

CREATE TABLE `bmw_users` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`email` text NOT NULL,
	`password_hash` text,
	`name` text NOT NULL,
	`phone` text,
	`avatar` text,
	`role` text DEFAULT 'customer',
	`status` text DEFAULT 'active',
	`auth_provider` text DEFAULT 'email',
	`cloudflare_user_id` text,
	`email_verified` integer DEFAULT false,
	`last_login_at` integer,
	`metadata` text,
	`created_at` integer,
	`updated_at` integer
);

CREATE TABLE `bmw_manufacturers` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`name` text NOT NULL,
	`slug` text NOT NULL,
	`logo` text,
	`description` text,
	`country` text,
	`website` text,
	`sort_order` integer DEFAULT 0,
	`is_active` integer DEFAULT true,
	`created_at` integer,
	`updated_at` integer
);

CREATE TABLE `bmw_models` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`model_code` text NOT NULL,
	`model_name` text NOT NULL,
	`generation` text,
	`body_type` text,
	`year_start` integer,
	`year_end` integer,
	`engine_options` text,
	`image_url` text,
	`is_active` integer DEFAULT true,
	`sort_order` integer DEFAULT 0,
	`created_at` integer,
	`updated_at` integer
);

CREATE TABLE `bmw_categories` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`name` text NOT NULL,
	`slug` text NOT NULL,
	`description` text,
	`icon` text,
	`image_url` text,
	`parent_id` integer,
	`sort_order` integer DEFAULT 0,
	`is_active` integer DEFAULT true,
	`created_at` integer,
	`updated_at` integer
);

CREATE TABLE `bmw_suppliers` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`name` text NOT NULL,
	`contact_person` text,
	`email` text,
	`phone` text,
	`address` text,
	`city` text,
	`country` text DEFAULT 'China',
	`payment_terms` text,
	`shipping_method` text,
	`lead_time` integer,
	`min_order` real,
	`rating` integer,
	`notes` text,
	`is_active` integer DEFAULT true,
	`created_at` integer,
	`updated_at` integer
);

CREATE TABLE `bmw_permissions` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`role` text NOT NULL,
	`resource` text NOT NULL,
	`action` text NOT NULL,
	`created_at` integer
);

CREATE TABLE `bmw_price_rules` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`name` text NOT NULL,
	`description` text,
	`rule_type` text NOT NULL,
	`applies_to` text DEFAULT 'all',
	`applies_to_id` integer,
	`condition` text,
	`value` real NOT NULL,
	`value_type` text DEFAULT 'percentage',
	`min_quantity` integer,
	`max_quantity` integer,
	`priority` integer DEFAULT 0,
	`is_active` integer DEFAULT true,
	`start_date` integer,
	`end_date` integer,
	`created_at` integer,
	`updated_at` integer
);

CREATE TABLE `bmw_seo` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`entity_type` text NOT NULL,
	`entity_id` integer NOT NULL,
	`title` text,
	`description` text,
	`keywords` text,
	`og_title` text,
	`og_description` text,
	`og_image` text,
	`twitter_title` text,
	`twitter_description` text,
	`twitter_image` text,
	`canonical_url` text,
	`schema_json` text,
	`noindex` integer DEFAULT false,
	`created_at` integer,
	`updated_at` integer
);

CREATE TABLE `bmw_dealer_accounts` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`user_id` integer NOT NULL,
	`company_name` text NOT NULL,
	`tax_id` text,
	`business_license` text,
	`contact_name` text,
	`contact_email` text,
	`contact_phone` text,
	`address` text,
	`city` text,
	`state` text,
	`country` text,
	`shipping_address` text,
	`discount_rate` real DEFAULT 0,
	`credit_limit` real,
	`payment_terms` text,
	`status` text DEFAULT 'pending',
	`notes` text,
	`approved_by` integer,
	`approved_at` integer,
	`created_at` integer,
	`updated_at` integer,
	FOREIGN KEY (`user_id`) REFERENCES `bmw_users`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_media` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`filename` text NOT NULL,
	`original_name` text NOT NULL,
	`mime_type` text NOT NULL,
	`file_size` integer,
	`width` integer,
	`height` integer,
	`url` text NOT NULL,
	`cdn_url` text,
	`alt` text,
	`caption` text,
	`folder` text DEFAULT 'general',
	`type` text DEFAULT 'image',
	`uploaded_by` integer,
	`is_active` integer DEFAULT true,
	`created_at` integer,
	`updated_at` integer,
	FOREIGN KEY (`uploaded_by`) REFERENCES `bmw_users`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_blogs` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`title` text NOT NULL,
	`slug` text NOT NULL,
	`content` text,
	`excerpt` text,
	`cover_image` text,
	`author_id` integer,
	`category` text,
	`tags` text,
	`is_published` integer DEFAULT false,
	`published_at` integer,
	`view_count` integer DEFAULT 0,
	`seo_title` text,
	`seo_description` text,
	`created_at` integer,
	`updated_at` integer,
	FOREIGN KEY (`author_id`) REFERENCES `bmw_users`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_audit_log` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`user_id` integer,
	`action` text NOT NULL,
	`resource` text NOT NULL,
	`resource_id` integer,
	`details` text,
	`ip_address` text,
	`user_agent` text,
	`created_at` integer,
	FOREIGN KEY (`user_id`) REFERENCES `bmw_users`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_subcategories` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`category_id` integer NOT NULL,
	`name` text NOT NULL,
	`slug` text NOT NULL,
	`description` text,
	`image_url` text,
	`sort_order` integer DEFAULT 0,
	`is_active` integer DEFAULT true,
	`created_at` integer,
	`updated_at` integer,
	FOREIGN KEY (`category_id`) REFERENCES `bmw_categories`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_products` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`sku` text NOT NULL,
	`oem_number` text,
	`name_cn` text,
	`name_en` text NOT NULL,
	`name_th` text,
	`description` text,
	`material` text,
	`finish` text,
	`weight` real,
	`dimension` text,
	`manufacturer_id` integer,
	`category_id` integer,
	`subcategory_id` integer,
	`purchase_price_rmb` real,
	`shipping_cost` real,
	`import_tax` real,
	`landed_cost` real,
	`dealer_price` real,
	`retail_price` real,
	`moq` integer DEFAULT 1,
	`lead_time` text,
	`stock` integer DEFAULT 0,
	`supplier_id` integer,
	`warranty` text,
	`is_active` integer DEFAULT true,
	`is_featured` integer DEFAULT false,
	`publish_status` text DEFAULT 'draft',
	`publish_targets` text,
	`search_vector` text,
	`slug` text NOT NULL,
	`created_at` integer,
	`updated_at` integer,
	FOREIGN KEY (`manufacturer_id`) REFERENCES `bmw_manufacturers`(`id`) ON UPDATE no action ON DELETE no action,
	FOREIGN KEY (`category_id`) REFERENCES `bmw_categories`(`id`) ON UPDATE no action ON DELETE no action,
	FOREIGN KEY (`subcategory_id`) REFERENCES `bmw_subcategories`(`id`) ON UPDATE no action ON DELETE no action,
	FOREIGN KEY (`supplier_id`) REFERENCES `bmw_suppliers`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_product_images` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`product_id` integer NOT NULL,
	`url` text NOT NULL,
	`cdn_url` text,
	`alt` text,
	`type` text DEFAULT 'gallery',
	`sort_order` integer DEFAULT 0,
	`width` integer,
	`height` integer,
	`file_size` integer,
	`is_active` integer DEFAULT true,
	`created_at` integer,
	FOREIGN KEY (`product_id`) REFERENCES `bmw_products`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_compatibility` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`product_id` integer NOT NULL,
	`model_id` integer NOT NULL,
	`year_start` integer,
	`year_end` integer,
	`notes` text,
	`is_active` integer DEFAULT true,
	`created_at` integer,
	FOREIGN KEY (`product_id`) REFERENCES `bmw_products`(`id`) ON UPDATE no action ON DELETE no action,
	FOREIGN KEY (`model_id`) REFERENCES `bmw_models`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_inventory` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`product_id` integer NOT NULL,
	`warehouse` text DEFAULT 'Main',
	`quantity` integer DEFAULT 0 NOT NULL,
	`reserved_quantity` integer DEFAULT 0,
	`available_quantity` integer DEFAULT 0,
	`location` text,
	`batch_number` text,
	`notes` text,
	`last_counted_at` integer,
	`created_at` integer,
	`updated_at` integer,
	FOREIGN KEY (`product_id`) REFERENCES `bmw_products`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_dealer_orders` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`order_number` text NOT NULL,
	`dealer_id` integer NOT NULL,
	`status` text DEFAULT 'draft',
	`items` text,
	`subtotal` real,
	`discount` real DEFAULT 0,
	`tax` real DEFAULT 0,
	`shipping` real DEFAULT 0,
	`total` real,
	`currency` text DEFAULT 'USD',
	`notes` text,
	`shipping_method` text,
	`tracking_number` text,
	`estimated_delivery` integer,
	`paid_at` integer,
	`shipped_at` integer,
	`delivered_at` integer,
	`created_by` integer,
	`created_at` integer,
	`updated_at` integer,
	FOREIGN KEY (`dealer_id`) REFERENCES `bmw_dealer_accounts`(`id`) ON UPDATE no action ON DELETE no action,
	FOREIGN KEY (`created_by`) REFERENCES `bmw_users`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_customer_orders` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`order_number` text NOT NULL,
	`customer_id` integer,
	`guest_email` text,
	`status` text DEFAULT 'draft',
	`items` text,
	`subtotal` real,
	`discount` real DEFAULT 0,
	`tax` real DEFAULT 0,
	`shipping` real DEFAULT 0,
	`total` real,
	`currency` text DEFAULT 'USD',
	`notes` text,
	`shipping_address` text,
	`billing_address` text,
	`shipping_method` text,
	`tracking_number` text,
	`paid_at` integer,
	`shipped_at` integer,
	`delivered_at` integer,
	`created_at` integer,
	`updated_at` integer,
	FOREIGN KEY (`customer_id`) REFERENCES `bmw_users`(`id`) ON UPDATE no action ON DELETE no action
);

CREATE TABLE `bmw_purchase_orders` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`po_number` text NOT NULL,
	`supplier_id` integer NOT NULL,
	`status` text DEFAULT 'draft',
	`items` text,
	`subtotal` real,
	`shipping_cost` real,
	`tax` real,
	`total` real,
	`currency` text DEFAULT 'CNY',
	`notes` text,
	`expected_delivery` integer,
	`received_at` integer,
	`created_by` integer,
	`created_at` integer,
	`updated_at` integer,
	FOREIGN KEY (`supplier_id`) REFERENCES `bmw_suppliers`(`id`) ON UPDATE no action ON DELETE no action,
	FOREIGN KEY (`created_by`) REFERENCES `bmw_users`(`id`) ON UPDATE no action ON DELETE no action
);

