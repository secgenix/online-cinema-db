-- 1. Какие фильмы посмотрели хотя бы четыре разных зрителя?
SELECT m.title, count(DISTINCT v.user_id) AS viewers,
       count(*) AS sessions, sum(v.watched_min) AS minutes
FROM movies m JOIN views v USING (movie_id)
WHERE v.watched_min > 0
GROUP BY m.movie_id, m.title
HAVING count(DISTINCT v.user_id) >= 4
ORDER BY viewers DESC, minutes DESC, m.movie_id;

-- 2. Сколько принесли тарифы с двумя и более успешными оплатами в декабре?
SELECT p.name, count(*) AS paid, sum(t.amount) AS revenue
FROM subscription_plans p
JOIN subscriptions s USING (plan_id)
JOIN payments t USING (subscription_id)
WHERE t.status = 'success'
  AND t.paid_at >= '2026-12-01 00:00+07'
  AND t.paid_at <  '2027-01-01 00:00+07'
GROUP BY p.plan_id, p.name
HAVING count(*) >= 2
ORDER BY revenue DESC, p.plan_id;

-- 3. Кто посмотрел минимум четыре разных фильма и сколько времени потратил?
SELECT u.display_name, count(DISTINCT v.movie_id) AS films,
       sum(v.watched_min) AS minutes
FROM users u JOIN views v USING (user_id)
WHERE u.is_active AND v.watched_min > 0
GROUP BY u.user_id, u.display_name
HAVING count(DISTINCT v.movie_id) >= 4
ORDER BY minutes DESC, u.user_id;

-- 4. В каких жанрах зафиксировано десять или больше сеансов?
SELECT g.name, count(DISTINCT v.movie_id) AS films,
       count(*) AS sessions, count(DISTINCT v.user_id) AS viewers
FROM genres g
JOIN movie_genres mg USING (genre_id)
JOIN views v USING (movie_id)
WHERE v.watched_min > 0
GROUP BY g.genre_id, g.name
HAVING count(*) >= 10
ORDER BY sessions DESC, g.genre_id;

-- 5. Какие фильмы с тремя и более отзывами получили средний балл от 8?
SELECT m.title, count(*) AS votes,
       round(avg(r.rating), 2) AS score, min(r.rating) AS lowest
FROM movies m JOIN reviews r USING (movie_id)
GROUP BY m.movie_id, m.title
HAVING count(*) >= 3 AND avg(r.rating) >= 8
ORDER BY score DESC, votes DESC, m.movie_id;
