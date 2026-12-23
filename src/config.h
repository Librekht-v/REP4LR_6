#ifndef CONFIG_H
#define CONFIG_H

#include <cstdlib>
#include <string>

using namespace std;

//сбор строки подключения из переменных окружения или значений по умолчанию
inline string buildConnString() {
    const char* host = getenv("PGHOST");
    const char* port = getenv("PGPORT");
    const char* dbname = getenv("PGDATABASE");
    const char* user = getenv("PGUSER");
    const char* password = getenv("PGPASSWORD");

    string conn = "host=";
    conn += host ? host : "localhost";
    conn += " port=";
    conn += port ? port : "5432";
    conn += " dbname=";
    conn += dbname ? dbname : "golf_club";
    if (user && user[0] != '\0') {
        conn += " user=";
        conn += user;
    }
    if (password && password[0] != '\0') {
        conn += " password=";
        conn += password;
    }
    return conn;
}

#endif
