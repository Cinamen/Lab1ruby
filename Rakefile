# Rakefile
desc "Запуск основного додатку (main.rb)"
task :run do
  puts "🛠️  Виконується Rake-задача: run"
  # Використовуємо system або ruby, щоб запустити процес
  system("ruby lib/main.rb")
end

desc "Запуск тестів для бази даних (перевірка з'єднання)"
task :test_db do
  puts "🛠️  Виконується Rake-задача: test_db"
  # Тут можна викликати окремий скрипт або код
  ruby "lib/database_connector.rb" 
  # Примітка: це спрацює, тільки якщо в database_connector.rb є код виклику, 
  # або можна створити окремий файл test_db.rb
end

task :default => :run