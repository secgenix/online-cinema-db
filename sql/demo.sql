-- Демонстрация на тестовом наборе. Изменения строк откатываются.
SELECT * FROM movie_stats
WHERE movie_id IN (1, 5, 16)
ORDER BY movie_id;

BEGIN;
CALL activate_subscription(16, 2, 'sbp');
SELECT u.display_name, p.name, s.end_date - s.start_date AS days,
       t.amount, t.method, t.status
FROM subscriptions s
JOIN users u USING (user_id)
JOIN subscription_plans p USING (plan_id)
JOIN payments t USING (subscription_id)
WHERE s.user_id = 16 AND s.status = 'active';

INSERT INTO views (user_id, movie_id, watched_min, device_type)
VALUES (16, 1, 25, 'tv')
RETURNING user_id, movie_id, watched_min, device_type;
ROLLBACK;

-- После отката у зрителя 16 нет действующей подписки.
-- Ожидается отказ. Перехватываем только нарушение доступа.
DO $$
DECLARE
    reason text;
BEGIN
    INSERT INTO views (user_id, movie_id, watched_min, device_type)
    VALUES (16, 1, 25, 'tv');
    RAISE EXCEPTION 'Проверка доступа не сработала';
EXCEPTION WHEN check_violation THEN
    GET STACKED DIAGNOSTICS reason = CONSTRAINT_NAME;
    IF reason <> 'view_access' THEN RAISE; END IF;
    RAISE NOTICE 'Триггер отклонил запрос. %', SQLERRM;
END;
$$;
