-- Migration 0004: BMW Parts Domain

CREATE TABLE IF NOT EXISTS bmw_users (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  email TEXT NOT NULL,
  password_hash TEXT,
  name TEXT NOT NULL,
  phone TEXT,
  avatar TEXT,
  role TEXT DEFAULT 'customer',
  status TEXT DEFAULT 'active',
  auth_provider TEXT DEFAULT 'email',
  cloudflare_user_id TEXT,
  email_verified INTEGER DEFAULT false,
  last_login_at INTEGER,
  metadata TEXT,
  created_at INTEGER,
  updated_at INTEGER
);

CREATE TABLE IF NOT EXISTS bmw_manufacturers (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  name TEXT NOT NULL,
  slug TEXT NOT NULL,
  logo TEXT,
  description TEXT,
  country TEXT,
  website TEXT,
  sort_order INTEGER DEFAULT 0,
  is_active INTEGER DEFAULT true,
  created_at INTEGER,
  updated_at INTEGER
);

CREATE TABLE IF NOT EXISTS bmw_models (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  model_code TEXT NOT NULL,
  model_name TEXT NOT NULL,
  generation TEXT,
  body_type TEXT,
  year_start INTEGER,
  year_end INTEGER,
  engine_options TEXT,
  image_url TEXT,
  is_active INTEGER DEFAULT true,
  sort_order INTEGER DEFAULT 0,
  created_at INTEGER,
  updated_at INTEGER
);

CREATE TABLE IF NOT EXISTS bmw_categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  name TEXT NOT NULL,
  slug TEXT NOT NULL,
  description TEXT,
  icon TEXT,
  image_url TEXT,
  parent_id INTEGER,
  sort_order INTEGER DEFAULT 0,
  is_active INTEGER DEFAULT true,
  created_at INTEGER,
  updated_at INTEGER
);

CREATE TABLE IF NOT EXISTS bmw_subcategories (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  category_id INTEGER NOT NULL,
  name TEXT NOT NULL,
  slug TEXT NOT NULL,
  description TEXT,
  image_url TEXT,
  sort_order INTEGER DEFAULT 0,
  is_active INTEGER DEFAULT true,
  created_at INTEGER,
  updated_at INTEGER,
  FOREIGN KEY (category_id) REFERENCES bmw_categories(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_suppliers (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  name TEXT NOT NULL,
  contact_person TEXT,
  email TEXT,
  phone TEXT,
  address TEXT,
  city TEXT,
  country TEXT DEFAULT 'China',
  payment_terms TEXT,
  shipping_method TEXT,
  lead_time INTEGER,
  min_order REAL,
  rating INTEGER,
  notes TEXT,
  is_active INTEGER DEFAULT true,
  created_at INTEGER,
  updated_at INTEGER
);

CREATE TABLE IF NOT EXISTS bmw_permissions (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  role TEXT NOT NULL,
  resource TEXT NOT NULL,
  action TEXT NOT NULL,
  created_at INTEGER
);

CREATE TABLE IF NOT EXISTS bmw_price_rules (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  rule_type TEXT NOT NULL,
  applies_to TEXT DEFAULT 'all',
  applies_to_id INTEGER,
  condition TEXT,
  value REAL NOT NULL,
  value_type TEXT DEFAULT 'percentage',
  min_quantity INTEGER,
  max_quantity INTEGER,
  priority INTEGER DEFAULT 0,
  is_active INTEGER DEFAULT true,
  start_date INTEGER,
  end_date INTEGER,
  created_at INTEGER,
  updated_at INTEGER
);

CREATE TABLE IF NOT EXISTS bmw_seo (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id INTEGER NOT NULL,
  title TEXT,
  description TEXT,
  keywords TEXT,
  og_title TEXT,
  og_description TEXT,
  og_image TEXT,
  twitter_title TEXT,
  twitter_description TEXT,
  twitter_image TEXT,
  canonical_url TEXT,
  schema_json TEXT,
  noindex INTEGER DEFAULT false,
  created_at INTEGER,
  updated_at INTEGER
);

CREATE TABLE IF NOT EXISTS bmw_dealer_accounts (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  user_id INTEGER NOT NULL,
  company_name TEXT NOT NULL,
  tax_id TEXT,
  business_license TEXT,
  contact_name TEXT,
  contact_email TEXT,
  contact_phone TEXT,
  address TEXT,
  city TEXT,
  state TEXT,
  country TEXT,
  shipping_address TEXT,
  discount_rate REAL DEFAULT 0,
  credit_limit REAL,
  payment_terms TEXT,
  status TEXT DEFAULT 'pending',
  notes TEXT,
  approved_by INTEGER,
  approved_at INTEGER,
  created_at INTEGER,
  updated_at INTEGER,
  FOREIGN KEY (user_id) REFERENCES bmw_users(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_media (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  filename TEXT NOT NULL,
  original_name TEXT NOT NULL,
  mime_type TEXT NOT NULL,
  file_size INTEGER,
  width INTEGER,
  height INTEGER,
  url TEXT NOT NULL,
  cdn_url TEXT,
  alt TEXT,
  caption TEXT,
  folder TEXT DEFAULT 'general',
  type TEXT DEFAULT 'image',
  uploaded_by INTEGER,
  is_active INTEGER DEFAULT true,
  created_at INTEGER,
  updated_at INTEGER,
  FOREIGN KEY (uploaded_by) REFERENCES bmw_users(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_blogs (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  title TEXT NOT NULL,
  slug TEXT NOT NULL,
  content TEXT,
  excerpt TEXT,
  cover_image TEXT,
  author_id INTEGER,
  category TEXT,
  tags TEXT,
  is_published INTEGER DEFAULT false,
  published_at INTEGER,
  view_count INTEGER DEFAULT 0,
  seo_title TEXT,
  seo_description TEXT,
  created_at INTEGER,
  updated_at INTEGER,
  FOREIGN KEY (author_id) REFERENCES bmw_users(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_audit_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  user_id INTEGER,
  action TEXT NOT NULL,
  resource TEXT NOT NULL,
  resource_id INTEGER,
  details TEXT,
  ip_address TEXT,
  user_agent TEXT,
  created_at INTEGER,
  FOREIGN KEY (user_id) REFERENCES bmw_users(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_products (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  sku TEXT NOT NULL,
  oem_number TEXT,
  name_cn TEXT,
  name_en TEXT NOT NULL,
  name_th TEXT,
  description TEXT,
  material TEXT,
  finish TEXT,
  weight REAL,
  dimension TEXT,
  manufacturer_id INTEGER,
  category_id INTEGER,
  subcategory_id INTEGER,
  purchase_price_rmb REAL,
  shipping_cost REAL,
  import_tax REAL,
  landed_cost REAL,
  dealer_price REAL,
  retail_price REAL,
  moq INTEGER DEFAULT 1,
  lead_time TEXT,
  stock INTEGER DEFAULT 0,
  supplier_id INTEGER,
  warranty TEXT,
  is_active INTEGER DEFAULT true,
  is_featured INTEGER DEFAULT false,
  publish_status TEXT DEFAULT 'draft',
  publish_targets TEXT,
  search_vector TEXT,
  slug TEXT NOT NULL,
  created_at INTEGER,
  updated_at INTEGER,
  FOREIGN KEY (manufacturer_id) REFERENCES bmw_manufacturers(id) ON UPDATE no action ON DELETE no action,
  FOREIGN KEY (category_id) REFERENCES bmw_categories(id) ON UPDATE no action ON DELETE no action,
  FOREIGN KEY (subcategory_id) REFERENCES bmw_subcategories(id) ON UPDATE no action ON DELETE no action,
  FOREIGN KEY (supplier_id) REFERENCES bmw_suppliers(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_product_images (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  product_id INTEGER NOT NULL,
  url TEXT NOT NULL,
  cdn_url TEXT,
  alt TEXT,
  type TEXT DEFAULT 'gallery',
  sort_order INTEGER DEFAULT 0,
  width INTEGER,
  height INTEGER,
  file_size INTEGER,
  is_active INTEGER DEFAULT true,
  created_at INTEGER,
  FOREIGN KEY (product_id) REFERENCES bmw_products(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_compatibility (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  product_id INTEGER NOT NULL,
  model_id INTEGER NOT NULL,
  year_start INTEGER,
  year_end INTEGER,
  notes TEXT,
  is_active INTEGER DEFAULT true,
  created_at INTEGER,
  FOREIGN KEY (product_id) REFERENCES bmw_products(id) ON UPDATE no action ON DELETE no action,
  FOREIGN KEY (model_id) REFERENCES bmw_models(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_inventory (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  product_id INTEGER NOT NULL,
  warehouse TEXT DEFAULT 'Main',
  quantity INTEGER DEFAULT 0 NOT NULL,
  reserved_quantity INTEGER DEFAULT 0,
  available_quantity INTEGER DEFAULT 0,
  location TEXT,
  batch_number TEXT,
  notes TEXT,
  last_counted_at INTEGER,
  created_at INTEGER,
  updated_at INTEGER,
  FOREIGN KEY (product_id) REFERENCES bmw_products(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_dealer_orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  order_number TEXT NOT NULL,
  dealer_id INTEGER NOT NULL,
  status TEXT DEFAULT 'draft',
  items TEXT,
  subtotal REAL,
  discount REAL DEFAULT 0,
  tax REAL DEFAULT 0,
  shipping REAL DEFAULT 0,
  total REAL,
  currency TEXT DEFAULT 'USD',
  notes TEXT,
  shipping_method TEXT,
  tracking_number TEXT,
  estimated_delivery INTEGER,
  paid_at INTEGER,
  shipped_at INTEGER,
  delivered_at INTEGER,
  created_by INTEGER,
  created_at INTEGER,
  updated_at INTEGER,
  FOREIGN KEY (dealer_id) REFERENCES bmw_dealer_accounts(id) ON UPDATE no action ON DELETE no action,
  FOREIGN KEY (created_by) REFERENCES bmw_users(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_customer_orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  order_number TEXT NOT NULL,
  customer_id INTEGER,
  guest_email TEXT,
  status TEXT DEFAULT 'draft',
  items TEXT,
  subtotal REAL,
  discount REAL DEFAULT 0,
  tax REAL DEFAULT 0,
  shipping REAL DEFAULT 0,
  total REAL,
  currency TEXT DEFAULT 'USD',
  notes TEXT,
  shipping_address TEXT,
  billing_address TEXT,
  shipping_method TEXT,
  tracking_number TEXT,
  paid_at INTEGER,
  shipped_at INTEGER,
  delivered_at INTEGER,
  created_at INTEGER,
  updated_at INTEGER,
  FOREIGN KEY (customer_id) REFERENCES bmw_users(id) ON UPDATE no action ON DELETE no action
);

CREATE TABLE IF NOT EXISTS bmw_purchase_orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
  po_number TEXT NOT NULL,
  supplier_id INTEGER NOT NULL,
  status TEXT DEFAULT 'draft',
  items TEXT,
  subtotal REAL,
  shipping_cost REAL,
  tax REAL,
  total REAL,
  currency TEXT DEFAULT 'CNY',
  notes TEXT,
  expected_delivery INTEGER,
  received_at INTEGER,
  created_by INTEGER,
  created_at INTEGER,
  updated_at INTEGER,
  FOREIGN KEY (supplier_id) REFERENCES bmw_suppliers(id) ON UPDATE no action ON DELETE no action,
  FOREIGN KEY (created_by) REFERENCES bmw_users(id) ON UPDATE no action ON DELETE no action
);
