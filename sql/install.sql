-- Запуск через psql в новой базе. При любой ошибке установка откатывается.
\set ON_ERROR_STOP on
\encoding UTF8
BEGIN;
\ir schema.sql
\ir view.sql
\ir procedure.sql
\ir triggers.sql
\ir seed.sql
COMMIT;
