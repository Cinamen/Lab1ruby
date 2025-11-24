# lib/database_connector.rb
require 'sqlite3'
require 'mongo'
require 'fileutils'
require_relative 'my_application_antonyk'

module MyApplicationAntonyk
  class DatabaseConnector
    attr_reader :db

    def initialize(config)
      # Очікуємо, що config містить секцію 'database_config'
      @config = config['database_config'] || config
      @db = nil
      
      # Приглушуємо логер MongoDB, щоб він не засмічував консоль
      Mongo::Logger.logger.level = ::Logger::FATAL
    end

    def connect_to_database
      db_type = @config['database_type']
      LoggerManager.logger&.info("🔌 Спроба підключення до бази даних типу: #{db_type}")

      case db_type.to_s.downcase
      when 'sqlite'
        connect_to_sqlite
      when 'mongodb'
        connect_to_mongodb
      else
        error_msg = "Невідомий тип бази даних: #{db_type}"
        LoggerManager.log_error(error_msg)
        raise error_msg
      end
    end

    def close_connection
      if @db
        begin
          if @db.is_a?(SQLite3::Database)
            @db.close unless @db.closed?
            LoggerManager.logger&.info("🔌 З'єднання з SQLite закрито.")
          elsif @db.is_a?(Mongo::Client)
            @db.close
            LoggerManager.logger&.info("🔌 З'єднання з MongoDB закрито.")
          end
        rescue => e
          LoggerManager.log_error("Помилка при закритті з'єднання", e)
        ensure
          @db = nil
        end
      else
        LoggerManager.logger&.debug("З'єднання вже закрите або не було відкрите.")
      end
    end

    private

    def connect_to_sqlite
      settings = @config['sqlite_database']
      db_path = settings['db_file']
      
      # Переконуємося, що папка для БД існує
      FileUtils.mkdir_p(File.dirname(db_path))

      begin
        @db = SQLite3::Database.new(db_path)
        @db.results_as_hash = true # Щоб отримувати результати як хеш, а не масив
        LoggerManager.logger&.info("✅ Успішно підключено до SQLite: #{db_path}")
      rescue SQLite3::Exception => e
        LoggerManager.log_error("Не вдалося підключитися до SQLite", e)
        @db = nil
      end
    end

    def connect_to_mongodb
      settings = @config['mongodb_database']
      uri = settings['uri']
      db_name = settings['db_name']

      begin
        # Створюємо клієнт
        client = Mongo::Client.new(uri, database: db_name, server_selection_timeout: 5)
        
        # Перевіряємо з'єднання (пінг)
        client.database.command(ping: 1)
        
        @db = client
        LoggerManager.logger&.info("✅ Успішно підключено до MongoDB: #{db_name} за адресою #{uri}")
      rescue Mongo::Error::NoServerAvailable => e
        LoggerManager.log_error("Сервер MongoDB недоступний (Timeout). Перевірте, чи запущено mongod.", e)
        @db = nil
      rescue => e
        LoggerManager.log_error("Не вдалося підключитися до MongoDB", e)
        @db = nil
      end
    end
  end
end