# PonnoBari Admin Module

Contains the admin dashboard UI, dashboard JavaScript/CSS, PHP admin endpoints, session helper endpoints, database connection file and the project SQL schema.

## Setup
1. This is a module for the full PonnoBari project. For correct relative paths, place these folders/files into the same `PonnoBari_Full_Project` directory as the store frontend.
2. Extract the full original project (or the Backend package) first, then merge this package when prompted to overwrite the admin files.
3. Import `database/ponnobari.sql` in phpMyAdmin and configure `config/database.php`.
4. Create an admin user using a PHP `password_hash()` value:
   `php -r "echo password_hash('Choose-A-Strong-Password', PASSWORD_DEFAULT), PHP_EOL;"`
   ```sql
   INSERT INTO users (full_name,email,password_hash,role)
   VALUES ('Site Admin','admin@example.com','PASTE_HASH_HERE','admin');
   ```
5. Start Apache and MySQL, then open:
   `http://localhost/PonnoBari_Full_Project/admin/`

## Features in this module
- Admin-only sign-in
- Dashboard counts and revenue summary
- Add/edit/deactivate products
- Inventory stock updates
- View orders and update order status
- Export orders to CSV

## Notes
- PHP endpoints enforce the `admin` session role.
- Run via Apache/PHP; Live Server cannot execute PHP.
- No real Google/Facebook API keys or SMS/email gateway credentials are included.
- Test all actions against your local database before deployment.
