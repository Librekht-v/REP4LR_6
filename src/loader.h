#ifndef LOADER_H
#define LOADER_H

#include <map>
#include <string>

using namespace std;

//загрузка именованных запросов из sql файла
map<string, string> loadQueries(const string& path);

#endif
