-- PostgreSQL. Установка в пустую базу, схема public.
CREATE TABLE countries (
    country_id smallint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(100) NOT NULL UNIQUE,
    iso_code char(2) NOT NULL UNIQUE CHECK (iso_code ~ '^[A-Z]{2}$')
);

CREATE TABLE genres (
    genre_id smallint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(50) NOT NULL UNIQUE
);

CREATE TABLE persons (
    person_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name varchar(150) NOT NULL,
    birth_date date,
    country_id smallint REFERENCES countries
);

CREATE TABLE movies (
    movie_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title varchar(200) NOT NULL,
    original_title varchar(200),
    release_year smallint NOT NULL CHECK (release_year >= 1895),
    duration_min smallint NOT NULL CHECK (duration_min > 0),
    age_rating varchar(3) NOT NULL CHECK (age_rating IN ('0+', '6+', '12+', '16+', '18+')),
    description text,
    country_id smallint NOT NULL REFERENCES countries,
    added_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE movie_genres (
    movie_id integer REFERENCES movies ON DELETE CASCADE,
    genre_id smallint REFERENCES genres,
    PRIMARY KEY (movie_id, genre_id)
);

CREATE TABLE movie_persons (
    movie_id integer REFERENCES movies ON DELETE CASCADE,
    person_id integer REFERENCES persons,
    role varchar(10) CHECK (role IN ('actor', 'director', 'writer', 'producer')),
    character_name varchar(100),
    PRIMARY KEY (movie_id, person_id, role),
    CHECK (role = 'actor' OR character_name IS NULL)
);

CREATE INDEX movies_year_idx ON movies (release_year);
CREATE INDEX movie_genres_genre_idx ON movie_genres (genre_id, movie_id);
CREATE INDEX movie_persons_person_idx ON movie_persons (person_id, movie_id);

CREATE TABLE users (
    user_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email varchar(255) NOT NULL UNIQUE,
    password_hash varchar(255) NOT NULL,
    display_name varchar(100) NOT NULL,
    birth_date date NOT NULL,
    registered_at timestamptz NOT NULL DEFAULT now(),
    is_active boolean NOT NULL DEFAULT true
);

CREATE TABLE subscription_plans (
    plan_id smallint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(50) NOT NULL UNIQUE,
    price numeric(8,2) NOT NULL CHECK (price >= 0),
    duration_days smallint NOT NULL CHECK (duration_days > 0),
    max_quality varchar(3) NOT NULL CHECK (max_quality IN ('SD', 'HD', 'FHD', '4K')),
    max_devices smallint NOT NULL CHECK (max_devices > 0),
    is_active boolean NOT NULL DEFAULT true
);

CREATE TABLE subscriptions (
    subscription_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id integer NOT NULL REFERENCES users,
    plan_id smallint NOT NULL REFERENCES subscription_plans,
    start_date date NOT NULL,
    end_date date NOT NULL,
    status varchar(10) NOT NULL CHECK (status IN ('active', 'expired', 'cancelled')),
    auto_renew boolean NOT NULL DEFAULT true,
    CHECK (end_date > start_date)
);

-- Статус active может иметь только одна подписка зрителя, в том числе
-- при одновременной попытке оформления из двух сеансов.
CREATE UNIQUE INDEX one_active_subscription ON subscriptions (user_id)
    WHERE status = 'active';
CREATE INDEX subscriptions_plan_idx ON subscriptions (plan_id);

CREATE TABLE payments (
    payment_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    subscription_id integer NOT NULL REFERENCES subscriptions,
    amount numeric(8,2) NOT NULL CHECK (amount > 0),
    paid_at timestamptz NOT NULL DEFAULT now(),
    method varchar(10) NOT NULL CHECK (method IN ('card', 'sbp', 'wallet')),
    status varchar(10) NOT NULL CHECK (status IN ('success', 'failed', 'refunded'))
);

CREATE INDEX payments_subscription_idx ON payments (subscription_id, paid_at);

CREATE TABLE views (
    view_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id integer NOT NULL REFERENCES users,
    movie_id integer NOT NULL REFERENCES movies,
    started_at timestamptz NOT NULL DEFAULT now(),
    watched_min smallint NOT NULL DEFAULT 0 CHECK (watched_min >= 0),
    device_type varchar(10) NOT NULL CHECK (device_type IN ('web', 'mobile', 'tablet', 'tv'))
);

CREATE INDEX views_user_time_idx ON views (user_id, started_at DESC);
CREATE INDEX views_movie_idx ON views (movie_id);

CREATE TABLE reviews (
    review_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id integer NOT NULL REFERENCES users,
    movie_id integer NOT NULL REFERENCES movies,
    rating smallint NOT NULL CHECK (rating BETWEEN 1 AND 10),
    comment text,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (user_id, movie_id)
);

CREATE INDEX reviews_movie_idx ON reviews (movie_id);
