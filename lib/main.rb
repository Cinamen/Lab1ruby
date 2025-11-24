# lib/main.rb

# --- 1. Визначаємо кореневі шляхи ---
PROJECT_ROOT = File.expand_path('..', __dir__)
LIBS_DIR = File.join(PROJECT_ROOT, 'lib')
CONFIG_DIR = File.join(PROJECT_ROOT, 'config')
DEFAULT_CONFIG_PATH = File.join(CONFIG_DIR, 'default_config.yaml')

# Підключаємо лише клас-завантажувач, решту він зробить сам
require_relative 'app_config_loader'

begin
  puts "\n=========================================="
  puts " 🚀 MY APPLICATION ANTONYK: INITIALIZING "
  puts "==========================================\n"

  # --- 2. Завантаження бібліотек ---
  # Використовуємо AppConfigLoader для підключення всіх .rb файлів з папки lib
  AppConfigLoader.load_libs(LIBS_DIR)

  # --- 3. Налаштування конфігурації ---
  puts "--- ⚙️  Завантаження глобальних налаштувань ---"
  
  # Завантажуємо YAML файли (default + інші з папки config)
  global_config = AppConfigLoader.config(DEFAULT_CONFIG_PATH, CONFIG_DIR)
  
  # Створюємо екземпляр Configurator
  configurator = MyApplicationAntonyk::Configurator.new

  # Налаштовуємо параметри запуску (що саме ми хочемо зробити зараз)
  # Можна брати з global_config, або задавати явно тут
  configurator.configure(
    run_website_parser: 1,    # 1 = Парсити сайт
    run_save_to_csv: 1,       # 1 = Зберігати в CSV
    run_save_to_json: 1,      # 1 = Зберігати в JSON
    run_save_to_yaml: 0,      # 0 = Не зберігати в YAML
    run_save_to_sqlite: 1,    # 1 = Зберігати в БД
    run_save_to_mongodb: 0,   # 0 = MongoDB вимкнено
    
    # Передаємо email з глобального конфігу або задаємо вручну
    email_to_send: global_config.fetch('email', nil) 
  )

  puts "✅ Конфігурація успішно налаштована."

  # --- 4. Запуск додатку через Engine ---
  puts "\n--- 🏎️  Запуск Engine ---"
  
  engine = MyApplicationAntonyk::Engine.new
  
  # Передаємо параметри з конфігуратора в Engine
  # Engine сам завантажить свої внутрішні конфіги, ініціалізує логер та виконає роботу
  engine.run(configurator.config)

rescue StandardError => e
  # --- 5. Обробка помилок ---
  puts "\n!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
  puts "⛔ КРИТИЧНА ПОМИЛКА ПРИ ЗАПУСКУ:"
  puts "   #{e.message}"
  puts "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
  puts "Backtrace:\n#{e.backtrace.first(5).join("\n")}"
  
  # Якщо логер вже був ініціалізований, спробуємо записати туди
  if defined?(MyApplicationAntonyk::LoggerManager) && MyApplicationAntonyk::LoggerManager.logger
    MyApplicationAntonyk::LoggerManager.log_error("Критична помилка в main.rb", e)
  end
  
  exit(1) # Завершуємо програму з кодом помилки
end