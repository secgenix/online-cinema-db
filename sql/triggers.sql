-- День просмотра определяется по местному времени кинотеатра.
CREATE FUNCTION check_view_access() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    view_day date := (NEW.started_at AT TIME ZONE 'Asia/Novosibirsk')::date;
BEGIN
    PERFORM 1 FROM subscriptions s JOIN users u USING (user_id)
    WHERE s.user_id = NEW.user_id AND u.is_active
      AND s.status = 'active'
      AND s.start_date <= view_day AND view_day < s.end_date
    FOR SHARE OF s, u;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Нет доступа к просмотру на дату %', view_day
            USING ERRCODE = '23514', CONSTRAINT = 'view_access';
    END IF;

    IF NEW.watched_min > (SELECT duration_min FROM movies
                          WHERE movie_id = NEW.movie_id) THEN
        RAISE EXCEPTION 'Время просмотра больше длины фильма'
            USING ERRCODE = '23514', CONSTRAINT = 'view_duration';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER validate_view
BEFORE INSERT OR UPDATE OF user_id, movie_id, started_at, watched_min ON views
FOR EACH ROW EXECUTE FUNCTION check_view_access();

-- Вставка фильма и его жанров требует нескольких команд.
-- Проверяем итог транзакции, включая перенос и удаление последней связи.
CREATE FUNCTION require_movie_genre() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    id integer;
BEGIN
    IF TG_OP = 'INSERT' THEN
        id := NEW.movie_id;
    ELSE
        id := OLD.movie_id;
    END IF;
    PERFORM 1 FROM movies WHERE movie_id = id FOR NO KEY UPDATE;
    IF FOUND AND NOT EXISTS (SELECT 1 FROM movie_genres WHERE movie_id = id) THEN
        RAISE EXCEPTION 'У фильма % должен быть жанр', id
            USING ERRCODE = '23514', CONSTRAINT = 'movie_has_genre';
    END IF;
    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER new_movie_genre
AFTER INSERT OR UPDATE OF movie_id ON movies
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION require_movie_genre();

CREATE CONSTRAINT TRIGGER last_movie_genre
AFTER DELETE OR UPDATE OF movie_id ON movie_genres
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION require_movie_genre();
