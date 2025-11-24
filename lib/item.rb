require 'faker'
require_relative 'my_application_antonyk'

module MyApplicationAntonyk
  class Item
    include Comparable

    # Геттери та сеттери для атрибутів
    attr_accessor :name, :price, :description, :category, :image_path

    # --- Конструктор ---
    # Приймає хеш параметрів та необов'язковий блок
    def initialize(params = {})
      # Встановлення значень за замовчуванням
      @name = params.fetch(:name, "Unknown Book")
      @price = params.fetch(:price, 0.0)
      @description = params.fetch(:description, "No description available")
      @category = params.fetch(:category, "Uncategorized")
      @image_path = params.fetch(:image_path, "images/default_book.jpg")

      # Виконання блоку, якщо він переданий (для додаткового налаштування)
      yield(self) if block_given?

      # Логування ініціалізації
      if defined?(LoggerManager) && LoggerManager.respond_to?(:logger) && LoggerManager.logger
        LoggerManager.logger.info("Item initialized: #{@name} ($#{@price})")
      end
    end

    # --- Перетворення та вивід ---

    # Формує хеш динамічно на основі атрибутів об'єкта
    def to_h
      instance_variables.each_with_object({}) do |var, hash|
        # Видаляємо символ '@' з назви змінної (@name -> name)
        key = var.to_s.delete('@').to_sym
        hash[key] = instance_variable_get(var)
      end
    end

    # Формує рядок з інформацією про об'єкт
    def to_s
      data_str = to_h.map { |k, v| "#{k}: #{v}" }.join(", ")
      "📖 Book Item [#{data_str}]"
    end

    # Гарний вивід для налагодження
    def inspect
      format("#<Item:0x%016x @name=\"%s\" @price=%.2f @category=\"%s\">", object_id << 1, @name, @price, @category)
    end

    # Створення псевдоніму info для to_s
    alias_method :info, :to_s

    # --- Зміна стану ---

    # Метод для оновлення атрибутів через блок
    def update
      yield(self) if block_given?
      
      if defined?(LoggerManager) && LoggerManager.respond_to?(:logger) && LoggerManager.logger
        LoggerManager.logger.info("Item updated: #{@name}")
      end
    end

    # --- Порівняння (Comparable) ---

    # Порівнюємо книги за ціною
    def <=>(other)
      return nil unless other.is_a?(Item)
      price <=> other.price
    end

    # --- Фабричний метод (Faker) ---

    # Генерує об'єкт з фейковими даними
    def self.generate_fake
      new(
        name: Faker::Book.title,
        price: Faker::Commerce.price(range: 10.0..100.0),
        description: Faker::Lorem.paragraph(sentence_count: 3),
        category: Faker::Book.genre,
        image_path: "images/#{Faker::Alphanumeric.alpha(number: 10)}.jpg"
      )
    end
  end
end