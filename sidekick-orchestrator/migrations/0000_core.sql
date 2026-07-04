-- Migration 0000: Core/Auth

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  name TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'user',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS user_credits (
  user_id TEXT PRIMARY KEY,
  balance INTEGER DEFAULT 0,
  plan TEXT DEFAULT 'starter',
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS email_verifications (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  email TEXT,
  token TEXT,
  user_id TEXT,
  expires_at TEXT,
  verified_at TEXT,
  created_at TEXT
);

CREATE TABLE IF NOT EXISTS clients (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  company TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS projects (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  client_id INTEGER,
  name TEXT NOT NULL,
  description TEXT DEFAULT '',
  package_type TEXT DEFAULT 'pay_per_image',
  image_count INTEGER DEFAULT 10,
  resolution TEXT DEFAULT '4k',
  use_face_ref INTEGER DEFAULT 0,
  revisions INTEGER DEFAULT 2,
  delivery_time TEXT DEFAULT '48h',
  total_price REAL DEFAULT 0,
  status TEXT DEFAULT 'new',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (client_id) REFERENCES clients(id)
);

CREATE TABLE IF NOT EXISTS quotes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  client_id INTEGER,
  project_id INTEGER,
  package_type TEXT,
  image_count INTEGER,
  resolution TEXT,
  use_face_ref INTEGER DEFAULT 0,
  revisions INTEGER,
  delivery_time TEXT,
  total_price REAL,
  status TEXT DEFAULT 'draft',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (client_id) REFERENCES clients(id)
);

CREATE TABLE IF NOT EXISTS CustomerQuotes (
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

CREATE TABLE IF NOT EXISTS PortfolioProjects (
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
