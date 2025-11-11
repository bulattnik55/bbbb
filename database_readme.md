# База данных для сайта "Корочки.есть"

## Описание

Полная структура базы данных для образовательной платформы "Корочки.есть", включающая управление пользователями, курсами, записями, платежами и отзывами.

## Установка

### MySQL/MariaDB

```bash
mysql -u root -p < database.sql
```

### Или через phpMyAdmin

1. Откройте phpMyAdmin
2. Создайте новую базу данных или выберите существующую
3. Перейдите на вкладку "Импорт"
4. Выберите файл `database.sql`
5. Нажмите "Вперед"

## Структура базы данных

### Таблицы

#### 1. `users` - Пользователи
Хранит информацию о зарегистрированных пользователях.

**Поля:**
- `id` - Уникальный идентификатор
- `fio` - ФИО пользователя
- `phone` - Номер телефона (уникальный)
- `login` - Логин для входа (уникальный)
- `password_hash` - Хеш пароля (рекомендуется bcrypt)
- `email` - Email адрес (уникальный)
- `role` - Роль (user/admin)
- `is_active` - Активен ли аккаунт
- `created_at` - Дата регистрации
- `updated_at` - Дата последнего обновления

#### 2. `courses` - Курсы
Информация о доступных курсах.

**Поля:**
- `id` - Уникальный идентификатор
- `title` - Название курса
- `slug` - URL-адрес курса (уникальный)
- `description` - Полное описание
- `short_description` - Краткое описание
- `price` - Стоимость
- `duration_months` - Длительность в месяцах
- `format` - Формат (online/offline/hybrid)
- `has_certificate` - Выдается ли сертификат
- `image` - Путь к изображению
- `is_active` - Активен ли курс
- `created_at` - Дата создания
- `updated_at` - Дата обновления

#### 3. `course_topics` - Программа курсов
Что изучается на курсе.

**Поля:**
- `id` - Уникальный идентификатор
- `course_id` - Ссылка на курс
- `topic_text` - Текст темы/раздела
- `order_index` - Порядок отображения

#### 4. `course_target_audience` - Целевая аудитория
Кому подходит курс.

**Поля:**
- `id` - Уникальный идентификатор
- `course_id` - Ссылка на курс
- `audience_text` - Описание целевой аудитории
- `order_index` - Порядок отображения

#### 5. `enrollments` - Записи на курсы
Связь пользователей с курсами.

**Поля:**
- `id` - Уникальный идентификатор
- `user_id` - Ссылка на пользователя
- `course_id` - Ссылка на курс
- `status` - Статус (pending/confirmed/in_progress/completed/cancelled)
- `enrolled_at` - Дата записи
- `started_at` - Дата начала обучения
- `completed_at` - Дата завершения

#### 6. `payments` - Платежи
Информация о платежах за курсы.

**Поля:**
- `id` - Уникальный идентификатор
- `user_id` - Ссылка на пользователя
- `course_id` - Ссылка на курс
- `enrollment_id` - Ссылка на запись
- `amount` - Сумма платежа
- `payment_method` - Способ оплаты (cash/card/installment/bank_transfer)
- `status` - Статус (pending/processing/completed/failed/refunded)
- `payment_date` - Дата оплаты
- `transaction_id` - ID транзакции
- `notes` - Примечания

#### 7. `reviews` - Отзывы
Отзывы пользователей о курсах.

**Поля:**
- `id` - Уникальный идентификатор
- `user_id` - Ссылка на пользователя (может быть NULL)
- `course_id` - Ссылка на курс
- `name` - Имя автора отзыва
- `age` - Возраст автора
- `profession` - Профессия автора
- `rating` - Рейтинг (1-5)
- `text` - Текст отзыва
- `image` - Путь к фото автора
- `is_approved` - Одобрен ли модератором
- `created_at` - Дата создания
- `updated_at` - Дата обновления

#### 8. `contacts` - Обращения
Обращения через форму контактов.

**Поля:**
- `id` - Уникальный идентификатор
- `name` - Имя отправителя
- `email` - Email отправителя
- `phone` - Телефон отправителя
- `subject` - Тема обращения
- `message` - Текст сообщения
- `status` - Статус (new/read/replied/archived)
- `created_at` - Дата создания
- `updated_at` - Дата обновления

## Примеры запросов

### Получить все активные курсы
```sql
SELECT * FROM courses WHERE is_active = TRUE ORDER BY created_at DESC;
```

### Получить курсы пользователя
```sql
SELECT c.*, e.status, e.enrolled_at 
FROM courses c
JOIN enrollments e ON c.id = e.course_id
WHERE e.user_id = 1;
```

### Получить отзывы по курсу
```sql
SELECT * FROM reviews 
WHERE course_id = 1 AND is_approved = TRUE 
ORDER BY created_at DESC;
```

### Получить статистику по курсам
```sql
SELECT 
    c.title,
    COUNT(e.id) as enrollments_count,
    SUM(CASE WHEN p.status = 'completed' THEN 1 ELSE 0 END) as paid_count,
    SUM(CASE WHEN p.status = 'completed' THEN p.amount ELSE 0 END) as total_revenue
FROM courses c
LEFT JOIN enrollments e ON c.id = e.course_id
LEFT JOIN payments p ON c.id = p.course_id
GROUP BY c.id, c.title;
```

## Безопасность

⚠️ **Важно:**
- Все пароли должны храниться в виде хешей (рекомендуется bcrypt)
- Используйте подготовленные запросы (prepared statements) для защиты от SQL-инъекций
- Регулярно делайте резервные копии базы данных
- Ограничьте доступ к базе данных только необходимым пользователям

## Тестовые данные

В файле `database.sql` включены тестовые данные:
- 4 пользователя (3 обычных + 1 администратор)
- 5 курсов
- 3 отзыва
- Примеры записей и платежей

**Тестовые учетные данные:**
- Логин: `admin`, Пароль: `password123`
- Логин: `ivanov`, Пароль: `password123`
- Логин: `petrova`, Пароль: `password123`
- Логин: `sidorov`, Пароль: `password123`

⚠️ **Внимание:** В продакшене обязательно измените пароли администратора!

## Поддержка

При возникновении вопросов или проблем обращайтесь к разработчику.

