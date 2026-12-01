PONNOBARI DATABASE SETUP

Requirements: XAMPP with MySQL/MariaDB. The SQL is written for MySQL 8.0+; it uses standard InnoDB, foreign keys, views and CHECK constraints. If using an older MariaDB/MySQL version, CHECK constraints may not be enforced.

IMPORT:
1. Start Apache and MySQL in XAMPP.
2. Open http://localhost/phpmyadmin
3. Choose Import, select PonnoBari_Database.sql, then click Import.
4. The script creates and selects ponnobari_db, creates all tables/views and inserts 50 demo products.

TABLES:
users, otp_verifications, categories, products, customer_addresses, carts, cart_items, orders, order_items, marketing_assignments, reviews, marketing_campaigns, campaign_products, customer_interactions.

IMPORTANT:
The current frontend source package still uses browser localStorage for its demo cart, orders, reviews and dashboard data. Importing this SQL alone does not connect the website to MySQL. PHP API endpoints are still needed to read/write these tables, authenticate sessions, send mobile OTPs through an SMS provider, and enforce roles. Do not expose database credentials in JavaScript.

Create administrator/marketing/customer users from PHP using password_hash(). Do not insert plain-text passwords. For each successful order, the PHP backend should create an orders row, order_items rows, update stock in a transaction, and create a marketing_assignments row with status 'new'.
