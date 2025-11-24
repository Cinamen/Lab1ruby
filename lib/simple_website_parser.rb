# lib/simple_website_parser.rb
require 'mechanize'
require 'open-uri'
require 'fileutils'
require 'thread'
require_relative 'my_application_antonyk'
require_relative 'item'

module MyApplicationAntonyk
  class SimpleWebsiteParser
    attr_reader :config, :agent, :item_collection

    def initialize(config, item_collection)
      @config = config
      @item_collection = item_collection
      @agent = Mechanize.new
      
      # Налаштування агента (імітуємо браузер)
      @agent.user_agent_alias = 'Mac Safari'
      @agent.open_timeout = 10
      @agent.read_timeout = 10

      # Мютекс для безпечного запису в item_collection з різних потоків
      @mutex = Mutex.new
    end

    def start_parse
      start_url = @config['web_scraping']['start_page']
      LoggerManager.logger&.info("🚀 Початок парсингу з: #{start_url}")

      unless check_url_response(start_url)
        LoggerManager.log_error("Стартова сторінка недоступна: #{start_url}")
        return
      end

      # 1. Отримуємо головну сторінку
      page = @agent.get(start_url)
      
      # 2. Збираємо посилання на продукти
      product_links = extract_products_links(page)
      LoggerManager.logger&.info("Знайдено #{product_links.size} продуктів. Починаємо обробку...")

      # 3. Багатопотокова обробка
      process_links_in_threads(product_links)
      
      LoggerManager.logger&.info("🏁 Парсинг завершено.")
    end

    private

    # Метод для організації потоків
    def process_links_in_threads(links)
      threads = []
      # Кількість потоків (можна винести в конфіг, поки що хардкод 4)
      max_threads = 4 
      
      links.each_slice(max_threads) do |batch|
        batch.each do |link|
          threads << Thread.new do
            begin
              parse_product_page(link)
            rescue => e
              LoggerManager.log_error("Помилка в потоці для #{link}", e)
            end
          end
        end
        # Чекаємо завершення поточної пачки потоків перед запуском наступної
        threads.each(&:join)
        threads.clear
      end
    end

    def extract_products_links(page)
      # На головній сторінці books.toscrape.com посилання в h3 > a
      # Але посилання відносні ("catalogue/title..."), треба робити абсолютними
      links = page.search("h3 > a").map do |link|
        @agent.resolve(link['href']).to_s
      end
      links.uniq
    end

    def parse_product_page(product_link)
      LoggerManager.logger&.debug("Обробка сторінки: #{product_link}")
      
      begin
        product_page = @agent.get(product_link)
      rescue => e
        LoggerManager.log_error("Не вдалося завантажити сторінку товару: #{product_link}", e)
        return
      end

      # Витягуємо дані
      name = extract_product_name(product_page)
      price = extract_product_price(product_page)
      description = extract_product_description(product_page)
      image_url = extract_product_image(product_page)
      category = extract_product_category(product_page)

      # Завантажуємо зображення
      local_image_path = save_image(image_url, category, name)

      # Створюємо об'єкт Item
      item = Item.new(
        name: name,
        price: price,
        description: description,
        category: category,
        image_path: local_image_path
      )

      # Безпечно додаємо в колекцію (synchronize)
      @mutex.synchronize do
        @item_collection.add_item(item)
      end
    end

    # --- Методи витягування даних (Selectors) ---

    def extract_product_name(page)
      # На сторінці товару назва зазвичай в <h1>
      page.search("h1").text.strip
    rescue
      "Unknown Name"
    end

    def extract_product_price(page)
      # Витягуємо текст ціни (£51.77) і чистимо від символу валюти
      price_text = page.search(".price_color").text
      price_text.gsub(/[^\d\.]/, '').to_f
    rescue
      0.0
    end

    def extract_product_description(page)
      # Селектор: #product_description + p
      desc = page.search("#product_description + p").text.strip
      desc.empty? ? "No description" : desc
    rescue
      "No description"
    end

    def extract_product_image(page)
      # Зображення в .item.active > img або просто img в контейнері
      rel_url = page.search(".item.active img").first['src']
      @agent.resolve(rel_url).to_s
    rescue
      nil
    end

    def extract_product_category(page)
      # Хлібні крихти: Home > Books > Category > Name
      # Беремо передостанній елемент (індекс -2, бо останній це назва книги active)
      page.search("ul.breadcrumb li a").last.text.strip
    rescue
      "Uncategorized"
    end

    # --- Допоміжні методи ---

    def check_url_response(url)
      uri = URI(url)
      request = Net::HTTP.new(uri.host, uri.port)
      request.use_ssl = (uri.scheme == 'https')
      response = request.request_head(uri.path)
      response.code.to_i == 200
    rescue
      false
    end

    def save_image(url, category, name)
      return nil unless url

      # Визначаємо шляхи
      media_dir = @config['default']['media_dir'] || 'media'
      safe_category = sanitize_filename(category)
      safe_name = sanitize_filename(name)[0..30] # Обрізаємо, щоб не було надто довгим
      extension = File.extname(url)
      extension = '.jpg' if extension.empty?

      # Створюємо папку для категорії
      category_path = File.join(media_dir, safe_category)
      FileUtils.mkdir_p(category_path)

      file_path = File.join(category_path, "#{safe_name}#{extension}")

      # Завантаження
      begin
        URI.open(url) do |image|
          File.open(file_path, "wb") do |file|
            file.write(image.read)
          end
        end
        LoggerManager.logger&.info("🖼️  Зображення збережено: #{file_path}")
        file_path # Повертаємо шлях для збереження в Item
      rescue => e
        LoggerManager.log_error("Помилка завантаження зображення: #{url}", e)
        nil
      end
    end

    def sanitize_filename(name)
      name.to_s.downcase.gsub(/[^a-z0-9\-_]/, '_').gsub(/_+/, '_')
    end
  end
end
