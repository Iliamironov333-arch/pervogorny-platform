-- Additive migration for the Pervogorny platform. Existing enterprise tables are preserved.
CREATE TABLE IF NOT EXISTS employee_balances (
  employee_id TEXT PRIMARY KEY REFERENCES employees(id),
  cups REAL NOT NULL DEFAULT 0 CHECK(cups >= 0),
  percent REAL NOT NULL DEFAULT 0 CHECK(percent >= 0),
  emeralds REAL NOT NULL DEFAULT 0 CHECK(emeralds >= 0),
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS emerald_transactions (
  id TEXT PRIMARY KEY, employee_id TEXT NOT NULL REFERENCES employees(id),
  amount REAL NOT NULL CHECK(amount <> 0), operation TEXT NOT NULL,
  reason TEXT NOT NULL, source_type TEXT, source_id TEXT,
  actor_user_id TEXT REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS rank_assignments (
  id TEXT PRIMARY KEY, employee_id TEXT NOT NULL REFERENCES employees(id),
  title_id TEXT NOT NULL REFERENCES titles(id), assigned_by TEXT REFERENCES users(id),
  assigned_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, revoked_at TEXT,
  UNIQUE(employee_id,title_id)
);
CREATE TABLE IF NOT EXISTS task_reward_rules (
  task_id TEXT PRIMARY KEY REFERENCES tasks(id), reward_percent REAL NOT NULL DEFAULT 0,
  reward_emeralds REAL NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS fine_ledger (
  id TEXT PRIMARY KEY, employee_id TEXT NOT NULL REFERENCES employees(id),
  currency TEXT NOT NULL CHECK(currency IN ('cups','percent','emeralds')),
  amount REAL NOT NULL CHECK(amount > 0), reason TEXT NOT NULL,
  issued_by TEXT REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS shop_categories (
  id TEXT PRIMARY KEY, code TEXT NOT NULL UNIQUE, name TEXT NOT NULL,
  active INTEGER NOT NULL DEFAULT 1, sort_order INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS shop_items (
  id TEXT PRIMARY KEY, category_id TEXT NOT NULL REFERENCES shop_categories(id),
  name TEXT NOT NULL, description TEXT, price_emeralds REAL NOT NULL CHECK(price_emeralds >= 0),
  active INTEGER NOT NULL DEFAULT 1, sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS shop_purchases (
  id TEXT PRIMARY KEY, employee_id TEXT NOT NULL REFERENCES employees(id),
  item_id TEXT NOT NULL REFERENCES shop_items(id), item_name TEXT NOT NULL,
  price_emeralds REAL NOT NULL, status TEXT NOT NULL DEFAULT 'new',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS notifications (
  id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id),
  type TEXT NOT NULL, title TEXT NOT NULL, body TEXT NOT NULL,
  read_at TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS withdrawal_requests (
  id TEXT PRIMARY KEY, employee_id TEXT NOT NULL REFERENCES employees(id),
  currency TEXT NOT NULL CHECK(currency IN ('cups','percent','emeralds')),
  amount REAL NOT NULL CHECK(amount > 0), note TEXT,
  status TEXT NOT NULL DEFAULT 'pending', reviewed_by TEXT REFERENCES users(id),
  reviewed_at TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_assignments_employee ON task_assignments(employee_id,status);
CREATE INDEX IF NOT EXISTS idx_announcements_published ON announcements(status,published_at);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id,read_at,created_at);
CREATE INDEX IF NOT EXISTS idx_shop_items_category ON shop_items(category_id,active,sort_order);
INSERT OR IGNORE INTO titles(id,name,description,active,sort_order) VALUES
 ('rank-advisor','Советник','Ранг ответственности и доверия',1,1),
 ('rank-secretary','Секретарь','Ранг ответственности и доверия',1,2),
 ('rank-butler','Дворецкий','Ранг ответственности и доверия',1,3),
 ('rank-moderator','Модератор','Ранг ответственности и доверия',1,4),
 ('rank-boss-substitute','Заменитель босса','Ранг ответственности и доверия',1,5);
INSERT OR IGNORE INTO professions(id,name,description,active,sort_order) VALUES
 ('profession-guard','Охранник','Охрана и безопасность',1,1),
 ('profession-builder','Строитель','Строительство и обслуживание объектов',1,2),
 ('profession-guard-builder','Охранник / строитель','Охрана, строительство и обслуживание объектов',1,4),
 ('profession-secretary','Секретарь','Организационная и административная работа',1,3);
INSERT OR IGNORE INTO employees(id,full_name,profession_id,status,joined_at) VALUES
 ('emp-stepa','Стёпа','profession-guard-builder','active',CURRENT_TIMESTAMP),
 ('emp-leo','Лео',NULL,'active',CURRENT_TIMESTAMP),
 ('emp-katya','Катя','profession-secretary','active',CURRENT_TIMESTAMP),
 ('emp-andrey','Андрей','profession-guard','active',CURRENT_TIMESTAMP);
INSERT OR IGNORE INTO employee_balances(employee_id,cups,percent,emeralds) SELECT id,0,0,0 FROM employees WHERE user_id=(SELECT id FROM users WHERE role_id='role-owner' LIMIT 1);
INSERT OR IGNORE INTO employee_balances(employee_id,cups,percent,emeralds) VALUES
 ('emp-stepa',3800,283,0),('emp-leo',230,0,0),('emp-katya',3500,342,0),('emp-andrey',2600,53,0);
INSERT OR IGNORE INTO rank_assignments(id,employee_id,title_id) VALUES
 ('rank-stepa-moderator','emp-stepa','rank-moderator'),
 ('rank-katya-secretary','emp-katya','rank-secretary');
INSERT OR IGNORE INTO shop_categories(id,code,name,sort_order) VALUES
 ('shop-tolan','tolan','Магазин для Tolan',1),
 ('shop-colours','colours','Магазин для Colours',2),
 ('shop-tasks','tasks','Магазин для Tasks',3);
-- Tolan and Беседка deliberately share the same category/catalog.
INSERT OR IGNORE INTO schema_migrations(version,name) VALUES (2,'pervogorny_platform_features');
