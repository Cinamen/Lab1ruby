# lib/configurator.rb
require_relative 'my_application_antonyk'

module MyApplicationAntonyk
  class Configurator
    # Визначаємо ключі та значення за замовчуванням у константі,
    # щоб мати до них доступ і в initialize, і в методі класу available_methods.
    DEFAULT_PARAMS = {
      run_website_parser: 0,   # Запуск розбору сайту
      run_save_to_csv: 0,      # Збереження даних в CSV
      run_save_to_json: 0,     # Збереження даних в JSON
      run_save_to_yaml: 0,     # Збереження даних в YAML
      run_save_to_sqlite: 0,   # Збереження даних в SQLite
      run_save_to_mongodb: 0   # Збереження даних в MongoDB
    }.freeze

    attr_reader :config

    # Ініціалізація об'єкта з параметрами за замовчуванням
    def initialize
      # Використовуємо .dup, щоб створити нову копію хешу, а не посилання на константу
      @config = DEFAULT_PARAMS.dup
      
      LoggerManager.logger&.info("Configurator ініціалізовано з налаштуваннями за замовчуванням.")
    end

    # Метод для оновлення налаштувань
    def configure(overrides = {})
      overrides.each do |key, value|
        if @config.key?(key)
          @config[key] = value
          LoggerManager.logger&.info("Налаштування оновлено: #{key} = #{value}")
        else
          # Логуємо попередження і виводимо в консоль
          msg = "Спроба встановити невідомий параметр конфігурації: #{key}"
          LoggerManager.logger&.warn(msg)
          puts "⚠️  Увага: #{msg}"
        end
      end
    end

    # Повертає список доступних ключів конфігурації (метод класу)
    def self.available_methods
      DEFAULT_PARAMS.keys
    end

    # Додатковий метод: Запуск дій на основі конфігурації
    # Приймає об'єкт cart (кошик) для виконання збереження
    def run_actions(cart, output_dir)
      LoggerManager.logger&.info("--- Запуск дій згідно конфігурації ---")

      if @config[:run_website_parser] == 1
        puts "🔎 Запуск парсера... (Логіка парсингу буде тут)"
        # Тут буде виклик вашого майбутнього парсера
      end

      if @config[:run_save_to_csv] == 1
        path = File.join(output_dir, 'cart.csv')
        cart.save_to_csv(path)
        puts "💾 Збережено в CSV"
      end

      if @config[:run_save_to_json] == 1
        path = File.join(output_dir, 'cart.json')
        cart.save_to_json(path)
        puts "💾 Збережено в JSON"
      end

      if @config[:run_save_to_yaml] == 1
        dir = File.join(output_dir, 'yaml_collection')
        cart.save_to_yml(dir)
        puts "💾 Збережено в YAML (окремі файли)"
      end

      if @config[:run_save_to_sqlite] == 1
        puts "🗄️  Спроба збереження в SQLite (функціонал в розробці)"
        # cart.save_to_sqlite(...)
      end

      LoggerManager.logger&.info("--- Дії завершено ---")
    end
  end
end