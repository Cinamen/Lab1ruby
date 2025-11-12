require 'yaml'
require 'erb'
require 'json'

# Клас AppConfigLoader відповідає за завантаження конфігурацій
# та автоматичне підключення бібліотек.
class AppConfigLoader
  # Метод для автоматичного підключення системних та локальних бібліотек.
  #
  # @param libs_dir [String] шлях до директорії з локальними .rb файлами.
  def self.load_libs(libs_dir)
    puts "--- 📚 Починаємо завантаження бібліотек ---"
    
    # 1. Підключення системних бібліотек
    system_libs = ['date', 'logger']
    puts "Підключення системних бібліотек..."
    system_libs.each do |lib|
      begin
        require lib
        puts "  ✅ #{lib}"
      rescue LoadError
        puts "  ❌ #{lib} (гем не знайдено, пропущено)"
      end
    end

    # 2. Підключення локальних бібліотек з директорії libs_dir
    puts "Підключення локальних бібліотек з '#{libs_dir}'..."
    # Знаходимо всі .rb файли рекурсивно
    ruby_files = Dir.glob(File.join(libs_dir, '**', '*.rb'))

    ruby_files.each do |file_path|
      absolute_path = File.expand_path(file_path)

      # Пропускаємо сам файл завантажувача, щоб уникнути зациклення
      next if absolute_path == File.expand_path(__FILE__)

      # Перевіряємо, чи файл вже був підключений раніше
      if $LOADED_FEATURES.include?(absolute_path)
        puts "  👉 #{File.basename(file_path)} (вже завантажено)"
      else
        begin
          require absolute_path
          puts "  ✅ #{File.basename(file_path)}"
        rescue => e
          puts "  ❌ Помилка при завантаженні #{File.basename(file_path)}: #{e.message}"
        end
      end
    end
    puts "--- Завантаження бібліотек завершено ---"
  end

  # ... (решта методів класу: config, pretty_print_config_data, і т.д.)
  
  # Головний метод для завантаження конфігурації.
  def self.config(default_config_path, config_dir)
    config_data = load_default_config(default_config_path)
    additional_configs = load_config(config_dir)
    config_data.merge!(additional_configs)
    if block_given?
      config_data = yield(config_data)
    end
    config_data
  end

  # Виводить конфігураційні дані у відформатованому вигляді JSON.
  def self.pretty_print_config_data(config_data)
    puts JSON.pretty_generate(config_data)
  end

  private_class_method

  def self.load_default_config(file_path)
    return {} unless File.exist?(file_path)
    template = ERB.new(File.read(file_path)).result
    YAML.safe_load(template) || {}
  end

  def self.load_config(config_dir)
    all_config = {}
    Dir.glob(File.join(config_dir, '**', '*.{yml,yaml}')).each do |file_path|
      config_from_file = YAML.safe_load(File.read(file_path))
      all_config.merge!(config_from_file) if config_from_file.is_a?(Hash)
    end
    all_config
  end
end