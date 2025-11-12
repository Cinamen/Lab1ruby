# --- 1. Визначаємо шляхи ---
# Абсолютний шлях до кореня проєкту (на один рівень вище за 'lib')
PROJECT_ROOT = File.expand_path('..', __dir__)
LIBS_DIR = File.join(PROJECT_ROOT, 'lib')
CONFIG_DIR = File.join(PROJECT_ROOT, 'config')
DEFAULT_CONFIG_PATH = File.join(CONFIG_DIR, 'default_config.yaml')

# --- 2. Підключаємо сам завантажувач ---
# (Решта бібліотек підключиться автоматично)
require_relative 'app_config_loader'

# --- 3. КРОК 1: Автоматичне підключення бібліотек ---
AppConfigLoader.load_libs(LIBS_DIR)

# --- 4. КРОК 2: Завантаження конфігурацій ---
puts "\n--- ⚙️  Завантаження конфігурації ---"
my_app_config = AppConfigLoader.config(DEFAULT_CONFIG_PATH, CONFIG_DIR)

# --- 5. КРОК 3: Перевірка завантаження конфігурацій ---
puts "\n--- 🧐 JSON-вміст завантаженої конфігурації ---"
AppConfigLoader.pretty_print_config_data(my_app_config)

# --- 6. КРОК 4: Логування (Ініціалізація) ---
puts "\n--- ✍️  Ініціалізація логера ---"
MyApplicationAntonyk::LoggerManager.initialize_logger(my_app_config, PROJECT_ROOT)

# --- 7. КРОК 4: Логування (Перевірка роботи) ---
puts "\n--- 🏃‍♂️ Додаток виконує тестові завдання ---"
# Отримуємо екземпляр логера для зручності
logger = MyApplicationAntonyk::LoggerManager.logger

logger.info("Додаток розпочав роботу.")

begin
  # Симулюємо помилку, щоб перевірити логування помилок
  x = 10 / 0
rescue => e
  MyApplicationAntonyk::LoggerManager.log_error("Сталася симуляція помилки (ділення на нуль)", e)
end

logger.warn("Додаток завершує роботу.")
puts "--- ✅ Роботу завершено, перевірте файл логів ---"