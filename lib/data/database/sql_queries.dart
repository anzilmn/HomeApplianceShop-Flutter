// data/database/sql_queries.dart

class SqlQueries {
  // Database version (must be incremented to trigger migration)
  static const int version = 4; // <<< CHANGED from 3 to 4 to include tableSettings

  // Database filename
  static const String databaseName = 'home_appliances_shop.db';

  // --- 1. User Table (For Admin and Regular Users) ---
  static const String tableUsers = 'users';

  static const String createTableUsers = '''
    CREATE TABLE $tableUsers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL,
      role TEXT NOT NULL DEFAULT 'user', -- 'user' or 'admin'
      image_url TEXT
    )
  ''';

  // Initial admin user creation query
  static const String insertDefaultAdmin = '''
    INSERT INTO $tableUsers (name, email, password, role) 
    VALUES ('Admin User', 'admin@shop.com', 'admin123', 'admin')
  ''';

  // --- 2. Category Table (Fridge, AC, TV, WM) ---
  static const String tableCategories = 'categories';

  static const String createTableCategories = '''
    CREATE TABLE $tableCategories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT UNIQUE NOT NULL,
      icon_path TEXT -- Optional: for displaying category icon in UI
    )
  ''';

  // --- 3. Product Table ---
  static const String tableProducts = 'products';

  static const String createTableProducts = '''
    CREATE TABLE $tableProducts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      price REAL NOT NULL,
      stock INTEGER NOT NULL,
      category_id INTEGER,
      image_url TEXT,
      FOREIGN KEY (category_id) REFERENCES $tableCategories (id)
    )
  ''';

  // --- 4. Order Table (Header Info) ---
  static const String tableOrders = 'orders';

  static const String createTableOrders = '''
    CREATE TABLE $tableOrders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      total_amount REAL NOT NULL,
      status TEXT NOT NULL DEFAULT 'Pending', -- Pending, Shipped, Delivered, Cancelled
      payment_method TEXT,
      order_date TEXT NOT NULL,              -- Stored as ISO8601 string
      cancellation_reason TEXT,
      FOREIGN KEY (user_id) REFERENCES $tableUsers (id)
    )
  ''';

  // --- 5. Order Item Table (Details) ---
  static const String tableOrderItems = 'order_items';

  static const String createTableOrderItems = '''
    CREATE TABLE $tableOrderItems (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      order_id INTEGER NOT NULL,
      product_id INTEGER NOT NULL,
      quantity INTEGER NOT NULL,
      price_at_order REAL NOT NULL, -- Price when ordered
      FOREIGN KEY (order_id) REFERENCES $tableOrders (id),
      FOREIGN KEY (product_id) REFERENCES $tableProducts (id)
    )
  ''';

  // --- 6. Address Table ---
  static const String tableAddresses = 'addresses';

  static const String createTableAddresses = '''
    CREATE TABLE $tableAddresses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      recipient_name TEXT NOT NULL,
      street TEXT NOT NULL,
      city TEXT NOT NULL,
      state TEXT NOT NULL,
      postal_code TEXT NOT NULL,
      phone_number TEXT NOT NULL,
      is_default INTEGER NOT NULL DEFAULT 0, -- 0 for false, 1 for true
      FOREIGN KEY (user_id) REFERENCES $tableUsers (id)
    )
  ''';

  // --- 7. Settings Table (NEW: Fixes the 'tableSettings' undefined error) ---
  static const String tableSettings = 'settings';

  static const String createTableSettings = '''
    CREATE TABLE $tableSettings (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      key TEXT UNIQUE NOT NULL,  -- e.g., 'shipping_cost', 'tax_rate'
      value TEXT NOT NULL        -- Stored as string, needs to be parsed when read
    )
  ''';

  // Default settings values
  static const String insertDefaultSettings = '''
    INSERT INTO $tableSettings (key, value)
    VALUES ('shipping_cost', '5.00'), ('tax_rate', '0.10')
  ''';
}
