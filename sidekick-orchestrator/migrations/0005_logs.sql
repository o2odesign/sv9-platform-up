-- Migration 0005: Logs & Analytics Domain

CREATE TABLE IF NOT EXISTS usage_logs (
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

CREATE TABLE IF NOT EXISTS tool_usage (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tool_name TEXT,
  input_data TEXT,
  output_data TEXT,
  execution_time_ms INTEGER,
  created_at TEXT
);

CREATE TABLE IF NOT EXISTS ai_search_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  query TEXT,
  result_count INTEGER,
  retrieval_type TEXT,
  created_at TEXT
);

CREATE TABLE IF NOT EXISTS ai_chat_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  query TEXT,
  response_tokens INTEGER,
  model TEXT,
  created_at TEXT
);

CREATE TABLE IF NOT EXISTS indexed_documents (
  id TEXT PRIMARY KEY,
  content TEXT,
  metadata TEXT,
  created_at TEXT
);

CREATE TABLE IF NOT EXISTS hardware_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  shop TEXT NOT NULL,
  event TEXT NOT NULL,
  timestamp INTEGER NOT NULL,
  metadata TEXT
);
