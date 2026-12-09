CREATE TABLE IF NOT EXISTS todos (
  id SERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO todos (title) VALUES ('Learn Docker'), ('Dockerize this app');
