-- Запуск на исходном наборе данных после install.sql.
-- Исключение прерывает проверку. ROLLBACK сохраняет исходные строки.
BEGIN;
SET LOCAL TIME ZONE 'Asia/Novosibirsk';

DO $$
DECLARE
    tbl text;
    rows_found bigint;
    total bigint := 0;
BEGIN
    FOREACH tbl IN ARRAY ARRAY[
        'countries','genres','persons','movies','movie_genres','movie_persons',
        'users','subscription_plans','subscriptions','payments','views','reviews'
    ] LOOP
        EXECUTE format('SELECT count(*) FROM %I', tbl) INTO rows_found;
        IF rows_found < 15 THEN
            RAISE EXCEPTION 'Недостаточно данных в %', tbl;
        END IF;
        total := total + rows_found;
    END LOOP;
    RAISE NOTICE 'Проверены 12 таблиц, всего строк %', total;

    IF NOT EXISTS (SELECT FROM movie_stats WHERE movie_id = 1
        AND sessions = 7 AND viewers = 6 AND votes = 3 AND score = 8.67)
       OR NOT EXISTS (SELECT FROM movie_stats WHERE movie_id = 16
        AND sessions = 0 AND votes = 0 AND score IS NULL) THEN
        RAISE EXCEPTION 'Ошибка агрегирования movie_stats';
    END IF;
    IF (SELECT sum(amount) FROM payments WHERE status = 'success'
        AND paid_at >= '2026-12-01' AND paid_at < '2027-01-01')
        IS DISTINCT FROM 5235 THEN
        RAISE EXCEPTION 'Ошибка расчёта выручки за декабрь';
    END IF;
    RAISE NOTICE 'Сводка по фильмам и декабрьская выручка проверены';
END;
$$;

-- Проверяем код именно ожидаемой ошибки. Для бизнес-правил сверяем
-- и имя ограничения, чтобы другой отказ не мог скрыть дефект.
CREATE FUNCTION pg_temp.expect_error(
    command text, expected_code text, rule_name text DEFAULT NULL
) RETURNS void LANGUAGE plpgsql AS $$
DECLARE
    actual_rule text;
BEGIN
    BEGIN
        EXECUTE command;
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS actual_rule = CONSTRAINT_NAME;
        IF SQLSTATE <> expected_code
           OR (rule_name IS NOT NULL AND rule_name <> actual_rule) THEN
            RAISE;
        END IF;
        RAISE NOTICE 'Ожидаемый отказ [%] %', SQLSTATE, SQLERRM;
        RETURN;
    END;
    RAISE EXCEPTION 'Не получен ожидаемый отказ для %', command;
END;
$$;

DO $$
BEGIN
    PERFORM pg_temp.expect_error(
        $q$INSERT INTO reviews(user_id,movie_id,rating) VALUES (1,1,7)$q$, '23505');
    PERFORM pg_temp.expect_error(
        $q$INSERT INTO reviews(user_id,movie_id,rating) VALUES (1,16,11)$q$, '23514');
    PERFORM pg_temp.expect_error(
        $q$INSERT INTO reviews(user_id,movie_id,rating) VALUES (1,-1,7)$q$, '23503');
    PERFORM pg_temp.expect_error(
        $q$CALL activate_subscription(17,2,'card')$q$, 'P0001');
    PERFORM pg_temp.expect_error(
        $q$CALL activate_subscription(16,15,'card')$q$, 'P0001');
    PERFORM pg_temp.expect_error(
        $q$CALL activate_subscription(16,2,'unknown')$q$, '23514');
    IF EXISTS (SELECT FROM subscriptions WHERE user_id = 16 AND status = 'active') THEN
        RAISE EXCEPTION 'Осталась подписка после ошибки платежа';
    END IF;

    CALL activate_subscription(16, 2, 'sbp');
    IF NOT EXISTS (
        SELECT FROM subscriptions s JOIN payments p USING (subscription_id)
        WHERE s.user_id = 16 AND s.status = 'active'
          AND s.start_date = current_date AND s.end_date = current_date + 30
          AND p.amount = 299 AND p.method = 'sbp' AND p.status = 'success'
    ) THEN RAISE EXCEPTION 'Не найдена оплаченная подписка'; END IF;
    PERFORM pg_temp.expect_error(
        $q$CALL activate_subscription(16,2,'sbp')$q$, '23505', 'one_active_subscription');

    CALL activate_subscription(18, 14);
    IF NOT EXISTS (
        SELECT FROM subscriptions s LEFT JOIN payments p USING (subscription_id)
        WHERE s.user_id = 18 AND s.status = 'active' AND p.payment_id IS NULL
          AND s.end_date = current_date + 7
    ) THEN RAISE EXCEPTION 'Ошибка пробной подписки'; END IF;

    -- Обе границы периода, изменение существующей строки и лишние минуты.
    INSERT INTO views (user_id,movie_id,started_at,watched_min,device_type)
    VALUES (16,1,current_date,96,'tv'),
           (16,1,current_date + interval '30 days - 1 second',1,'web');
    PERFORM pg_temp.expect_error(
        $q$INSERT INTO views(user_id,movie_id,started_at,device_type)
           VALUES (16,1,current_date + 30,'tv')$q$, '23514', 'view_access');
    PERFORM pg_temp.expect_error(
        $q$UPDATE views SET started_at = current_date - 1 WHERE user_id = 16$q$,
        '23514', 'view_access');
    PERFORM pg_temp.expect_error(
        $q$UPDATE views SET watched_min = 97 WHERE user_id = 16$q$,
        '23514', 'view_duration');

    SET CONSTRAINTS ALL IMMEDIATE;
    PERFORM pg_temp.expect_error(
        $q$DELETE FROM movie_genres WHERE movie_id = 1$q$, '23514', 'movie_has_genre');
    RAISE NOTICE 'Все проверки пройдены';
END;
$$;
ROLLBACK;
