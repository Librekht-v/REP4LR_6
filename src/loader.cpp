#include "loader.h"

#include <fstream>
#include <stdexcept>

using namespace std;

//удаление пробелов по краям строки
string trimSpaces(const string& s) {
    size_t start = s.find_first_not_of(" \t\r\n");
    if (start == string::npos) {
        return "";
    }
    size_t end = s.find_last_not_of(" \t\r\n");
    return s.substr(start, end - start + 1);
}

//разбор файла queries.sql по меткам -- name:
map<string, string> loadQueries(const string& path) {
    ifstream file(path);
    if (!file.is_open()) {
        throw runtime_error("Не удалось открыть файл запросов: " + path);
    }

    map<string, string> queries;
    string currentName;
    string currentSql;
    string line;
    const string marker = "-- name:";

    while (getline(file, line)) {
        string trimmed = trimSpaces(line);
        if (trimmed.rfind(marker, 0) == 0) {
            if (!currentName.empty()) {
                queries[currentName] = trimSpaces(currentSql);
            }
            currentName = trimSpaces(trimmed.substr(marker.size()));
            currentSql.clear();
            continue;
        }
        //пропускаем обычные комментарии и пустые строки
        if (trimmed.empty() || trimmed.rfind("--", 0) == 0) {
            continue;
        }
        currentSql += line + "\n";
    }

    if (!currentName.empty()) {
        queries[currentName] = trimSpaces(currentSql);
    }
    return queries;
}
