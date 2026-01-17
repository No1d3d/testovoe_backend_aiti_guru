INSERT INTO categories (id, name, parent_id) VALUES
  (1, 'Бытовая техника', NULL),
  (2, 'Стиральные машины', 1),
  (3, 'Холодильники', 2),
  (4, 'однокамерные', 3),
  (5, 'двухкамерные', 3),
  (6, 'Телевизоры', 2),
  (7, 'Компьютеры', NULL),
  (8, 'Ноутбуки', 7),
  (9, '17\"', 8),
  (10, '19\"', 8),
  (11, 'Моноблоки', 7)
ON CONFLICT (id) DO NOTHING;

INSERT INTO products (id, name, price, quantity, category_id) VALUES
  (1, 'Холодильник однокамерный A', 26999, 10, 4),
  (2, 'Холодильник двухкамерный B', 32499, 5, 5),
  (3, 'Телевизор 55" C', 45000, 2, 6),
  (4, 'Ноутбук 17" D', 75000, 7, 9),
  (5, 'Ноутбук 19" E', 92000, 4, 10),
  (6, 'Моноблок F', 100000, 1, 11)
ON CONFLICT (id) DO NOTHING;

INSERT INTO clients (id, name, address) VALUES
  (1, 'ООО DiEnEs', 'г. Москва, ул. Ленина, 1'),
  (2, 'ООО MarkeTech', 'г. Санкт-Петербург, Невский пр., 10')
ON CONFLICT (id) DO NOTHING;

INSERT INTO orders (id, client_id, created_at) VALUES
  (1, 1, NOW()),
  (2, 2, NOW())
ON CONFLICT (id) DO NOTHING;

INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
  (1, 1, 2, 26999),
  (1, 3, 1, 45000),
  (2, 4, 1, 75000),
  (2, 2, 1, 32499)
ON CONFLICT DO NOTHING;
