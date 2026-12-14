-- Учебный набор для пустой БД. Идентификаторы начинаются с 1.
-- Названия фильмов, имена персонажей и события вымышлены.
INSERT INTO countries (name, iso_code) VALUES
    ('Россия', 'RU'), ('Япония', 'JP'), ('Франция', 'FR'),
    ('Италия', 'IT'), ('Канада', 'CA'), ('Бразилия', 'BR'),
    ('Германия', 'DE'), ('Индия', 'IN'), ('Испания', 'ES'),
    ('Китай', 'CN'), ('Аргентина', 'AR'), ('Турция', 'TR'),
    ('Мексика', 'MX'), ('Норвегия', 'NO'), ('Казахстан', 'KZ');

INSERT INTO genres (name) VALUES
    ('Драма'), ('Комедия'), ('Приключения'), ('Детектив'), ('Фантастика'),
    ('Семейный'), ('Триллер'), ('Мелодрама'), ('Исторический'), ('Музыкальный'),
    ('Спорт'), ('Анимация'), ('Документальный'), ('Фэнтези'), ('Короткий метр');

INSERT INTO persons (full_name, birth_date, country_id) VALUES
    ('Лидия Рощина', '1986-04-15', 1), ('Аки Томода', '1979-01-03', 2),
    ('Софи Леблан', '1982-02-13', 3), ('Дино Ферри', '1971-08-09', 4),
    ('Марк Хилл', '1993-07-14', 5), ('Клара Лима', '1981-12-11', 6),
    ('Эрик Кох', '1977-12-19', 7), ('Рани Капур', '1990-05-02', 8),
    ('Хуан Солер', '1984-05-11', 9), ('Вэй Чэнь', '1978-10-12', 10),
    ('Диего Рива', '1988-09-10', 11), ('Элиф Дениз', '1981-11-07', 12),
    ('Лусия Рейес', '1985-09-02', 13), ('Тор Берг', '1991-04-04', 14),
    ('Алия Алимова', '1990-10-11', 15), ('Степан Рябов', '1989-12-22', 1),
    ('Мари Фонтен', '1996-08-06', 3), ('Сора Мори', NULL, 2),
    ('Никита Горин', '1997-03-19', 1), ('Лина Верн', NULL, NULL);

INSERT INTO movies
    (title, original_title, release_year, duration_min, age_rating,
     country_id, description, added_at)
SELECT title, original_title, year, minutes, age, country, plot, '2026-09-01 10:00+07'
FROM (VALUES
    ('Пятый причал', NULL, 2025, 96, '12+', 1, 'Паромщик ищет пропавшую лодку.'),
    ('Чайный поезд', 'Tea Train', 2024, 82, '6+', 2, 'Две сестры везут чай через горы.'),
    ('Окно во двор', 'Sur la cour', 2023, 104, '12+', 3, 'Пианистка узнаёт соседей по звукам.'),
    ('Июль в Бари', 'Luglio a Bari', 2020, 98, '16+', 4, 'Хозяева пекарни встречают старых друзей.'),
    ('Ледовый рейс', 'Ice Run', 2026, 116, '12+', 5, 'Курьер пересекает замёрзшее озеро.'),
    ('Мяч на крыше', 'Bola no telhado', 2024, 88, '6+', 6, 'Соседи играют в дворовый футбол.'),
    ('Код маяка', 'Leuchtfeuer', 2025, 108, '16+', 7, 'Инженер расшифровывает сигнал.'),
    ('Первый аккорд', 'First Chord', 2022, 135, '12+', 8, 'Скрипачка собирает ансамбль.'),
    ('Двор без тени', 'Patio sin sombra', 2023, 90, '16+', 9, 'Детектив проверяет алиби художника.'),
    ('Город ветра', 'Wind City', 2021, 77, '0+', 10, 'Бумажный змей ищет дорогу домой.'),
    ('Финиш в дождь', 'Meta bajo lluvia', 2025, 101, '12+', 11, 'Тренер готовит команду к забегу.'),
    ('Архив порта', 'Liman', 2019, 112, '12+', 12, 'Архивист находит судовой журнал.'),
    ('Голос песка', 'Voz de arena', 2024, 23, '6+', 13, 'Звукорежиссёр записывает шум пустыни.'),
    ('Свет в заливе', 'Lys i bukta', 2022, 61, '0+', 14, 'Наблюдения за морскими птицами.'),
    ('Степной ветер', NULL, 2026, 105, '12+', 15, 'Друзья идут по старой почтовой дороге.'),
    ('Дежурный свет', NULL, 2026, 28, '6+', 1, 'Ночная смена в планетарии.')
) AS film(title, original_title, year, minutes, age, country, plot);

INSERT INTO movie_genres (movie_id, genre_id) VALUES
    (1, 1), (1, 4), (2, 3), (2, 6), (2, 12), (3, 1), (3, 10),
    (4, 2), (4, 8), (5, 3), (5, 7), (6, 2), (6, 11), (7, 4),
    (7, 5), (8, 8), (8, 10), (9, 4), (9, 7), (10, 12), (10, 14),
    (11, 1), (11, 11), (12, 4), (12, 9), (13, 13), (13, 15),
    (14, 13), (15, 3), (15, 9), (16, 5), (16, 15);

INSERT INTO movie_persons (movie_id, person_id, role)
SELECT movie_id, movie_id, 'director' FROM movies ORDER BY movie_id;

INSERT INTO movie_persons (movie_id, person_id, role, character_name) VALUES
    (1, 1, 'writer', NULL), (1, 16, 'actor', 'Николай'), (1, 19, 'actor', 'Егор'),
    (2, 18, 'actor', 'Ая'), (3, 17, 'actor', 'Жанна'), (4, 4, 'actor', 'Лука'),
    (5, 20, 'actor', 'Эмма'), (6, 6, 'writer', NULL), (7, 5, 'actor', 'Алекс'),
    (8, 8, 'producer', NULL), (9, 9, 'actor', 'Педро'), (10, 18, 'actor', 'Мэй'),
    (11, 6, 'actor', 'Клара'), (12, 12, 'writer', NULL), (13, 20, 'producer', NULL),
    (14, 5, 'producer', NULL), (15, 19, 'actor', 'Иван'), (16, 1, 'writer', NULL);

-- В учебных профилях вместо хешей стоят метки !demo.
-- Реальные учётные данные и адреса здесь не используются.
INSERT INTO users (email, password_hash, display_name, birth_date, registered_at, is_active)
SELECT 'viewer' || n || '@example.org', '!demo-' || n, nickname,
       date '1982-05-01' + (n * 431)::integer, '2026-09-10 12:00+07', n <> 17
FROM unnest(ARRAY[
    'Аня', 'Миша', 'Саша', 'Даша', 'Сева', 'Алёна', 'Ира', 'Марат', 'Нина',
    'Лев', 'Вика', 'Олег', 'Артём', 'Зоя', 'Яна', 'Рита', 'Денис', 'Вера'
]) WITH ORDINALITY AS profile(nickname, n)
ORDER BY n;

INSERT INTO subscription_plans
    (name, price, duration_days, max_quality, max_devices, is_active)
VALUES
    ('Старт', 149, 30, 'SD', 1, true),
    ('Дом', 299, 30, 'HD', 2, true),
    ('Семья', 449, 30, 'FHD', 4, true),
    ('Премиум', 649, 30, '4K', 5, true),
    ('Студенческий', 199, 30, 'HD', 1, true),
    ('Старт 90', 399, 90, 'SD', 1, true),
    ('Дом 90', 799, 90, 'HD', 2, true),
    ('Семья 90', 1199, 90, 'FHD', 4, true),
    ('Премиум 90', 1749, 90, '4K', 5, true),
    ('Студенческий 90', 549, 90, 'HD', 1, true),
    ('Старт 365', 1490, 365, 'SD', 1, true),
    ('Дом 365', 2990, 365, 'HD', 2, true),
    ('Семья 365', 4490, 365, 'FHD', 4, true),
    ('Пробный', 0, 7, 'HD', 1, true),
    ('Архивный', 99, 30, 'SD', 1, false);

-- Срез за декабрь 2026 года. Граница end_date не включается.
INSERT INTO subscriptions (user_id, plan_id, start_date, end_date, status, auto_renew)
SELECT u.user_id, p.plan_id, date '2026-12-01', date '2026-12-01' + p.duration_days,
       'active', u.user_id % 3 <> 0
FROM users u
JOIN subscription_plans p ON p.plan_id = (u.user_id - 1) % 5 + 1
WHERE u.user_id <= 15
ORDER BY u.user_id;

INSERT INTO subscriptions (user_id, plan_id, start_date, end_date, status, auto_renew)
VALUES
    (1, 15, '2026-11-01', '2026-12-01', 'expired', false),
    (2, 1, '2026-11-01', '2026-12-01', 'expired', false),
    (16, 3, '2026-11-05', '2026-11-10', 'cancelled', false),
    (18, 2, '2026-11-01', '2026-12-01', 'expired', false);

INSERT INTO payments (subscription_id, amount, paid_at, method, status)
SELECT s.subscription_id, p.price,
       (s.start_date + time '08:00') AT TIME ZONE 'Asia/Novosibirsk',
       (ARRAY['card','sbp','wallet'])[1 + s.user_id % 3],
       CASE WHEN s.status = 'cancelled' THEN 'refunded' ELSE 'success' END
FROM subscriptions s JOIN subscription_plans p USING (plan_id)
ORDER BY s.subscription_id;

INSERT INTO payments (subscription_id, amount, paid_at, method, status) VALUES
    (2, 299, '2026-12-01 07:55+07', 'card', 'failed'),
    (7, 299, '2026-12-01 07:59+07', 'sbp', 'failed'),
    (9, 649, '2026-12-01 07:50+07', 'wallet', 'failed');

-- В каждой строке заданы просмотры одного зрителя за 2–6 декабря.
-- Повтор одного фильма считается отдельным сеансом.
INSERT INTO views (user_id, movie_id, started_at, watched_min, device_type)
SELECT u, m, timestamptz '2026-12-01 18:00+07' + i * interval '1 day'
             + u * interval '7 minutes',
       least(duration_min, 12 + (u * 17 + i * 31) % 126),
       (ARRAY['web','tv','mobile','tablet'])[1 + (u + i)::integer % 4]
FROM (VALUES
    (1, ARRAY[1,2,5,1,7]), (2, ARRAY[2,3,7,10]), (3, ARRAY[1,5,7,8]),
    (4, ARRAY[3,4,9]), (5, ARRAY[5,1,11,15,2]), (6, ARRAY[6,11,5]),
    (7, ARRAY[7,9,12,7]), (8, ARRAY[8,3,4,2]), (9, ARRAY[9,7,1]),
    (10, ARRAY[10,2,6,14]), (11, ARRAY[11,5,1,12]), (12, ARRAY[12,15,14]),
    (13, ARRAY[13,14,10]), (14, ARRAY[14,13,2,1]), (15, ARRAY[15,5,2])
) AS history(u, films)
CROSS JOIN LATERAL unnest(films) WITH ORDINALITY AS session(m, i)
JOIN movies ON movie_id = m
ORDER BY u, i;

-- Отзыв относится к просмотренному фильму. Часть отзывов без комментария.
INSERT INTO reviews (user_id, movie_id, rating, comment, created_at)
SELECT u, m, stars, body, timestamptz '2026-12-07 19:00+07' + u * interval '5 minutes'
FROM (VALUES
    (1, 1, 9, 'Пересмотрела ради финала.'), (1, 2, 8, NULL),
    (2, 2, 10, 'Красивые пейзажи.'), (2, 7, 8, NULL),
    (3, 1, 8, NULL), (3, 5, 9, 'Понравилась сцена на озере.'),
    (4, 3, 7, NULL), (4, 9, 6, 'Слишком рано разгадала тайну.'),
    (5, 5, 10, NULL), (5, 1, 10, NULL), (6, 6, 7, NULL),
    (7, 7, 9, 'Финал удивил.'), (7, 9, 8, NULL), (8, 8, 8, NULL),
    (8, 2, 9, NULL), (9, 7, 10, NULL), (10, 10, 9, NULL),
    (11, 5, 8, NULL), (12, 12, 8, NULL), (13, 14, 9, NULL),
    (14, 14, 8, 'Отличная съёмка птиц.'), (15, 15, 9, NULL)
) AS feedback(u, m, stars, body)
ORDER BY u, m;
