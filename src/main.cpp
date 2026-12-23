#include <algorithm>
#include <iostream>
#include <map>
#include <string>
#include <vector>

#include "config.h"
#include "db.h"
#include "loader.h"

using namespace std;

//подсчет символов в utf-8 строке для ровного вывода кириллицы
size_t utf8Length(const string& s) {
    size_t count = 0;
    for (unsigned char c : s) {
        if ((c & 0xC0) != 0x80) {
            count++;
        }
    }
    return count;
}

//добавление пробелов справа до нужной ширины
string padRight(const string& s, size_t width) {
    size_t len = utf8Length(s);
    if (len >= width) {
        return s;
    }
    return s + string(width - len, ' ');
}

//печать горизонтальной границы таблицы
void printBorder(const vector<size_t>& widths) {
    cout << "+";
    for (size_t w : widths) {
        cout << string(w + 2, '-') << "+";
    }
    cout << "\n";
}

//красивый вывод результата запроса в виде таблицы
void printTable(const pqxx::result& res) {
    int cols = res.columns();
    if (cols == 0) {
        cout << "Операция выполнена.\n";
        return;
    }

    vector<size_t> widths(cols, 0);
    for (int c = 0; c < cols; c++) {
        widths[c] = utf8Length(res.column_name(c));
    }
    for (const auto& row : res) {
        for (int c = 0; c < cols; c++) {
            string val = row[c].is_null() ? "NULL" : row[c].c_str();
            widths[c] = max(widths[c], utf8Length(val));
        }
    }

    printBorder(widths);
    cout << "|";
    for (int c = 0; c < cols; c++) {
        cout << " " << padRight(res.column_name(c), widths[c]) << " |";
    }
    cout << "\n";
    printBorder(widths);

    for (const auto& row : res) {
        cout << "|";
        for (int c = 0; c < cols; c++) {
            string val = row[c].is_null() ? "NULL" : row[c].c_str();
            cout << " " << padRight(val, widths[c]) << " |";
        }
        cout << "\n";
    }
    printBorder(widths);
    cout << "Всего строк: " << res.size() << "\n";
}

//чтение строки с проверкой конца ввода
bool readLine(const string& prompt, string& out) {
    cout << prompt;
    if (!getline(cin, out)) {
        return false;
    }
    return true;
}

//подменю просмотра всех таблиц
void showTablesMenu(Database& db, map<string, string>& queries) {
    while (true) {
        cout << "\n--- Просмотр таблиц ---\n"
             << "1. Игроки (members)\n"
             << "2. Тренеры (coaches)\n"
             << "3. Гольф-поля (courses)\n"
             << "4. Бронирования (bookings)\n"
             << "5. Инвентарь (equipment)\n"
             << "6. Аренда инвентаря (equipment_rentals)\n"
             << "0. Назад\n";

        string choice;
        if (!readLine("Выберите таблицу: ", choice) || choice == "0") {
            return;
        }

        string key;
        if (choice == "1") key = "ViewMembers";
        else if (choice == "2") key = "ViewCoaches";
        else if (choice == "3") key = "ViewCourses";
        else if (choice == "4") key = "ViewBookings";
        else if (choice == "5") key = "ViewEquipment";
        else if (choice == "6") key = "ViewRentals";
        else {
            cout << "Неверный пункт меню.\n";
            continue;
        }

        try {
            printTable(db.runQuery(queries.at(key)));
        } catch (const pqxx::sql_error& e) {
            cout << "Ошибка SQL: " << e.what() << "\n";
        } catch (const exception& e) {
            cout << "Ошибка: " << e.what() << "\n";
        }
    }
}

//подменю добавления изменения и удаления записей
void showCrudMenu(Database& db, map<string, string>& queries) {
    while (true) {
        cout << "\n--- Операции с данными ---\n"
             << "1. Добавить игрока\n"
             << "2. Обновить гандикап игрока\n"
             << "3. Удалить игрока\n"
             << "4. Добавить бронирование\n"
             << "5. Отменить бронирование\n"
             << "6. Оформить аренду инвентаря\n"
             << "7. Вернуть инвентарь\n"
             << "0. Назад\n";

        string choice;
        if (!readLine("Выберите действие: ", choice) || choice == "0") {
            return;
        }

        try {
            if (choice == "1") {
                string name, phone, email, handicap;
                if (!readLine("ФИО: ", name)) return;
                if (!readLine("Телефон: ", phone)) return;
                if (!readLine("Email (Enter если нет): ", email)) return;
                if (!readLine("Гандикап (0..54): ", handicap)) return;
                pqxx::params p;
                p.append(name);
                p.append(phone);
                p.append(email);
                p.append(handicap);
                printTable(db.runParams(queries.at("AddMember"), p));
            } else if (choice == "2") {
                string id, handicap;
                if (!readLine("ID игрока: ", id)) return;
                if (!readLine("Новый гандикап (0..54): ", handicap)) return;
                pqxx::params p;
                p.append(handicap);
                p.append(id);
                printTable(db.runParams(queries.at("UpdateMemberHandicap"), p));
            } else if (choice == "3") {
                string id;
                if (!readLine("ID игрока для удаления: ", id)) return;
                pqxx::params p;
                p.append(id);
                printTable(db.runParams(queries.at("DeleteMember"), p));
            } else if (choice == "4") {
                string memberId, courseId, coachId, playDate, playersCount;
                if (!readLine("ID игрока: ", memberId)) return;
                if (!readLine("ID поля: ", courseId)) return;
                if (!readLine("ID тренера (Enter если без тренера): ", coachId)) return;
                if (!readLine("Дата и время (YYYY-MM-DD HH:MM): ", playDate)) return;
                if (!readLine("Число игроков (1..4): ", playersCount)) return;
                pqxx::params p;
                p.append(memberId);
                p.append(courseId);
                p.append(coachId);
                p.append(playDate);
                p.append(playersCount);
                printTable(db.runParams(queries.at("AddBooking"), p));
            } else if (choice == "5") {
                string id;
                if (!readLine("ID бронирования для отмены: ", id)) return;
                pqxx::params p;
                p.append(id);
                printTable(db.runParams(queries.at("CancelBooking"), p));
            } else if (choice == "6") {
                string memberId, equipId, rentalDate, plannedDate;
                if (!readLine("ID игрока: ", memberId)) return;
                if (!readLine("ID инвентаря: ", equipId)) return;
                if (!readLine("Дата выдачи (YYYY-MM-DD): ", rentalDate)) return;
                if (!readLine("Плановая дата возврата (YYYY-MM-DD): ", plannedDate)) return;
                pqxx::params p;
                p.append(memberId);
                p.append(equipId);
                p.append(rentalDate);
                p.append(plannedDate);
                printTable(db.runParams(queries.at("AddRental"), p));
            } else if (choice == "7") {
                string id, actualDate;
                if (!readLine("ID аренды: ", id)) return;
                if (!readLine("Фактическая дата возврата (YYYY-MM-DD): ", actualDate)) return;
                pqxx::params p;
                p.append(actualDate);
                p.append(id);
                printTable(db.runParams(queries.at("ReturnEquipment"), p));
            } else {
                cout << "Неверный пункт меню.\n";
            }
        } catch (const pqxx::sql_error& e) {
            cout << "Ошибка SQL: " << e.what() << "\n";
        } catch (const exception& e) {
            cout << "Ошибка: " << e.what() << "\n";
        }
    }
}

//выполнение одного аналитического запроса по номеру
void runAnalyticalQuery(Database& db, map<string, string>& queries, int num, const string& defaultDate) {
    try {
        if (num == 1) {
            string date = defaultDate;
            if (date.empty()) {
                if (!readLine("Дата (YYYY-MM-DD, Enter для 2026-12-25): ", date)) return;
                if (date.empty()) date = "2026-12-25";
            }
            cout << "\n[1] Расписание игр на " << date << "\n";
            pqxx::params p;
            p.append(date);
            printTable(db.runParams(queries.at("BookingsSchedule"), p));
        } else if (num == 2) {
            cout << "\n[2] Текущие и просроченные аренды инвентаря\n";
            printTable(db.runQuery(queries.at("ActiveAndOverdueRentals")));
        } else if (num == 3) {
            cout << "\n[3] Загруженность и выручка по полям\n";
            printTable(db.runQuery(queries.at("CourseLoadAndRevenue")));
        } else if (num == 4) {
            cout << "\n[4] Топ-3 тренера по числу тренировок\n";
            printTable(db.runQuery(queries.at("TopCoaches")));
        } else if (num == 5) {
            cout << "\n[5] Инвентарь дороже средней цены аренды\n";
            printTable(db.runQuery(queries.at("ExpensiveEquipment")));
        } else if (num == 6) {
            cout << "\n[6] Игроки без бронирований\n";
            printTable(db.runQuery(queries.at("MembersWithoutBookings")));
        } else if (num == 7) {
            cout << "\n[7] Тренеры без тренировок и игры без тренера\n";
            printTable(db.runQuery(queries.at("CoachesBookingsMismatch")));
        } else if (num == 8) {
            cout << "\n[8] Единый список контактов клуба\n";
            printTable(db.runQuery(queries.at("UnifiedClubContacts")));
        } else if (num == 9) {
            cout << "\n[9] Популярность инвентаря\n";
            printTable(db.runQuery(queries.at("EquipmentPopularity")));
        } else if (num == 10) {
            cout << "\n[10] Топ-2 самых активных игрока на каждом поле\n";
            printTable(db.runQuery(queries.at("TopPlayersPerCourse")));
        }
    } catch (const pqxx::sql_error& e) {
        cout << "Ошибка SQL: " << e.what() << "\n";
    } catch (const exception& e) {
        cout << "Ошибка: " << e.what() << "\n";
    }
}

//подменю аналитических sql-запросов
void showQueriesMenu(Database& db, map<string, string>& queries) {
    while (true) {
        cout << "\n--- Аналитические запросы ---\n"
             << "1. Расписание игр на выбранную дату\n"
             << "2. Текущие и просроченные аренды инвентаря\n"
             << "3. Загруженность и выручка по полям\n"
             << "4. Топ-3 тренера по числу тренировок\n"
             << "5. Инвентарь дороже средней цены аренды\n"
             << "6. Игроки без бронирований\n"
             << "7. Тренеры без тренировок и игры без тренера\n"
             << "8. Единый список контактов клуба\n"
             << "9. Популярность инвентаря\n"
             << "10. Топ-2 игрока на каждом поле\n"
             << "11. Выполнить все запросы\n"
             << "0. Назад\n";

        string choice;
        if (!readLine("Выберите запрос: ", choice) || choice == "0") {
            return;
        }

        if (choice == "11") {
            for (int i = 1; i <= 10; i++) {
                runAnalyticalQuery(db, queries, i, "2026-12-25");
            }
            continue;
        }

        int num = 0;
        try {
            num = stoi(choice);
        } catch (const exception&) {
            cout << "Введите число от 0 до 11.\n";
            continue;
        }
        if (num < 1 || num > 10) {
            cout << "Неверный пункт меню.\n";
            continue;
        }
        runAnalyticalQuery(db, queries, num, "");
    }
}

int main() {
    try {
        map<string, string> queries = loadQueries("sql/queries.sql");
        Database db(buildConnString());
        cout << "Подключение к базе данных golf_club установлено.\n";

        while (true) {
            cout << "\n=== Гольф-клуб ===\n"
                 << "1. Просмотр таблиц\n"
                 << "2. Операции с данными\n"
                 << "3. Аналитические SQL-запросы\n"
                 << "0. Выход\n";

            string choice;
            if (!readLine("Выберите раздел: ", choice) || choice == "0") {
                cout << "Выход из программы.\n";
                break;
            }

            if (choice == "1") {
                showTablesMenu(db, queries);
            } else if (choice == "2") {
                showCrudMenu(db, queries);
            } else if (choice == "3") {
                showQueriesMenu(db, queries);
            } else {
                cout << "Неверный пункт меню.\n";
            }
        }
    } catch (const exception& e) {
        cerr << "Критическая ошибка: " << e.what() << "\n";
        return 1;
    }
    return 0;
}
