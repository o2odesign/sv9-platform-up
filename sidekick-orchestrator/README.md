# Sidekick Orchestrator - Project Recovery

## Overview
This project was recovered from Cloudflare Workers after local files were deleted by CleanMyMac.

## Cloudflare Worker Details
- **Worker Name:** sidekick-orchestrator
- **Latest Version:** 85dc32e9-9058-4e8d-bd6e-4263be984403 (2026-05-20)
- **Compatibility Date:** 2026-01-01
- **Handlers:** fetch

## D1 Database
- **Database Name:** o2o-db
- **Database ID:** 5ac5d40a-b3fe-4c7a-87df-0afbbd2d35a0
- **Region:** APAC
- **Size:** 1.18 MB
- **Tables:** 49 tables

## Database Schema
The database contains multiple applications/systems:

### Core Tables
- `users` - User accounts (admin accounts found)
- `shops` - Shop management (LINE bot shops)
- `conversations` - Chat conversations
- `orders` - Order management
- `products` - Product catalog

### BMW Parts System (bmw_*)
- `bmw_users` - BMW system users
- `bmw_products` - BMW parts catalog
- `bmw_manufacturers` - Parts manufacturers
- `bmw_models` - BMW vehicle models
- `bmw_categories` - Product categories
- `bmw_suppliers` - Parts suppliers
- `bmw_dealer_orders` - Dealer orders
- `bmw_customer_orders` - Customer orders
- `bmw_purchase_orders` - Purchase orders
- And more...

### Game System
- `players` - Game player accounts
- `game_orders` - Game orders
- `game_order_line_items` - Order line items
- `delivery_logs` - Delivery tracking

### Other Systems
- `farmers` - Farmer management
- `insurance_plans` - Insurance plans
- `policies` - Insurance policies
- `claims` - Insurance claims
- `clients` - Client management
- `projects` - Project management
- `quotes` - Quote management
- And more...

## Secrets
The worker has the following secrets configured:
- AI_GATEWAY_TOKEN
- BYAERO_API_TOKEN
- FARMHUB_API_KEY
- ORCHESTRATOR_API_KEY

## Bindings
- `env.ORCHESTRATOR_AGENT` - Durable Object (OrchestratorAgent)
- `env.DB` - D1 Database (o2o-db)

## Recovery Files
- `schema.json` - Complete database schema in JSON format
- `schema.sql` - Complete database schema in SQL format
- `wrangler.toml` - Cloudflare Workers configuration

## Next Steps
1. **Recover Worker Code:** The actual worker source code still needs to be retrieved from Cloudflare
2. **Backup Database:** Export important data from D1 database
3. **Restore Development Environment:** Set up local development environment

## Commands

### View Database Tables
```bash
wrangler d1 execute o2o-db --remote --command="SELECT name FROM sqlite_master WHERE type='table'"
```

### Query Specific Table
```bash
wrangler d1 execute o2o-db --remote --command="SELECT * FROM shops LIMIT 10"
```

### Export Schema
```bash
wrangler d1 execute o2o-db --remote --command="SELECT sql FROM sqlite_master WHERE type='table'" --json > schema.json
```

## Notes
- The database contains multiple systems in a single database
- Latest deployment was on 2026-05-20
- Worker has Workers AI binding configured
- Database is located in APAC region (Singapore)
