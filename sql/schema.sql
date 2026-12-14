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
