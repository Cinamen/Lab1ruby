# lib/archive_sender.rb
require 'sidekiq'
require 'pony'
require_relative 'my_application_antonyk'

module MyApplicationAntonyk
  class ArchiveSender
    include Sidekiq::Worker

    # Налаштування черги
    sidekiq_options retry: false

    def perform(email, archive_path)
      unless File.exist?(archive_path)
        puts "❌ Файл архіву не знайдено: #{archive_path}"
        return
      end

      puts "📧 Починаю відправку архіву на #{email}..."

      # Налаштування SMTP (для прикладу Gmail, але краще використовувати змінні середовища)
      # Для локального тестування без паролів можна використовувати :via => :test
      Pony.mail(
        to: email,
        subject: 'Результати парсингу (MyApplicationAntonyk)',
        body: 'Доброго дня! Ваші дані успішно зібрані та заархівовані. Див. вкладення.',
        attachments: { File.basename(archive_path) => File.read(archive_path) },
        via: :smtp, 
        via_options: {
          address:              'smtp.gmail.com',
          port:                 587,
          user_name:            'kostyaantonyk@gmail.com', # Замініть на реальний для тесту
          password:             'password',    # Пароль додатка
          authentication:       :plain,
          enable_starttls_auto: true
        }
      )

      puts "✅ Лист успішно відправлено на #{email}"
    rescue => e
      puts "❌ Помилка відправки пошти: #{e.message}"
    end
  end
end