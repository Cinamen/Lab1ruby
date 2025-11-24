require 'yaml'
require 'zip'
require 'fileutils'
require_relative 'my_application_antonyk' # Тут знаходиться LoggerManager
require_relative 'app_config_loader'

require_relative 'simple_website_parser'
require_relative 'cart'
require_relative 'database_connector'
require_relative 'archive_sender'

module MyApplicationAntonyk
  class Engine
    attr_reader :config, :cart, :db_connector

    def initialize
      @config = {}
      @cart = Cart.new
      @db_connector = nil
    end

    # Основний метод запуску
    def run(config_overrides = {})
      puts "🏎️  Запуск Engine..."
      
      # 1. Завантаження конфігурації
      load_config
      
      # Застосовуємо параметри запуску (overrides) до конфігурації
      @config.merge!(config_overrides) if config_overrides.is_a?(Hash)

      # 2. Ініціалізація логування
      initialize_logging

      # 3. Підключення до БД
      @db_connector = DatabaseConnector.new(@config)
      @db_connector.connect_to_database

      # 4. Виконання методів на основі конфігурації
      run_methods(@config)

      # 5. Архівація (додаткова функціональність)
      archive_path = archive_outputs
      
      # 6. Відправка пошти (якщо є архів і вказано email)
      if archive_path && @config[:email_to_send]
        send_archive_background(archive_path, @config[:email_to_send])
      end

    rescue => e
      LoggerManager.log_error("Критична помилка в Engine", e)
    ensure
      # 7. Відключення від БД
      @db_connector&.close_connection
      puts "🏁 Engine завершив роботу."
    end

    private

    def load_config
      root = File.expand_path('..', __dir__)
      config_dir = File.join(root, 'config')
      default_config_path = File.join(config_dir, 'default_config.yaml')
      
      # Завантажуємо через наш Loader
      base_config = AppConfigLoader.config(default_config_path, config_dir)
      
      # Довантажуємо специфічні конфіги
      parser_config = YAML.load_file(File.join(config_dir, 'web_parser.yaml')) rescue {}
      db_config = YAML.load_file(File.join(config_dir, 'database_config.yaml')) rescue {}
      
      @config = base_config.merge(parser_config).merge(db_config)
      
      puts "✅ Конфігурація успішно завантажена."
    end

    def initialize_logging
      root = File.expand_path('..', __dir__)
      LoggerManager.initialize_logger(@config, root)
    end

    # Динамічний запуск методів
    def run_methods(params)
      LoggerManager.logger&.info("🔍 Аналіз завдань для виконання...")
      
      params.each do |key, value|
        # Шукаємо ключі, що починаються на 'run_' і мають значення 1 (true)
        if key.to_s.start_with?('run_') && value.to_i == 1
          method_name = key.to_s
          
          if respond_to?(method_name, true)
            LoggerManager.logger&.info("▶️  Виконується: #{method_name}")
            send(method_name) # Виклик методу за назвою
          else
            LoggerManager.logger&.warn("⚠️  Метод #{method_name} не знайдено в Engine.")
          end
        end
      end
    end

    # --- Методи виконання (Action Methods) ---

    def run_website_parser
      LoggerManager.logger&.info("🕷️  Запуск парсера...")
      parser = SimpleWebsiteParser.new(@config, @cart)
      parser.start_parse
      LoggerManager.logger&.info("📊 Зібрано товарів: #{@cart.count}")
    end

    def run_save_to_csv
      path = File.join(output_dir, 'data.csv')
      @cart.save_to_csv(path)
    end

    def run_save_to_json
      path = File.join(output_dir, 'data.json')
      @cart.save_to_json(path)
    end

    def run_save_to_yaml
      dir = File.join(output_dir, 'yaml_data')
      @cart.save_to_yml(dir)
    end

    def run_save_to_sqlite
      unless @db_connector&.db.is_a?(SQLite3::Database)
        LoggerManager.logger&.warn("Пропуск збереження в SQLite: БД не підключена або не SQLite.")
        return
      end
      
      LoggerManager.logger&.info("🗄️  Збереження даних в SQLite...")
      db = @db_connector.db
      
      # Створення таблиці
      db.execute <<-SQL
        CREATE TABLE IF NOT EXISTS products (
          id INTEGER PRIMARY KEY,
          name TEXT,
          price REAL,
          category TEXT
        );
      SQL

      # Вставка даних
      @cart.each do |item|
        db.execute("INSERT INTO products (name, price, category) VALUES (?, ?, ?)", 
                   [item.name, item.price, item.category])
      end
      LoggerManager.logger&.info("✅ Дані успішно записані в SQLite.")
    end

    def run_save_to_mongodb
      unless @db_connector&.db.is_a?(Mongo::Client)
        LoggerManager.logger&.warn("Пропуск збереження в MongoDB: БД не підключена або не Mongo.")
        return
      end

      LoggerManager.logger&.info("🍃 Збереження даних в MongoDB...")
      collection = @db_connector.db[:products]
      
      # Перетворення в масив хешів і масова вставка
      docs = @cart.map(&:to_h)
      if docs.any?
        result = collection.insert_many(docs)
        LoggerManager.logger&.info("✅ Вставлено документів в MongoDB: #{result.inserted_count}")
      end
    end

    # --- Допоміжні методи ---

    def output_dir
      path = File.join(File.expand_path('..', __dir__), 'output')
      FileUtils.mkdir_p(path)
      path
    end

    def archive_outputs
      zip_file_path = File.join(output_dir, 'results_archive.zip')
      File.delete(zip_file_path) if File.exist?(zip_file_path)

      input_filenames = Dir.glob(File.join(output_dir, '*')).reject { |f| f == zip_file_path }

      return nil if input_filenames.empty?

      LoggerManager.logger&.info("📦 Архівація файлів...")
      
      Zip::File.open(zip_file_path, Zip::File::CREATE) do |zipfile|
        input_filenames.each do |filename|
          zipfile.add(File.basename(filename), filename)
        end
      end
      
      LoggerManager.logger&.info("✅ Архів створено: #{zip_file_path}")
      zip_file_path
    end

    def send_archive_background(archive_path, email)
      LoggerManager.logger&.info("📨 Додавання задачі відправки пошти в чергу Sidekiq...")
      
      # Перевірка наявності Redis (Sidekiq не працює без нього)
      begin
        ArchiveSender.perform_async(email, archive_path)
        LoggerManager.logger&.info("✅ Задача додана в чергу.")
      rescue => e
        LoggerManager.logger&.error("Не вдалося додати задачу в Sidekiq (Redis запущено?): #{e.message}")
        puts "⚠️ Sidekiq помилка: переконайтеся, що Redis працює, або використовуйте ArchiveSender.new.perform(...) для синхронного тесту."
      end
    end
  end
end