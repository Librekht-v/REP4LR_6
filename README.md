# Гольф-клуб (база данных PostgreSQL)

Консольное приложение для работы с базой данных гольф-клуба и проката инвентаря в PostgreSQL. Программа позволяет просматривать таблицы, выполнять операции добавления, обновления и удаления записей, а также запускать десять аналитических SQL-запросов из файла `sql/queries.sql`.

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
g++ -std=c++20 -Wall -Wextra src/main.cpp src/loader.cpp -I/opt/homebrew/opt/libpqxx/include -L/opt/homebrew/opt/libpqxx/lib -lpqxx -o golf_club
```

## Запуск

```bash
./golf_club
```
