Ось готовий, професійно оформлений файл `README.md` для вашого проєкту. Він містить опис функціоналу, інструкцію зі встановлення, налаштування та запуску.

Створіть файл з назвою **`README.md`** у кореневій папці вашого проєкту (`D:\STDU\Ruby\Lab1\`) і вставте туди цей текст.

-----

````markdown
# MyApplicationAntonyk 🕷️📚

**MyApplicationAntonyk** — це комплексний Ruby-додаток для автоматизованого збору даних (Web Scraping) з веб-сайтів, їх обробки та збереження у різних форматах та базах даних.

Проєкт розроблений як навчальна лабораторна робота для демонстрації принципів ООП, модульності, роботи з мережею, базами даних та багатопотоковістю в Ruby.

## 🚀 Основні можливості

* **Парсинг сайтів:** Збір даних про книги (назва, ціна, опис, категорія) з сайту `books.toscrape.com`.
* **Багатопотоковість:** Прискорений збір даних та завантаження зображень у кілька потоків.
* **Мультиформатне збереження:**
    * 📄 CSV
    * 📝 JSON
    * 🗂️ YAML (окремі файли)
* **Бази даних:**
    * 🗄️ SQLite (автоматичне створення таблиць та запис).
    * 🍃 MongoDB (підтримка підключення та запису документів).
* **Медіа:** Автоматичне завантаження та сортування зображень обкладинок по папках категорій.
* **Архівація:** Автоматичне створення ZIP-архіву з результатами роботи.
* **Email-сповіщення:** Можливість фонової відправки результатів на пошту (через Sidekiq + Pony).
* **Гнучка конфігурація:** Управління всіма параметрами через YAML-файли та клас `Configurator`.
* **Логування:** Детальне логування всіх етапів роботи.

## 🛠️ Вимоги

* **Ruby:** версія 3.0 або вище (рекомендовано 3.4+).
* **Bundler:** для управління гемами.
* **SQLite3:** встановлені системні бібліотеки.
* **Redis:** (опціонально) для роботи фонових задач Sidekiq.
* **MongoDB:** (опціонально) для роботи з NoSQL базою даних.

## 📦 Встановлення

1.  **Клонуйте репозиторій** (або завантажте файли проєкту):
    ```bash
    git clone [https://github.com/your-username/MyApplicationAntonyk.git](https://github.com/your-username/MyApplicationAntonyk.git)
    cd MyApplicationAntonyk
    ```

2.  **Встановіть необхідні бібліотеки (Gems):**
    ```bash
    bundle install
    ```

3.  **Специфіка для Windows (важливо для SQLite):**
    Якщо виникають помилки з `sqlite3`, виконайте у терміналі *Start Command Prompt with Ruby* (від імені адміністратора):
    ```powershell
    ridk exec pacman -S mingw-w64-ucrt-x86_64-sqlite3
    gem install sqlite3 --platform=ruby
    ```

## ⚙️ Налаштування

Усі налаштування знаходяться у папці `config/`.

### 1. `config/web_parser.yaml`
Налаштування селекторів для парсингу:
```yaml
web_scraping:
  start_page: [https://books.toscrape.com/index.html](https://books.toscrape.com/index.html)
  product_name_selector: "h3 > a"
  product_price_selector: ".product_price .price_color"
  # ... інші селектори
````

### 2\. `config/database_config.yaml`

Налаштування підключення до баз даних:

```yaml
database_config:
  database_type: sqlite  # або 'mongodb'
  sqlite_database:
    db_file: db/local_database.sqlite
```

### 3\. Управління запуску (`lib/main.rb`)

У файлі `lib/main.rb` ви можете вмикати або вимикати окремі модулі через `configurator.configure`:

```ruby
configurator.configure(
  run_website_parser: 1,    # 1 = Увімкнути
  run_save_to_csv: 1,       # 1 = Увімкнути
  run_save_to_yaml: 0,      # 0 = Вимкнути
  # ...
)
```

## ▶️ Запуск

### Основний запуск (через Rake)

Найзручніший спосіб запустити додаток:

```bash
rake run
```

### Альтернативний запуск (напряму)

```bash
ruby lib/main.rb
```

## 📂 Структура проєкту

```text
MyApplicationAntonyk/
│
├── config/                 # Конфігураційні файли (YAML)
│   ├── default_config.yaml
│   ├── database_config.yaml
│   ├── web_parser.yaml
│   └── logging.yaml
│
├── lib/                    # Вихідний код
│   ├── main.rb             # Точка входу
│   ├── engine.rb           # Головний клас управління
│   ├── configurator.rb     # Клас конфігурації
│   ├── simple_website_parser.rb # Парсер
│   ├── cart.rb             # Управління колекцією товарів
│   ├── item.rb             # Модель товару
│   ├── database_connector.rb # Робота з БД
│   ├── logger_manager.rb   # (всередині модуля) Логування
│   └── app_config_loader.rb # Завантажувач бібліотек
│
├── db/                     # Сюди зберігається база SQLite
├── logs/                   # Лог-файли (app.log)
├── media/                  # Завантажені зображення (сортовані по категоріях)
├── output/                 # Результати (CSV, JSON, ZIP)
├── Gemfile                 # Список залежностей
├── Rakefile                # Задачі для запуску
└── README.md               # Документація
```

## 🔍 Перевірка результатів

Після успішного виконання програми:

1.  Перевірте папку **`output/`**: там будуть файли `data.json`, `data.csv` та архів `results_archive.zip`.
2.  Перевірте папку **`media/`**: там будуть завантажені обкладинки книг.
3.  Перевірте папку **`db/`**: там з'явиться файл бази даних.
4.  Деталі роботи можна переглянути у файлі **`logs/app.log`**.


```
```
