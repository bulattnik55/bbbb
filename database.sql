-- База данных для сайта "Корочки.есть"
-- Версия: 1.0
-- Дата создания: 2025-01-01

-- Создание базы данных
CREATE DATABASE IF NOT EXISTS korochki_est CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE korochki_est;

-- Таблица пользователей
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fio VARCHAR(255) NOT NULL COMMENT 'ФИО пользователя',
    phone VARCHAR(20) NOT NULL UNIQUE COMMENT 'Номер телефона',
    login VARCHAR(50) NOT NULL UNIQUE COMMENT 'Логин для входа',
    password_hash VARCHAR(255) NOT NULL COMMENT 'Хеш пароля',
    email VARCHAR(100) NOT NULL UNIQUE COMMENT 'Email адрес',
    role ENUM('user', 'admin') DEFAULT 'user' COMMENT 'Роль пользователя',
    is_active BOOLEAN DEFAULT TRUE COMMENT 'Активен ли аккаунт',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата регистрации',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Дата обновления',
    INDEX idx_login (login),
    INDEX idx_email (email),
    INDEX idx_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Пользователи системы';

-- Таблица курсов
CREATE TABLE IF NOT EXISTS courses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL COMMENT 'Название курса',
    slug VARCHAR(255) NOT NULL UNIQUE COMMENT 'URL-адрес курса',
    description TEXT COMMENT 'Описание курса',
    short_description VARCHAR(500) COMMENT 'Краткое описание',
    price DECIMAL(10, 2) NOT NULL COMMENT 'Стоимость курса',
    duration_months INT NOT NULL COMMENT 'Длительность в месяцах',
    format ENUM('online', 'offline', 'hybrid') DEFAULT 'online' COMMENT 'Формат обучения',
    has_certificate BOOLEAN DEFAULT TRUE COMMENT 'Выдается ли сертификат',
    image VARCHAR(255) COMMENT 'Путь к изображению курса',
    is_active BOOLEAN DEFAULT TRUE COMMENT 'Активен ли курс',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата создания',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Дата обновления',
    INDEX idx_slug (slug),
    INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Курсы и тренинги';

-- Таблица программы курсов (что изучается)
CREATE TABLE IF NOT EXISTS course_topics (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL COMMENT 'ID курса',
    topic_text TEXT NOT NULL COMMENT 'Текст темы/раздела',
    order_index INT DEFAULT 0 COMMENT 'Порядок отображения',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    INDEX idx_course_id (course_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Программа курсов';

-- Таблица целевой аудитории курсов
CREATE TABLE IF NOT EXISTS course_target_audience (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL COMMENT 'ID курса',
    audience_text TEXT NOT NULL COMMENT 'Описание целевой аудитории',
    order_index INT DEFAULT 0 COMMENT 'Порядок отображения',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    INDEX idx_course_id (course_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Целевая аудитория курсов';

-- Таблица записей на курсы
CREATE TABLE IF NOT EXISTS enrollments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL COMMENT 'ID пользователя',
    course_id INT NOT NULL COMMENT 'ID курса',
    status ENUM('pending', 'confirmed', 'in_progress', 'completed', 'cancelled') DEFAULT 'pending' COMMENT 'Статус записи',
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата записи',
    started_at TIMESTAMP NULL COMMENT 'Дата начала обучения',
    completed_at TIMESTAMP NULL COMMENT 'Дата завершения',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    UNIQUE KEY unique_enrollment (user_id, course_id),
    INDEX idx_user_id (user_id),
    INDEX idx_course_id (course_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Записи пользователей на курсы';

-- Таблица платежей
CREATE TABLE IF NOT EXISTS payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL COMMENT 'ID пользователя',
    course_id INT NOT NULL COMMENT 'ID курса',
    enrollment_id INT NULL COMMENT 'ID записи на курс',
    amount DECIMAL(10, 2) NOT NULL COMMENT 'Сумма платежа',
    payment_method ENUM('cash', 'card', 'installment', 'bank_transfer') NOT NULL COMMENT 'Способ оплаты',
    status ENUM('pending', 'processing', 'completed', 'failed', 'refunded') DEFAULT 'pending' COMMENT 'Статус платежа',
    payment_date TIMESTAMP NULL COMMENT 'Дата оплаты',
    transaction_id VARCHAR(100) COMMENT 'ID транзакции',
    notes TEXT COMMENT 'Примечания',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_course_id (course_id),
    INDEX idx_status (status),
    INDEX idx_payment_date (payment_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Платежи за курсы';

-- Таблица отзывов
CREATE TABLE IF NOT EXISTS reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL COMMENT 'ID пользователя (может быть NULL для анонимных)',
    course_id INT NOT NULL COMMENT 'ID курса',
    name VARCHAR(100) NOT NULL COMMENT 'Имя автора отзыва',
    age INT COMMENT 'Возраст автора',
    profession VARCHAR(100) COMMENT 'Профессия автора',
    rating INT NOT NULL DEFAULT 5 CHECK (rating >= 1 AND rating <= 5) COMMENT 'Рейтинг (1-5)',
    text TEXT NOT NULL COMMENT 'Текст отзыва',
    image VARCHAR(255) COMMENT 'Путь к фото автора',
    is_approved BOOLEAN DEFAULT FALSE COMMENT 'Одобрен ли отзыв модератором',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    INDEX idx_course_id (course_id),
    INDEX idx_user_id (user_id),
    INDEX idx_is_approved (is_approved),
    INDEX idx_rating (rating)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Отзывы о курсах';

-- Таблица контактов (для обращений)
CREATE TABLE IF NOT EXISTS contacts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL COMMENT 'Имя отправителя',
    email VARCHAR(100) NOT NULL COMMENT 'Email отправителя',
    phone VARCHAR(20) COMMENT 'Телефон отправителя',
    subject VARCHAR(255) COMMENT 'Тема обращения',
    message TEXT NOT NULL COMMENT 'Текст сообщения',
    status ENUM('new', 'read', 'replied', 'archived') DEFAULT 'new' COMMENT 'Статус обращения',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Обращения через форму контактов';

-- Вставка тестовых данных

-- Пароль для всех тестовых пользователей: password123 (хеш bcrypt)
INSERT INTO users (fio, phone, login, password_hash, email, role) VALUES
('Иванов Иван Иванович', '+79001234567', 'ivanov', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'ivanov@example.com', 'user'),
('Петрова Мария Сергеевна', '+79001234568', 'petrova', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'petrova@example.com', 'user'),
('Сидоров Петр Александрович', '+79001234569', 'sidorov', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'sidorov@example.com', 'user'),
('Администратор', '+79013451190', 'admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin@korochki.est', 'admin');

-- Курсы
INSERT INTO courses (title, slug, description, short_description, price, duration_months, format, has_certificate, image) VALUES
('Программист C++ и Python', 'programmist-cpp-python', 'Этот курс предназначен для тех, кто хочет стать профессиональным программистом, освоив два популярных языка программирования — C++ и Python. За 6 месяцев вы получите теоретические знания и практический опыт, который поможет вам начать карьеру в сфере разработки программного обеспечения, аналитики данных, машинного обучения и автоматизации.', 'Освойте два востребованных языка и начните карьеру в IT', 45000.00, 6, 'online', TRUE, 'program.webp'),
('Финансовый менеджер', 'finansovyy-menedzher', 'Курс по финансовому менеджменту для тех, кто хочет освоить управление финансами, бюджетирование, финансовый анализ и планирование.', 'Станьте профессиональным финансовым менеджером', 50000.00, 5, 'online', TRUE, 'finance.jpg'),
('Юрист (расширенный)', 'yurist-rasshirennyy', 'Этот расширенный курс предназначен для тех, кто хочет стать профессиональным юристом и получить всесторонние знания в области гражданского, уголовного, административного и семейного права.', 'Получите всесторонние знания в области права', 55000.00, 4, 'online', TRUE, 'yrist.webp'),
('Дизайн', 'dizayn', 'Этот интенсивный курс по дизайну рассчитан на тех, кто хочет освоить профессиональные навыки в области графического и промышленного дизайна.', 'Освойте профессиональные навыки графического и промышленного дизайна', 75000.00, 7, 'online', TRUE, 'design.jpg'),
('Аналитика', 'analitika', 'Этот интенсивный курс по аналитике предназначен для тех, кто хочет стать профессиональным аналитиком и освоить современные инструменты для работы с данными.', 'Освойте современные инструменты для работы с данными', 45000.00, 4, 'online', TRUE, 'analytic.webp');

-- Программа курса "Программист C++ и Python"
INSERT INTO course_topics (course_id, topic_text, order_index) VALUES
(1, 'Основы программирования и алгоритмы', 1),
(1, 'Синтаксис и особенности C++', 2),
(1, 'ООП, работа с памятью и указателями', 3),
(1, 'Многопоточность и асинхронность в C++', 4),
(1, 'Основы Python: структуры данных, функции', 5),
(1, 'Библиотеки: NumPy, Pandas, Matplotlib', 6),
(1, 'Веб и автоматизация на Python', 7),
(1, 'Проекты и практические задания', 8);

-- Целевая аудитория курса "Программист C++ и Python"
INSERT INTO course_target_audience (course_id, audience_text, order_index) VALUES
(1, 'Новичкам в программировании', 1),
(1, 'Студентам технических специальностей', 2),
(1, 'Специалистам для расширения компетенций', 3),
(1, 'Тем, кто хочет начать карьеру в IT', 4);

-- Отзывы
INSERT INTO reviews (user_id, course_id, name, age, profession, rating, text, image, is_approved) VALUES
(NULL, 3, 'Максим Андреев', 27, 'высокооплачиваемый юрист', 5, 'После прохождения курса: (Юрист расширенный) мною заинтересовались популярные компании и меня взяли на работу.', 'maks.webp', TRUE),
(NULL, 2, 'Георгий Иванов', 47, 'Финансовый менеджер', 5, 'Сомневался что у меня что то получится, но решил сменить профессию и наконец то я занимаюсь тем что мне действительно нравится.', 'georgia.webp', TRUE),
(NULL, 1, 'Ольга Сергеева', 25, 'программист', 5, 'Отличный курс! Получила все необходимые знания для начала карьеры программиста. Преподаватели очень опытные и всегда готовы помочь.', 'olga.jpg', TRUE);

-- Примеры записей на курсы
INSERT INTO enrollments (user_id, course_id, status, enrolled_at) VALUES
(1, 1, 'confirmed', '2024-12-01 10:00:00'),
(2, 2, 'in_progress', '2024-11-15 14:30:00'),
(3, 3, 'completed', '2024-10-01 09:00:00');

-- Примеры платежей
INSERT INTO payments (user_id, course_id, enrollment_id, amount, payment_method, status, payment_date) VALUES
(1, 1, 1, 45000.00, 'card', 'completed', '2024-12-01 10:30:00'),
(2, 2, 2, 50000.00, 'installment', 'processing', NULL),
(3, 3, 3, 55000.00, 'card', 'completed', '2024-10-01 09:30:00');

