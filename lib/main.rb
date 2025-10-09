require 'yaml'
require 'sqlite3'

# 1. Завантажуємо конфігурацію БД
db_config_path = File.join(__dir__, '..', 'config', 'database_config.yaml')
db_config = YAML.load_file(db_config_path)['database_config']

# 2. Перевіряємо, який тип БД обрано
if db_config['database_type'] == 'sqlite'
  # 3. Отримуємо налаштування для SQLite
  sqlite_settings = db_config['sqlite_database']
  db_file = File.join(__dir__, '..', sqlite_settings['db_file'])

  # Переконуємося, що папка 'db' існує
  Dir.mkdir(File.dirname(db_file)) unless Dir.exist?(File.dirname(db_file))

  # 4. Створюємо або підключаємося до бази даних
  begin
    db = SQLite3::Database.new(db_file)
    puts "✅ Успішно підключено до SQLite: #{db_file}"
    # Тут можна виконувати запити до БД
    # db.execute("SELECT * FROM ...")
  rescue SQLite3::Exception => e
    puts "❌ Помилка підключення до SQLite: #{e}"
  ensure
    db.close if db
  end
else
  puts "Обрано інший тип бази даних: #{db_config['database_type']}"
end