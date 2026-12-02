/// Skema database SQLite FINORA (versi 1).
///
/// Penjelasan lengkap ada di `FINORA_DATABASE_DOCUMENTATION.md`.
abstract final class DatabaseSchema {
  static const String databaseName = 'finora.db';
  static const int version = 1;

  static const String users = 'users';
  static const String categories = 'categories';
  static const String transactions = 'transactions';
  static const String budgets = 'budgets';
  static const String settings = 'settings';

  static const List<String> createStatements = [
    '''
    CREATE TABLE $users (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      salt TEXT NOT NULL,
      occupation TEXT NOT NULL DEFAULT 'other',
      avatar_color INTEGER NOT NULL,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE $categories (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
      icon_key TEXT NOT NULL,
      color INTEGER NOT NULL,
      is_default INTEGER NOT NULL DEFAULT 0,
      sort_order INTEGER NOT NULL DEFAULT 50
    )
    ''',
    '''
    CREATE TABLE $transactions (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
      amount INTEGER NOT NULL CHECK (amount > 0),
      category_id TEXT NOT NULL,
      payment_method TEXT NOT NULL DEFAULT 'cash',
      date TEXT NOT NULL,
      note TEXT NOT NULL DEFAULT '',
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES $users (id) ON DELETE CASCADE,
      FOREIGN KEY (category_id) REFERENCES $categories (id)
    )
    ''',
    'CREATE INDEX idx_transactions_user_date ON $transactions (user_id, date)',
    '''
    CREATE TABLE $budgets (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      year INTEGER NOT NULL,
      month INTEGER NOT NULL CHECK (month BETWEEN 1 AND 12),
      category_id TEXT NOT NULL,
      amount INTEGER NOT NULL CHECK (amount > 0),
      UNIQUE (user_id, year, month, category_id),
      FOREIGN KEY (user_id) REFERENCES $users (id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE $settings (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
    ''',
  ];
}
