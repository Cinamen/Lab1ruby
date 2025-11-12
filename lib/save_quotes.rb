require 'yaml'
require 'fileutils'
require 'i18n'

# Налаштування для транслітерації (потрібен gem 'i18n')
I18n.available_locales = [:en, :ua]
I18n.locale = :en # Використовуємо :en для латиниці

# --- Зразок даних (які в майбутньому повертатиме ваш парсер) ---
scraped_quotes = [
  {
    text: "The world as we have created it is a process of our thinking. It cannot be changed without changing our thinking.",
    author: "Albert Einstein",
    tags: ["change", "deep-thoughts", "thinking", "world"]
  },
  {
    text: "It is our choices, Harry, that show what we truly are, far more than our abilities.",
    author: "J.K. Rowling",
    tags: ["abilities", "choices"]
  },
  {
    text: "There are only two ways to live your life. One is as though nothing is a miracle. The other is as though everything is a miracle.",
    author: "Albert Einstein",
    tags: ["inspirational", "life", "live", "miracle", "miracles"]
  }
]
# ------------------------------------------------------------------

# Функція для створення безпечної назви для файлів і каталогів
def sanitize_filename(name)
  sanitized = I18n.transliterate(name.downcase)
  sanitized.gsub!(/[^a-z0-9\s-]/, '') # Видаляємо спецсимволи
  sanitized.gsub!(/[\s-]+/, '_')      # Замінюємо пробіли
  sanitized.gsub!(/_+/, '_')
  sanitized
end

# Основна логіка
puts "🚀 Починаємо збереження цитат..."

quotes_root_dir = 'quotes'
FileUtils.mkdir_p(quotes_root_dir)
puts "Створено головний каталог: '#{quotes_root_dir}'"

scraped_quotes.each_with_index do |quote, index|
  author_name = quote[:author]
  
  # Створюємо безпечну назву для папки автора
  safe_author_name = sanitize_filename(author_name)
  author_dir = File.join(quotes_root_dir, safe_author_name)
  FileUtils.mkdir_p(author_dir)

  # Створюємо назву файлу з перших кількох слів цитати
  quote_preview = quote[:text].split[0..4].join('_')
  safe_quote_filename = sanitize_filename(quote_preview)
  
  # Структура даних для YAML-файлу
  quote_data = {
    'text' => quote[:text],
    'author' => author_name,
    'tags' => quote[:tags]
  }

  # Формуємо шлях до файлу і записуємо дані
  quote_file_path = File.join(author_dir, "#{safe_quote_filename}_#{index + 1}.yaml")
  File.write(quote_file_path, quote_data.to_yaml)
  
  puts "   ✅ Збережено цитату: #{quote_file_path}"
end

puts "🎉 Усі цитати успішно збережено!"