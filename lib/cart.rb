# lib/cart.rb
require_relative 'my_application_antonyk'
require_relative 'item'
require_relative 'item_container'

require 'json'
require 'csv'
require 'yaml'
require 'fileutils'

module MyApplicationAntonyk
  class Cart
    # Підключення модулів
    include Enumerable
    include ItemContainer # Додає add_item, remove_item, delete_items та ін.

    attr_reader :items

    def initialize
      @items = []
      # Викликаємо метод класу, отриманий з ItemContainer
      self.class.increment_instances
      LoggerManager.logger&.info("Створено новий екземпляр Cart.")
    end

    # --- 1. Вимога для Enumerable ---
    # Метод each, необхідний для роботи map, select, find і т.д.
    def each(&block)
      @items.each(&block)
    end

    # --- 2. Спеціалізовані методи, що використовують Enumerable ---
    
    # Приклад використання #find
    def find_book_by_name(name)
      find { |item| item.name.include?(name) }
    end
    
    # Приклад використання #select
    def all_books_pricier_than(amount)
      select { |item| item.price > amount }
    end

    # Приклад використання #reduce
    def total_price
      reduce(0) { |sum, item| sum + item.price }
    end
    
    # Приклад використання #sort (використовує <=> з класу Item)
    def sorted_by_price(direction = :asc)
      sorted = sort # sort використовує метод <=>
      direction == :desc ? sorted.reverse : sorted
    end

    # Приклад використання #map
    def item_names
      map(&:name)
    end

    # --- 3. Генератор тестових даних ---
    def generate_test_items(count)
      LoggerManager.logger&.info("Генерація #{count} фейкових товарів...")
      count.times do
        add_item(Item.generate_fake)
      end
    end

    # --- 4. Методи збереження ---
    
    def save_to_file(path)
      File.open(path, 'w') do |f|
        @items.each { |item| f.puts(item.info) }
      end
      LoggerManager.logger&.info("Кошик збережено у текстовий файл: #{path}")
    rescue => e
      LoggerManager.log_error("Не вдалося зберегти у файл: #{path}", e)
    end

    def save_to_json(path)
      items_as_hashes = map(&:to_h)
      File.write(path, JSON.pretty_generate(items_as_hashes))
      LoggerManager.logger&.info("Кошик збережено у JSON: #{path}")
    rescue => e
      LoggerManager.log_error("Не вдалося зберегти у JSON: #{path}", e)
    end

    def save_to_csv(path)
      return if @items.empty?
      headers = @items.first.to_h.keys
      
      CSV.open(path, 'w', write_headers: true, headers: headers) do |csv|
        @items.each { |item| csv << item.to_h.values }
      end
      LoggerManager.logger&.info("Кошик збережено у CSV: #{path}")
    rescue => e
      LoggerManager.log_error("Не вдалося зберегти у CSV: #{path}", e)
    end

    # Зберігає кожен товар в окремий YAML файл у вказаній директорії
    def save_to_yml(directory)
      FileUtils.mkdir_p(directory)
      
      @items.each_with_index do |item, index|
        safe_name = item.name.downcase.gsub(/[^a-z0-9]/, '_').slice(0, 20)
        file_path = File.join(directory, "#{safe_name}_#{index + 1}.yaml")
        
        File.write(file_path, item.to_h.to_yaml)
      end
      LoggerManager.logger&.info("Кошик збережено в YAML файли у: #{directory}")
    rescue => e
      LoggerManager.log_error("Не вдалося зберегти в YAML: #{directory}", e)
    end
  end
end