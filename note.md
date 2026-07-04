ดูโครงสร้งก่อนไหม
จากภาพที่เห็น WhatsStore มีโครงสร้าง menu ดังนี้:

BUSINESS

Dashboard
Store Management
Product Management
Order Management
Customer Management
Coupon System
Shipping Management
Analytics & Reporting ← (หน้าที่เปิดอยู่)
Blog System
POS System
Rating & Reviews
Newsletter Subscribers
Express Checkout
CONTENT

Custom Pages
Staff Management
Media Library
MARKETING

Plans
(และอื่นๆ ด้านล่าง)
โครงสร้างนี้คล้าย multi-tenant SaaS admin ที่ครอบ Shopify อีกชั้น — ซึ่งตรงกับ platform strategy ที่คุณวางไว้

แนะนำลำดับ setup:

Store Management → ตั้งค่า store slug + domain ก่อน
Product Management → sync products จาก Shopify
Shipping Management → กำหนด zones/rates
Plans (Marketing) → ตั้งค่า pricing tier สำหรับ tenant
อยากเริ่มจากส่วนไหนก่อนครับ?

หมายถึง D1
คุณหมายถึง Cloudflare D1 (SQLite database ที่รันบน Cloudflare Workers) ใช่ไหมครับ?

เพราะ URL ที่ให้มาคือ sv9-whatsstore.silvercloud-6d5.workers.dev — นั่นคือ Cloudflare Workers ชัดเจน

โครงสร้าง D1 ที่น่าจะอยู่เบื้องหลัง WhatsStore:

D1 Database
├── stores          → tenant แต่ละร้าน (slug, domain, settings)
├── products        → product catalog per store
├── orders          → order records
├── customers       → customer data per store
├── coupons         → discount/coupon rules
├── shipping_zones  → shipping config
├── staff           → staff accounts per store
├── plans           → subscription tiers
└── analytics_events → pageview/conversion tracking
อยากให้ช่วยอะไรกับ D1 ครับ?

Schema design — ออกแบบ table structure
Migration SQL — เขียน SQL สำหรับ create tables
Query optimization — ปรับ query ให้เร็วขึ้น
Shopify sync logic — เชื่อม D1 กับ Shopify data
Migration SQL — เขียน SQL สำหรับ create tables
นี่คือ Migration SQL สำหรับ WhatsStore บน Cloudflare D1:

📁 Migration 001 — Core Tables
-- ============================================
-- STORES (Multi-tenant core)
-- ============================================
CREATE TABLE IF NOT EXISTS stores (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  slug            TEXT NOT NULL UNIQUE,
  shop_domain     TEXT NOT NULL UNIQUE,  -- e.g. shopdee.abppty.com
  shopify_domain  TEXT,                  -- e.g. shopdee.myshopify.com
  shopify_token   TEXT,                  -- Admin API access token (encrypted)
  name            TEXT NOT NULL,
  logo_url        TEXT,
  primary_color   TEXT DEFAULT '#3D828E', -- Bruno brand teal
  currency        TEXT DEFAULT 'THB',
  timezone        TEXT DEFAULT 'Asia/Bangkok',
  plan_id         INTEGER,
  status          TEXT DEFAULT 'active' CHECK(status IN ('active','suspended','trial')),
  created_at      INTEGER DEFAULT (unixepoch()),
  updated_at      INTEGER DEFAULT (unixepoch())
);

-- ============================================
-- PLANS (Subscription tiers)
-- ============================================
CREATE TABLE IF NOT EXISTS plans (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  name            TEXT NOT NULL,          -- e.g. Starter, Pro, Enterprise
  price_monthly   REAL NOT NULL,
  price_yearly    REAL,
  max_products    INTEGER DEFAULT 100,
  max_staff       INTEGER DEFAULT 3,
  features        TEXT,                   -- JSON array of feature flags
  is_active       INTEGER DEFAULT 1,
  created_at      INTEGER DEFAULT (unixepoch())
);
📁 Migration 002 — Products & Inventory
-- ============================================
-- PRODUCTS
-- ============================================
CREATE TABLE IF NOT EXISTS products (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  shopify_id      TEXT,                   -- gid://shopify/Product/xxx
  title           TEXT NOT NULL,
  description     TEXT,
  handle          TEXT NOT NULL,
  status          TEXT DEFAULT 'active' CHECK(status IN ('active','draft','archived')),
  product_type    TEXT,
  vendor          TEXT,
  tags            TEXT,                   -- JSON array
  images          TEXT,                   -- JSON array of image URLs
  created_at      INTEGER DEFAULT (unixepoch()),
  updated_at      INTEGER DEFAULT (unixepoch()),
  UNIQUE(store_id, handle)
);

-- ============================================
-- PRODUCT VARIANTS
-- ============================================
CREATE TABLE IF NOT EXISTS product_variants (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  product_id      INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  shopify_variant_id TEXT,
  title           TEXT NOT NULL,
  sku             TEXT,
  price           REAL NOT NULL,
  compare_at_price REAL,
  inventory_qty   INTEGER DEFAULT 0,
  weight          REAL,
  option1         TEXT,
  option2         TEXT,
  option3         TEXT,
  created_at      INTEGER DEFAULT (unixepoch())
);
📁 Migration 003 — Orders & Customers
-- ============================================
-- CUSTOMERS
-- ============================================
CREATE TABLE IF NOT EXISTS customers (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  shopify_id      TEXT,
  email           TEXT NOT NULL,
  phone           TEXT,
  first_name      TEXT,
  last_name       TEXT,
  total_spent     REAL DEFAULT 0,
  orders_count    INTEGER DEFAULT 0,
  tags            TEXT,                   -- JSON array
  accepts_marketing INTEGER DEFAULT 0,
  created_at      INTEGER DEFAULT (unixepoch()),
  UNIQUE(store_id, email)
);

-- ============================================
-- ORDERS
-- ============================================
CREATE TABLE IF NOT EXISTS orders (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  customer_id     INTEGER REFERENCES customers(id),
  shopify_order_id TEXT,
  order_number    TEXT NOT NULL,
  status          TEXT DEFAULT 'pending' CHECK(status IN ('pending','confirmed','fulfilled','cancelled','refunded')),
  financial_status TEXT,
  fulfillment_status TEXT,
  subtotal        REAL NOT NULL,
  shipping_total  REAL DEFAULT 0,
  discount_total  REAL DEFAULT 0,
  tax_total       REAL DEFAULT 0,
  total           REAL NOT NULL,
  currency        TEXT DEFAULT 'THB',
  shipping_address TEXT,                  -- JSON
  line_items      TEXT,                   -- JSON
  notes           TEXT,
  created_at      INTEGER DEFAULT (unixepoch()),
  updated_at      INTEGER DEFAULT (unixepoch())
);
📁 Migration 004 — Commerce Features
-- ============================================
-- COUPONS
-- ============================================
CREATE TABLE IF NOT EXISTS coupons (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  code            TEXT NOT NULL,
  type            TEXT CHECK(type IN ('percentage','fixed','free_shipping')),
  value           REAL NOT NULL,
  min_order_amount REAL DEFAULT 0,
  max_uses        INTEGER,
  used_count      INTEGER DEFAULT 0,
  starts_at       INTEGER,
  expires_at      INTEGER,
  is_active       INTEGER DEFAULT 1,
  created_at      INTEGER DEFAULT (unixepoch()),
  UNIQUE(store_id, code)
);

-- ============================================
-- SHIPPING ZONES
-- ============================================
CREATE TABLE IF NOT EXISTS shipping_zones (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  name            TEXT NOT NULL,
  countries       TEXT,                   -- JSON array of country codes
  rates           TEXT,                   -- JSON array of {name, price, min_weight, max_weight}
  is_active       INTEGER DEFAULT 1,
  created_at      INTEGER DEFAULT (unixepoch())
);

-- ============================================
-- STAFF
-- ============================================
CREATE TABLE IF NOT EXISTS staff (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  email           TEXT NOT NULL,
  name            TEXT,
  role            TEXT DEFAULT 'staff' CHECK(role IN ('owner','admin','staff')),
  password_hash   TEXT,
  last_login_at   INTEGER,
  is_active       INTEGER DEFAULT 1,
  created_at      INTEGER DEFAULT (unixepoch()),
  UNIQUE(store_id, email)
);
📁 Migration 005 — Content & Analytics
-- ============================================
-- CUSTOM PAGES
-- ============================================
CREATE TABLE IF NOT EXISTS pages (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  title           TEXT NOT NULL,
  handle          TEXT NOT NULL,
  content         TEXT,                   -- HTML content
  seo_title       TEXT,
  seo_description TEXT,
  is_published    INTEGER DEFAULT 1,
  created_at      INTEGER DEFAULT (unixepoch()),
  UNIQUE(store_id, handle)
);

-- ============================================
-- BLOG POSTS
-- ============================================
CREATE TABLE IF NOT EXISTS blog_posts (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  title           TEXT NOT NULL,
  handle          TEXT NOT NULL,
  content         TEXT,
  excerpt         TEXT,
  author          TEXT,
  tags            TEXT,                   -- JSON array
  image_url       TEXT,
  is_published    INTEGER DEFAULT 1,
  published_at    INTEGER,
  created_at      INTEGER DEFAULT (unixepoch()),
  UNIQUE(store_id, handle)
);

-- ============================================
-- ANALYTICS EVENTS
-- ============================================
CREATE TABLE IF NOT EXISTS analytics_events (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  session_id      TEXT,
  event_type      TEXT NOT NULL,          -- pageview, add_to_cart, purchase, etc.
  page_url        TEXT,
  product_id      INTEGER,
  order_id        INTEGER,
  customer_id     INTEGER,
  metadata        TEXT,                   -- JSON
  created_at      INTEGER DEFAULT (unixepoch())
);

-- ============================================
-- NEWSLETTER SUBSCRIBERS
-- ============================================
CREATE TABLE IF NOT EXISTS newsletter_subscribers (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id        INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  email           TEXT NOT NULL,
  status          TEXT DEFAULT 'subscribed' CHECK(status IN ('subscribed','unsubscribed')),
  subscribed_at   INTEGER DEFAULT (unixepoch()),
  UNIQUE(store_id, email)
);
📁 Migration 006 — Indexes
-- Performance indexes
CREATE INDEX IF NOT EXISTS idx_products_store     ON products(store_id);
CREATE INDEX IF NOT EXISTS idx_products_shopify   ON products(shopify_id);
CREATE INDEX IF NOT EXISTS idx_variants_product   ON product_variants(product_id);
CREATE INDEX IF NOT EXISTS idx_orders_store       ON orders(store_id);
CREATE INDEX IF NOT EXISTS idx_orders_customer    ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_shopify     ON orders(shopify_order_id);
CREATE INDEX IF NOT EXISTS idx_customers_store    ON customers(store_id);
CREATE INDEX IF NOT EXISTS idx_customers_email    ON customers(store_id, email);
CREATE INDEX IF NOT EXISTS idx_analytics_store    ON analytics_events(store_id, created_at);
CREATE INDEX IF NOT EXISTS idx_coupons_code       ON coupons(store_id, code);
Deploy ไปที่ D1 ด้วยคำสั่ง:

wrangler d1 execute whatsstore-db --file=./migrations/001_core.sql
wrangler d1 execute whatsstore-db --file=./migrations/002_products.sql
wrangler d1 execute whatsstore-db --file=./migrations/003_orders.sql
wrangler d1 execute whatsstore-db --file=./migrations/004_commerce.sql
wrangler d1 execute whatsstore-db --file=./migrations/005_content.sql
wrangler d1 execute whatsstore-db --file=./migrations/006_indexes.sql
ต่อไปอยากให้ช่วยอะไรครับ?

Workers API routes — เขียน endpoint สำหรับแต่ละ table
Shopify Webhook sync — auto-sync orders/products จาก Shopify → D1
Auth middleware — JWT สำหรับ staff login
Shopify sync logic — เชื่อม D1 กับ Shopify data
Shopify → D1 Sync Logic
สองแนวทางหลัก: Webhook (real-time) + Polling (bulk/initial sync)

🔁 Architecture Overview
Shopify Store
    │
    ├── Webhooks (real-time) ──────→ Workers Route /webhooks/*
    │                                      │
    └── Admin GraphQL API ──────→ Workers Cron (bulk sync)
                                           │
                                           ▼
                                      D1 Database
                                           │
                                    WhatsStore Admin UI
📁 1. Webhook Handler (Real-time Sync)
// src/webhooks/index.ts
import { verifyShopifyWebhook } from './verify'
import { syncProduct, deleteProduct } from './products'
import { syncOrder } from './orders'
import { syncCustomer } from './customers'

export async function handleWebhook(request: Request, env: Env): Promise<Response> {
  const topic = request.headers.get('X-Shopify-Topic') ?? ''
  const shopDomain = request.headers.get('X-Shopify-Shop-Domain') ?? ''
  const hmac = request.headers.get('X-Shopify-Hmac-Sha256') ?? ''

  const body = await request.text()

  // ✅ Verify HMAC signature
  const isValid = await verifyShopifyWebhook(body, hmac, env.SHOPIFY_WEBHOOK_SECRET)
  if (!isValid) {
    return new Response('Unauthorized', { status: 401 })
  }

  const payload = JSON.parse(body)

  // Find store by shop domain
  const store = await env.DB.prepare(
    'SELECT * FROM stores WHERE shopify_domain = ?'
  ).bind(shopDomain).first()

  if (!store) return new Response('Store not found', { status: 404 })

  // Route by topic
  switch (topic) {
    case 'products/create':
    case 'products/update':
      await syncProduct(env.DB, store.id, payload)
      break
    case 'products/delete':
      await deleteProduct(env.DB, store.id, payload.id)
      break
    case 'orders/create':
    case 'orders/updated':
    case 'orders/paid':
      await syncOrder(env.DB, store.id, payload)
      break
    case 'customers/create':
    case 'customers/update':
      await syncCustomer(env.DB, store.id, payload)
      break
    case 'app/uninstalled':
      await env.DB.prepare(
        "UPDATE stores SET status = 'suspended' WHERE id = ?"
      ).bind(store.id).run()
      break
  }

  return new Response('OK', { status: 200 })
}
📁 2. HMAC Verification
// src/webhooks/verify.ts
export async function verifyShopifyWebhook(
  body: string,
  hmac: string,
  secret: string
): Promise<boolean> {
  const encoder = new TextEncoder()
  const key = await crypto.subtle.importKey(
    'raw',
    encoder.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign']
  )
  const signature = await crypto.subtle.sign('HMAC', key, encoder.encode(body))
  const computed = btoa(String.fromCharCode(...new Uint8Array(signature)))
  return computed === hmac
}
📁 3. Product Sync
// src/webhooks/products.ts
export async function syncProduct(db: D1Database, storeId: number, payload: any) {
  const {
    id, title, body_html, handle, status,
    product_type, vendor, tags, images, variants
  } = payload

  // Upsert product
  await db.prepare(`
    INSERT INTO products (store_id, shopify_id, title, description, handle, status, product_type, vendor, tags, images, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, unixepoch())
    ON CONFLICT(store_id, handle) DO UPDATE SET
      title = excluded.title,
      description = excluded.description,
      status = excluded.status,
      product_type = excluded.product_type,
      vendor = excluded.vendor,
      tags = excluded.tags,
      images = excluded.images,
      updated_at = unixepoch()
  `).bind(
    storeId,
    `gid://shopify/Product/${id}`,
    title,
    body_html,
    handle,
    status,
    product_type,
    vendor,
    JSON.stringify(tags?.split(', ') ?? []),
    JSON.stringify(images?.map((img: any) => img.src) ?? [])
  ).run()

  // Get product id from D1
  const product = await db.prepare(
    'SELECT id FROM products WHERE store_id = ? AND handle = ?'
  ).bind(storeId, handle).first()

  if (!product) return

  // Upsert variants
  for (const variant of variants ?? []) {
    await db.prepare(`
      INSERT INTO product_variants 
        (product_id, store_id, shopify_variant_id, title, sku, price, compare_at_price, inventory_qty, option1, option2, option3)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(rowid) DO UPDATE SET
        price = excluded.price,
        compare_at_price = excluded.compare_at_price,
        inventory_qty = excluded.inventory_qty,
        sku = excluded.sku
    `).bind(
      product.id, storeId,
      `gid://shopify/ProductVariant/${variant.id}`,
      variant.title, variant.sku,
      parseFloat(variant.price),
      variant.compare_at_price ? parseFloat(variant.compare_at_price) : null,
      variant.inventory_quantity ?? 0,
      variant.option1, variant.option2, variant.option3
    ).run()
  }
}

export async function deleteProduct(db: D1Database, storeId: number, shopifyId: string) {
  await db.prepare(
    "UPDATE products SET status = 'archived' WHERE store_id = ? AND shopify_id = ?"
  ).bind(storeId, `gid://shopify/Product/${shopifyId}`).run()
}
📁 4. Order Sync
// src/webhooks/orders.ts
export async function syncOrder(db: D1Database, storeId: number, payload: any) {
  const {
    id, order_number, financial_status, fulfillment_status,
    subtotal_price, total_shipping_price_set, total_discounts,
    total_tax, total_price, currency,
    shipping_address, line_items, note, customer
  } = payload

  // Upsert customer first
  let customerId: number | null = null
  if (customer?.email) {
    await db.prepare(`
      INSERT INTO customers (store_id, shopify_id, email, phone, first_name, last_name)
      VALUES (?, ?, ?, ?, ?, ?)
      ON CONFLICT(store_id, email) DO UPDATE SET
        shopify_id = excluded.shopify_id,
        phone = excluded.phone,
        first_name = excluded.first_name,
        last_name = excluded.last_name
    `).bind(
      storeId,
      `gid://shopify/Customer/${customer.id}`,
      customer.email, customer.phone,
      customer.first_name, customer.last_name
    ).run()

    const c = await db.prepare(
      'SELECT id FROM customers WHERE store_id = ? AND email = ?'
    ).bind(storeId, customer.email).first()
    customerId = c?.id as number ?? null
  }

  // Upsert order
  await db.prepare(`
    INSERT INTO orders 
      (store_id, customer_id, shopify_order_id, order_number, financial_status, 
       fulfillment_status, subtotal, shipping_total, discount_total, tax_total, 
       total, currency, shipping_address, line_items, notes, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, unixepoch())
    ON CONFLICT(rowid) DO UPDATE SET
      financial_status = excluded.financial_status,
      fulfillment_status = excluded.fulfillment_status,
      total = excluded.total,
      updated_at = unixepoch()
  `).bind(
    storeId, customerId,
    `gid://shopify/Order/${id}`,
    String(order_number),
    financial_status, fulfillment_status,
    parseFloat(subtotal_price),
    parseFloat(total_shipping_price_set?.shop_money?.amount ?? '0'),
    parseFloat(total_discounts),
    parseFloat(total_tax),
    parseFloat(total_price),
    currency,
    JSON.stringify(shipping_address),
    JSON.stringify(line_items?.map((item: any) => ({
      product_id: item.product_id,
      variant_id: item.variant_id,
      title: item.title,
      quantity: item.quantity,
      price: item.price
    }))),
    note
  ).run()

  // Update customer stats
  if (customerId) {
    await db.prepare(`
      UPDATE customers SET
        total_spent = (SELECT COALESCE(SUM(total), 0) FROM orders WHERE customer_id = ? AND store_id = ?),
        orders_count = (SELECT COUNT(*) FROM orders WHERE customer_id = ? AND store_id = ?)
      WHERE id = ?
    `).bind(customerId, storeId, customerId, storeId, customerId).run()
  }
}
📁 5. Bulk Initial Sync (Cron)
// src/cron/shopify-sync.ts
// wrangler.toml: [triggers] crons = ["0 2 * * *"]  (ทุกคืน 02:00 UTC)

export async function bulkSync(env: Env) {
  const stores = await env.DB.prepare(
    "SELECT * FROM stores WHERE status = 'active' AND shopify_token IS NOT NULL"
  ).all()

  for (const store of stores.results) {
    await syncStoreProducts(env.DB, store)
    await syncStoreOrders(env.DB, store)
  }
}

async function shopifyGraphQL(domain: string, token: string, query: string, variables = {}) {
  const res = await fetch(`https://${domain}/admin/api/2025-01/graphql.json`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'X-Shopify-Access-Token': token as string
    },
    body: JSON.stringify({ query, variables })
  })
  return res.json()
}

async function syncStoreProducts(db: D1Database, store: any) {
  const query = `
    query ($cursor: String) {
      products(first: 50, after: $cursor) {
        pageInfo { hasNextPage endCursor }
        nodes {
          id title descriptionHtml handle status
          productType vendor tags
          images(first: 5) { nodes { url } }
          variants(first: 20) {
            nodes {
              id title sku price compareAtPrice
              inventoryQuantity
              selectedOptions { name value }
            }
          }
        }
      }
    }
  `

  let cursor = null
  let hasNextPage = true

  while (hasNextPage) {
    const data: any = await shopifyGraphQL(
      store.shopify_domain, store.shopify_token, query, { cursor }
    )
    const { nodes, pageInfo } = data.data.products

    for (const product of nodes) {
      // Transform GraphQL format → REST-like format แล้ว sync
      await syncProduct(db, store.id, transformProduct(product))
    }

    hasNextPage = pageInfo.hasNextPage
    cursor = pageInfo.endCursor
  }
}

function transformProduct(node: any) {
  return {
    id: node.id.replace('gid://shopify/Product/', ''),
    title: node.title,
    body_html: node.descriptionHtml,
    handle: node.handle,
    status: node.status.toLowerCase(),
    product_type: node.productType,
    vendor: node.vendor,
    tags: node.tags.join(', '),
    images: node.images.nodes.map((img: any) => ({ src: img.url })),
    variants: node.variants.nodes.map((v: any) => ({
      id: v.id.replace('gid://shopify/ProductVariant/', ''),
      title: v.title,
      sku: v.sku,
      price: v.price,
      compare_at_price: v.compareAtPrice,
      inventory_quantity: v.inventoryQuantity,
      option1: v.selectedOptions[0]?.value,
      option2: v.selectedOptions[1]?.value,
      option3: v.selectedOptions[2]?.value,
    }))
  }
}
📁 6. Register Webhooks (One-time Setup)
// src/setup/register-webhooks.ts
const WEBHOOKS = [
  'products/create', 'products/update', 'products/delete',
  'orders/create', 'orders/updated', 'orders/paid',
  'customers/create', 'customers/update',
  'app/uninstalled'
]

export async function registerWebhooks(shopDomain: string, token: string, workerUrl: string) {
  for (const topic of WEBHOOKS) {
    await fetch(`https://${shopDomain}/admin/api/2025-01/webhooks.json`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-Shopify-Access-Token': token
      },
      body: JSON.stringify({
        webhook: {
          topic,
          address: `${workerUrl}/webhooks/${topic.replace('/', '-')}`,
          format: 'json'
        }
      })
    })
  }
}
📁 7. wrangler.toml
name = "whatsstore"
main = "src/index.ts"
compatibility_date = "2025-01-01"

[[d1_databases]]
binding = "DB"
database_name = "whatsstore-db"
database_id = "YOUR_D1_DATABASE_ID"

[vars]
SHOPIFY_WEBHOOK_SECRET = "your-webhook-secret"

[triggers]
crons = ["0 2 * * *"]  # Bulk sync ทุกคืน 02:00 UTC
ขั้นตอนถัดไปที่แนะนำ:

Auth middleware — JWT login สำหรับ staff + session management
Workers API routes — REST endpoints สำหรับ WhatsStore UI เรียกใช้
OAuth flow — Shopify App install + token exc