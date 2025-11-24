# lib/item_container.rb
require_relative 'my_application_antonyk'

module MyApplicationAntonyk
  module ItemContainer
    
    # --- Методи класу ---
    # Будуть додані до класу, який включає цей модуль
    module ClassMethods
      # Відстежує, скільки екземплярів класу (напр., Cart) було створено
      def total_instances
        @total_instances ||= 0
      end
      
      def increment_instances
        @total_instances = total_instances + 1
      end

      def class_info
        "#{name} v1.0 (керує колекцією товарів)"
      end
    end

    # --- Методи екземпляра ---
    # Будуть додані до екземплярів класу
    module InstanceMethods
      
      # Додає Item, якщо він валідний
      def add_item(item)
        unless item.is_a?(MyApplicationAntonyk::Item)
          LoggerManager.logger&.warn("Спроба додати невалідний об'єкт: #{item.class}")
          return
        end
        
        @items << item
        LoggerManager.logger&.info("Додано товар: #{item.name}")
      end

      # Видаляє конкретний Item з масиву
      def remove_item(item)
        @items.delete(item)
        LoggerManager.logger&.info("Видалено товар: #{item.name}")
      end

      # Повністю очищує колекцію
      def delete_items
        @items.clear
        LoggerManager.logger&.warn("Усі товари видалено з колекції.")
      end

      # Обробка невизначених методів
      def method_missing(method_name, *args, &block)
        if method_name == :show_all_items
          puts "\n--- 📖 Усі товари в колекції (#{@items.count}) ---"
          @items.each { |item| puts item.info }
          puts "----------------------------------------"
        else
          super
        end
      end

      # Допоміжний метод для method_missing
      def respond_to_missing?(method_name, include_private = false)
        method_name == :show_all_items || super
      end
    end

    # --- Callback-метод ---
    # Викликається, коли модуль включається (include) в інший клас
    def self.included(class_instance)
      # Розширює клас методами з ClassMethods
      class_instance.extend(ClassMethods)
      # Включає методи екземпляра з InstanceMethods
      class_instance.include(InstanceMethods)
      
      # Ініціалізуємо лічильник екземплярів
      class_instance.instance_variable_set(:@total_instances, 0)
    end
  end
end