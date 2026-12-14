-- Вызывается после подтверждения оплаты или для бесплатного тарифа.
-- Все изменения выполняются в одной транзакции с CALL.
CREATE PROCEDURE activate_subscription(
    p_user integer, p_plan integer, p_method text DEFAULT NULL
)
LANGUAGE plpgsql AS $$
DECLARE
    plan subscription_plans%ROWTYPE;
    new_id integer;
    today date := (now() AT TIME ZONE 'Asia/Novosibirsk')::date;
BEGIN
    PERFORM 1 FROM users
    WHERE user_id = p_user AND is_active FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Профиль отсутствует или заблокирован';
    END IF;

    SELECT * INTO plan FROM subscription_plans
    WHERE plan_id = p_plan AND is_active FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Тариф недоступен';
    END IF;

    UPDATE subscriptions SET status = 'expired'
    WHERE user_id = p_user AND status = 'active' AND end_date <= today;

    INSERT INTO subscriptions (user_id, plan_id, start_date, end_date, status)
    VALUES (p_user, p_plan, today, today + plan.duration_days, 'active')
    RETURNING subscription_id INTO new_id;

    IF plan.price > 0 THEN
        INSERT INTO payments (subscription_id, amount, method, status)
        VALUES (new_id, plan.price, p_method, 'success');
    END IF;
END;
$$;
