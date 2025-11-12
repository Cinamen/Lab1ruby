# frozen_string_literal: true
require 'logger'
require 'fileutils'

# Модуль MyApplicationAntonyk
# Містить базові функції та керування логером
module MyApplicationAntonyk
  APP_NAME = "My Ruby Web Parser"
  VERSION = "1.0.0"

  def self.info
    puts "=== #{APP_NAME} ==="
    puts "Автор: Антонюк"
    puts "Версія: #{VERSION}"
  end

  # --- НОВИЙ КЛАС ДЛЯ КЕРУВАННЯ ЛОГЕРОМ ---

  # Клас LoggerManager відповідає за ініціалізацію
  # та надання доступу до єдиного логера програми.
  class LoggerManager
    class << self
      # Надає доступ до екземпляру логера (наприклад, MyLogger.logger)
      attr_reader :logger

      # Ініціалізує логер на основі конфігураційних даних.
      #
      # @param config [Hash] Повний хеш конфігурації (з ключем 'logging').
      # @param project_root [String] Абсолютний шлях до кореня проєкту.
      def initialize_logger(config, project_root)
        # Використовуємо .fetch для безпечного доступу до конфігу
        log_config = config.fetch('logging', {})
        
        directory = log_config.fetch('directory', 'logs')
        level = log_config.fetch('level', 'INFO')
        app_log_file = log_config.fetch('files', {}).fetch('application_log', 'app.log')

        # Створюємо абсолютний шлях до файлу логів
        log_file_path = File.join(project_root, directory, app_log_file)

        # Переконуємося, що директорія для логів існує
        FileUtils.mkdir_p(File.dirname(log_file_path))

        # Створюємо та зберігаємо екземпляр логера у класовій змінній @logger
        @logger = Logger.new(log_file_path)
        @logger.level = Logger.const_get(level.upcase)
        
        @logger.info("--- 🚀 Логер успішно ініціалізовано ---")
      rescue => e
        puts "!! ❌ КРИТИЧНА ПОМИЛКА: Не вдалося ініціалізувати логер: #{e.message}"
        @logger = Logger.new(STDOUT) # Резервний логер у консоль
        @logger.warn("Використовується резервний логер (STDOUT).")
      end

      # Записує повідомлення про оброблений файл (рівень INFO).
      #
      # @param file_name [String] Назва файлу, що був оброблений.
      def log_processed_file(file_name)
        return warn_if_not_initialized unless @logger
        @logger.info("Файл успішно оброблено: #{file_name}")
      end

      # Записує повідомлення про помилку (рівень ERROR).
      #
      # @param message [String] Повідомлення про помилку.
      # @param error [Exception, nil] Об'єкт помилки (для бектрейсу).
      def log_error(message, error = nil)
        return warn_if_not_initialized unless @logger
        
        @logger.error("ПОМИЛКА: #{message}")
        
        if error
          @logger.error("Деталі помилки: #{error.message}")
          @logger.error("Backtrace:\n#{error.backtrace.join("\n")}")
        end
      end
      
      private
      
      def warn_if_not_initialized
        puts "!! ⚠️ ПОПЕРЕДЖЕННЯ: Логер не ініціалізовано! Викличте LoggerManager.initialize_logger(config) спочатку."
      end
    end
  end
end