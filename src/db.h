#ifndef DB_H
#define DB_H

#include <pqxx/pqxx>
#include <string>

using namespace std;

//обертка над подключением к postgresql через libpqxx
class Database {
public:
    explicit Database(const string& connStr) : conn(connStr) {}

    //выполнение обычного запроса без параметров
    pqxx::result runQuery(const string& sql) {
        pqxx::work tx(conn);
        pqxx::result res = tx.exec(sql);
        tx.commit();
        return res;
    }

    //выполнение параметризованного запроса
    pqxx::result runParams(const string& sql, const pqxx::params& params) {
        pqxx::work tx(conn);
        pqxx::result res = tx.exec(sql, params);
        tx.commit();
        return res;
    }

private:
    pqxx::connection conn;
};

#endif
