-- Сводка для карточки фильма. Отдельная агрегация исключает
-- произведение числа просмотров на число отзывов.
CREATE VIEW movie_stats AS
SELECT m.movie_id, m.title,
       coalesce(v.sessions, 0) AS sessions,
       coalesce(v.viewers, 0) AS viewers,
       coalesce(r.votes, 0) AS votes, r.score
FROM movies m
LEFT JOIN (
    SELECT movie_id, count(*) AS sessions,
           count(DISTINCT user_id) AS viewers
    FROM views WHERE watched_min > 0
    GROUP BY movie_id
) v USING (movie_id)
LEFT JOIN (
    SELECT movie_id, count(*) AS votes,
           round(avg(rating), 2) AS score
    FROM reviews GROUP BY movie_id
) r USING (movie_id);
