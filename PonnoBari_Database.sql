-- PonnoBari e-commerce database | MySQL 8.0+ | utf8mb4
-- Import this file using phpMyAdmin > Import, or: mysql -u root -p < PonnoBari_Database.sql
CREATE DATABASE IF NOT EXISTS ponnobari_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ponnobari_db;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(20) NOT NULL UNIQUE,
  email VARCHAR(190) NULL UNIQUE,
  password_hash VARCHAR(255) NULL,
  role ENUM('administrator','marketing','customer') NOT NULL DEFAULT 'customer',
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  phone_verified_at DATETIME NULL,
  last_login_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_users_role_active(role,is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS otp_verifications (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  phone VARCHAR(20) NOT NULL,
  otp_hash VARCHAR(255) NOT NULL,
  purpose ENUM('login','signup','checkout') NOT NULL DEFAULT 'login',
  expires_at DATETIME NOT NULL,
  verified_at DATETIME NULL,
  attempts TINYINT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_otp_phone_purpose(phone,purpose,created_at),
  INDEX idx_otp_expiry(expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS categories (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  slug VARCHAR(100) NOT NULL UNIQUE,
  description VARCHAR(255) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS products (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  category_id INT UNSIGNED NOT NULL,
  name VARCHAR(180) NOT NULL,
  description TEXT NULL,
  price DECIMAL(12,2) NOT NULL,
  stock INT UNSIGNED NOT NULL DEFAULT 0,
  image_url VARCHAR(1000) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_products_category FOREIGN KEY(category_id) REFERENCES categories(id),
  INDEX idx_products_category_price(category_id,price),
  INDEX idx_products_active(is_active,name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS customer_addresses (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  recipient_name VARCHAR(120) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  address_line TEXT NOT NULL,
  area VARCHAR(120) NULL,
  city VARCHAR(120) NOT NULL,
  postal_code VARCHAR(20) NULL,
  latitude DECIMAL(10,7) NULL,
  longitude DECIMAL(10,7) NULL,
  is_default TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_address_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_address_user(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS carts (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL UNIQUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_cart_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS cart_items (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  cart_id BIGINT UNSIGNED NOT NULL,
  product_id BIGINT UNSIGNED NOT NULL,
  quantity INT UNSIGNED NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_cartitem_cart FOREIGN KEY(cart_id) REFERENCES carts(id) ON DELETE CASCADE,
  CONSTRAINT fk_cartitem_product FOREIGN KEY(product_id) REFERENCES products(id),
  UNIQUE KEY uq_cart_product(cart_id,product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS orders (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  order_number VARCHAR(32) NOT NULL UNIQUE,
  customer_id BIGINT UNSIGNED NOT NULL,
  customer_name VARCHAR(120) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  delivery_address TEXT NOT NULL,
  latitude DECIMAL(10,7) NULL,
  longitude DECIMAL(10,7) NULL,
  subtotal DECIMAL(12,2) NOT NULL,
  delivery_fee DECIMAL(12,2) NOT NULL DEFAULT 0,
  discount DECIMAL(12,2) NOT NULL DEFAULT 0,
  total DECIMAL(12,2) NOT NULL,
  payment_method ENUM('cash_on_delivery','bkash','nagad','card') NOT NULL DEFAULT 'cash_on_delivery',
  payment_status ENUM('unpaid','paid','refunded') NOT NULL DEFAULT 'unpaid',
  order_status ENUM('pending','confirmed','processing','shipped','delivered','cancelled') NOT NULL DEFAULT 'pending',
  placed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_customer FOREIGN KEY(customer_id) REFERENCES users(id),
  INDEX idx_orders_customer_date(customer_id,placed_at),
  INDEX idx_orders_status_date(order_status,placed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS order_items (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT UNSIGNED NOT NULL,
  product_id BIGINT UNSIGNED NULL,
  product_name VARCHAR(180) NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  line_total DECIMAL(12,2) NOT NULL,
  CONSTRAINT fk_orderitem_order FOREIGN KEY(order_id) REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_orderitem_product FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE SET NULL,
  INDEX idx_order_items_product(product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS marketing_assignments (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT UNSIGNED NOT NULL UNIQUE,
  assigned_to BIGINT UNSIGNED NULL,
  status ENUM('new','contacted','resolved') NOT NULL DEFAULT 'new',
  notes TEXT NULL,
  assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_marketing_order FOREIGN KEY(order_id) REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_marketing_user FOREIGN KEY(assigned_to) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_marketing_status(status,assigned_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS reviews (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT UNSIGNED NOT NULL,
  customer_id BIGINT UNSIGNED NOT NULL,
  order_item_id BIGINT UNSIGNED NULL,
  rating TINYINT UNSIGNED NOT NULL,
  review_text TEXT NULL,
  is_approved TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_review_rating CHECK(rating BETWEEN 1 AND 5),
  CONSTRAINT fk_review_product FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE,
  CONSTRAINT fk_review_customer FOREIGN KEY(customer_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_review_orderitem FOREIGN KEY(order_item_id) REFERENCES order_items(id) ON DELETE SET NULL,
  INDEX idx_reviews_product_approved(product_id,is_approved)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS marketing_campaigns (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  created_by BIGINT UNSIGNED NOT NULL,
  title VARCHAR(180) NOT NULL,
  description TEXT NULL,
  start_date DATE NULL,
  end_date DATE NULL,
  status ENUM('draft','scheduled','active','completed','cancelled') NOT NULL DEFAULT 'draft',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_campaign_creator FOREIGN KEY(created_by) REFERENCES users(id),
  INDEX idx_campaign_status_dates(status,start_date,end_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS campaign_products (
  campaign_id BIGINT UNSIGNED NOT NULL,
  product_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY(campaign_id,product_id),
  CONSTRAINT fk_cp_campaign FOREIGN KEY(campaign_id) REFERENCES marketing_campaigns(id) ON DELETE CASCADE,
  CONSTRAINT fk_cp_product FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS customer_interactions (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  customer_id BIGINT UNSIGNED NULL,
  campaign_id BIGINT UNSIGNED NULL,
  order_id BIGINT UNSIGNED NULL,
  interaction_type ENUM('view','click','contacted','response','purchase','other') NOT NULL,
  details TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_interaction_customer FOREIGN KEY(customer_id) REFERENCES users(id) ON DELETE SET NULL,
  CONSTRAINT fk_interaction_campaign FOREIGN KEY(campaign_id) REFERENCES marketing_campaigns(id) ON DELETE SET NULL,
  CONSTRAINT fk_interaction_order FOREIGN KEY(order_id) REFERENCES orders(id) ON DELETE SET NULL,
  INDEX idx_interactions_type_date(interaction_type,created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE OR REPLACE VIEW v_admin_sales_summary AS
SELECT COUNT(*) AS total_orders,
       COALESCE(SUM(CASE WHEN order_status <> 'cancelled' THEN total ELSE 0 END),0) AS gross_sales,
       COALESCE(AVG(CASE WHEN order_status <> 'cancelled' THEN total END),0) AS average_order_value,
       SUM(order_status='delivered') AS delivered_orders
FROM orders;
CREATE OR REPLACE VIEW v_product_review_summary AS
SELECT p.id AS product_id, p.name, COALESCE(ROUND(AVG(r.rating),1),0) AS average_rating,
       COUNT(r.id) AS review_count
FROM products p LEFT JOIN reviews r ON r.product_id=p.id AND r.is_approved=1
GROUP BY p.id,p.name;
SET FOREIGN_KEY_CHECKS = 1;

-- Seed product categories
INSERT INTO categories(name,slug) VALUES ('Clothes','clothes'),('Shoes','shoes'),('Watches','watches'),('Accessories','accessories') ON DUPLICATE KEY UPDATE name=VALUES(name);

-- Seed the 50 demo products from the supplied PonnoBari frontend.
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 1,id,'Classic Olive Polo','Quality classic olive polo selected for everyday comfort and style.',1499,10,'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 2,id,'White Cotton Shirt','Quality white cotton shirt selected for everyday comfort and style.',1899,17,'https://images.unsplash.com/photo-1598033129183-c4f50c736f10?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 3,id,'Denim Jacket','Quality denim jacket selected for everyday comfort and style.',2799,24,'https://images.unsplash.com/photo-1543076447-215ad9ba6923?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 4,id,'Everyday Hoodie','Quality everyday hoodie selected for everyday comfort and style.',2199,31,'https://images.unsplash.com/photo-1556821840-3a63f95609a7?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 5,id,'Slim Fit Jeans','Quality slim fit jeans selected for everyday comfort and style.',1999,38,'https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 6,id,'Casual T-Shirt','Quality casual t-shirt selected for everyday comfort and style.',899,45,'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 7,id,'Linen Summer Shirt','Quality linen summer shirt selected for everyday comfort and style.',1699,13,'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 8,id,'Formal Trousers','Quality formal trousers selected for everyday comfort and style.',1799,20,'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 9,id,'Printed Shirt','Quality printed shirt selected for everyday comfort and style.',1599,27,'https://images.unsplash.com/photo-1603252109303-2751441dd157?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 10,id,'Casual Dress','Quality casual dress selected for everyday comfort and style.',2499,34,'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 11,id,'Formal Blazer','Quality formal blazer selected for everyday comfort and style.',4599,41,'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 12,id,'Knit Sweater','Quality knit sweater selected for everyday comfort and style.',2299,48,'https://images.unsplash.com/photo-1618354691373-d851c5c3a990?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 13,id,'Cargo Pants','Quality cargo pants selected for everyday comfort and style.',2099,16,'https://images.unsplash.com/photo-1517438476312-10d79c077509?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 14,id,'Navy Polo Shirt','Quality navy polo shirt selected for everyday comfort and style.',1399,23,'https://images.unsplash.com/photo-1520975958225-5e3f1f3f8c7b?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 15,id,'Sportswear Set','Quality sportswear set selected for everyday comfort and style.',2899,30,'https://images.unsplash.com/photo-1538805060514-97d9cc17730c?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 16,id,'White Sneakers','Quality white sneakers selected for everyday comfort and style.',3499,37,'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 17,id,'Running Shoes','Quality running shoes selected for everyday comfort and style.',4299,44,'https://images.unsplash.com/photo-1495555961986-6d4c1ecb7be3?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 18,id,'Leather Loafers','Quality leather loafers selected for everyday comfort and style.',3899,12,'https://images.unsplash.com/photo-1614252369475-531eba835eb1?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 19,id,'Canvas Slip-ons','Quality canvas slip-ons selected for everyday comfort and style.',1899,19,'https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 20,id,'High-top Sneakers','Quality high-top sneakers selected for everyday comfort and style.',3799,26,'https://images.unsplash.com/photo-1460353581641-37baddab0fa2?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 21,id,'Trail Running Shoes','Quality trail running shoes selected for everyday comfort and style.',4999,33,'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 22,id,'Brown Casual Shoes','Quality brown casual shoes selected for everyday comfort and style.',3299,40,'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 23,id,'Black Formal Shoes','Quality black formal shoes selected for everyday comfort and style.',3999,47,'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 24,id,'Everyday Sandals','Quality everyday sandals selected for everyday comfort and style.',1299,15,'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 25,id,'Training Shoes','Quality training shoes selected for everyday comfort and style.',3699,22,'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='shoes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 26,id,'Minimal Leather Watch','Quality minimal leather watch selected for everyday comfort and style.',6499,29,'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 27,id,'Silver Mesh Watch','Quality silver mesh watch selected for everyday comfort and style.',5299,36,'https://images.unsplash.com/photo-1524805444758-089113d48a6d?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 28,id,'Black Dial Watch','Quality black dial watch selected for everyday comfort and style.',5999,43,'https://images.unsplash.com/photo-1524592094714-0f0654e20314?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 29,id,'Digital Sport Watch','Quality digital sport watch selected for everyday comfort and style.',2499,11,'https://images.unsplash.com/photo-1523170335258-f5ed11844a49?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 30,id,'Rose Gold Watch','Quality rose gold watch selected for everyday comfort and style.',7299,18,'https://images.unsplash.com/photo-1434056886845-dac89ffe9b56?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 31,id,'Brown Strap Watch','Quality brown strap watch selected for everyday comfort and style.',4799,25,'https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 32,id,'Chronograph Watch','Quality chronograph watch selected for everyday comfort and style.',8999,32,'https://images.unsplash.com/photo-1526045431048-f857369baa09?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 33,id,'Minimal Silver Watch','Quality minimal silver watch selected for everyday comfort and style.',5599,39,'https://images.unsplash.com/photo-1547996160-81dfa63595aa?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 34,id,'Smart Fitness Watch','Quality smart fitness watch selected for everyday comfort and style.',3999,46,'https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 35,id,'Classic Dress Watch','Quality classic dress watch selected for everyday comfort and style.',6899,14,'https://images.unsplash.com/photo-1522312346375-d1a52e2b99b3?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 36,id,'Leather Wallet','Quality leather wallet selected for everyday comfort and style.',1199,21,'https://images.unsplash.com/photo-1627123424574-724758594e93?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 37,id,'Everyday Backpack','Quality everyday backpack selected for everyday comfort and style.',2499,28,'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 38,id,'Canvas Tote Bag','Quality canvas tote bag selected for everyday comfort and style.',999,35,'https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 39,id,'Classic Sunglasses','Quality classic sunglasses selected for everyday comfort and style.',1599,42,'https://images.unsplash.com/photo-151N?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 40,id,'Leather Belt','Quality leather belt selected for everyday comfort and style.',899,10,'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 41,id,'Baseball Cap','Quality baseball cap selected for everyday comfort and style.',699,17,'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 42,id,'Travel Backpack','Quality travel backpack selected for everyday comfort and style.',3199,24,'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 43,id,'Wireless Earbuds Case','Quality wireless earbuds case selected for everyday comfort and style.',599,31,'https://images.unsplash.com/photo-1606220945770-b5b6c2c55bf1?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 44,id,'Water Bottle','Quality water bottle selected for everyday comfort and style.',799,38,'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 45,id,'Socks Pack','Quality socks pack selected for everyday comfort and style.',399,45,'https://images.unsplash.com/photo-1586350977771-b3b0abc8a3e0?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 46,id,'Leather Crossbody Bag','Quality leather crossbody bag selected for everyday comfort and style.',2799,13,'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 47,id,'Olive Baseball Cap','Quality olive baseball cap selected for everyday comfort and style.',749,20,'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 48,id,'Travel Pouch','Quality travel pouch selected for everyday comfort and style.',649,27,'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='accessories' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 49,id,'Premium Casual Shirt','Quality premium casual shirt selected for everyday comfort and style.',2199,34,'https://images.unsplash.com/photo-1603252109303-2751441dd157?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='clothes' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);
INSERT INTO products(id,category_id,name,description,price,stock,image_url) SELECT 50,id,'Automatic Style Watch','Quality automatic style watch selected for everyday comfort and style.',9999,41,'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=700&q=82' FROM categories WHERE slug='watches' ON DUPLICATE KEY UPDATE category_id=VALUES(category_id),name=VALUES(name),description=VALUES(description),price=VALUES(price),stock=VALUES(stock),image_url=VALUES(image_url);

-- SECURITY NOTES:
-- 1) Create users through PHP using password_hash(); never store plain-text passwords.
-- 2) Store OTP as password_hash($otp, PASSWORD_DEFAULT); expire quickly (e.g. 5 minutes),
--    rate-limit requests, and increment attempts. Do not return OTP to production browsers.
-- 3) Place orders in a DB transaction: lock product rows, validate stock, insert orders +
--    order_items, decrement stock, then insert marketing_assignments (status='new').
-- 4) Enforce customer ownership and administrator/marketing roles on every PHP endpoint.
-- 5) Reviews should be checked against a delivered order before accepting verified-purchase reviews.
