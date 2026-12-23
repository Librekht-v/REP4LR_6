# Гольф-клуб (база данных PostgreSQL)

Консольное приложение для работы с базой данных американского гольф-клуба и проката инвентаря в PostgreSQL. Программа позволяет просматривать таблицы, добавлять, обновлять и удалять записи, а также выполнять десять аналитических SQL-запросов из файла `sql/queries.sql`.

## Создание и заполнение базы данных

```bash
createdb golf_club
```

```bash
psql -d golf_club -f sql/schema.sql
```

```bash
psql -d golf_club -f sql/seed.sql
```

## Сборка

```bash
g++ src/main.cpp src/loader.cpp -lpqxx -lpq -o golf_club
```

## Запуск

```bash
./golf_club
```
