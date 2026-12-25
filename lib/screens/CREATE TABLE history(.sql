CREATE TABLE history(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  image_path TEXT NOT NULL,
  created_at TEXT NOT NULL,
  total INTEGER NOT NULL,
  inference_ms INTEGER NOT NULL,
  counts TEXT NOT NULL,
  details TEXT NOT NULL
);