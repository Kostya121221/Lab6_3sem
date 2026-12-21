#include <libpq-fe.h>
#include <algorithm>
#include <fstream>
#include <iostream>
#include <iterator>
#include <memory>
#include <sstream>
#include <string>
#include <vector>

using namespace std;

const vector<string> menu = {
    "Автомобили и владельцы",
    "История ремонта по госномеру",
    "Открытые заказы",
    "Состав и стоимость заказа",
    "Загрузка механиков",
    "Клиенты с повторными ремонтами",
    "Выручка по месяцам",
    "Услуги без заказов",
    "Закрытые заказы дороже среднего",
    "Закрыть заказ"
};

// В UTF-8 русские буквы занимают два байта, но одну позицию консоли.
size_t width(const string& s) {
    return count_if(s.begin(), s.end(), [](unsigned char ch) {
        return (ch & 0xC0) != 0x80;
    });
}

void printTable(PGresult* result) {
    int cols = PQnfields(result);
    vector<size_t> sizes(cols);
    auto cell = [&](int row, int col) -> string {
        if (row == -1) return PQfname(result, col);
        if (PQgetisnull(result, row, col)) return "-";
        return PQgetvalue(result, row, col);
    };

    for (int i = -1; i < PQntuples(result); ++i)
        for (int j = 0; j < cols; ++j)
            sizes[j] = max(sizes[j], width(cell(i, j)));

    for (int i = -1; i < PQntuples(result); ++i) {
        for (int j = 0; j < cols; ++j) {
            string value = cell(i, j);
            if (j) cout << " | ";
            cout << value << string(sizes[j] - width(value), ' ');
        }
        cout << '\n';
        if (i == -1) {
            for (int j = 0; j < cols; ++j) {
                if (j) cout << "-+-";
                cout << string(sizes[j], '-');
            }
            cout << '\n';
        }
    }
}

bool validId(const string& s) {
    return !s.empty() && s.size() <= 10 && s.find_first_not_of("0123456789") == string::npos
        && stoll(s) > 0 && stoll(s) <= 2147483647;
}

void runQuery(PGconn* db, int number) {
    ifstream file("sql/" + to_string(number) + ".sql");
    if (!file) {
        cerr << "Файл запроса не найден. Запустите программу из папки проекта.\n";
        return;
    }
    string sql((istreambuf_iterator<char>(file)), {});
    string input;
    bool parameter = number == 2 || number == 4 || number == 10;
    if (parameter) {
        cout << (number == 2 ? "Госномер (например, А123ВС54): " : "Номер заказа: ");
        if (!getline(cin, input)) return;
        if (number != 2 && !validId(input)) {
            cout << "Введите целый положительный номер заказа.\n";
            return;
        }
    }
    if (number == 10) {
        cout << "Закрыть заказ №" << input << "? (да/нет): ";
        string answer;
        if (!getline(cin, answer) || answer != "да") {
            cout << "Операция отменена.\n";
            return;
        }
    }

    // Значение для $1 передаётся отдельно от текста SQL.
    const char* values[] = {input.c_str()};
    unique_ptr<PGresult, decltype(&PQclear)> result(
        PQexecParams(db, sql.c_str(), parameter ? 1 : 0, nullptr,
                     values, nullptr, nullptr, 0), PQclear);
    if (!result || PQresultStatus(result.get()) != PGRES_TUPLES_OK) {
        cerr << "Ошибка запроса: " << PQerrorMessage(db);
    } else if (PQntuples(result.get()) == 0) {
        if (number == 10)
            cout << "Заказ не найден, уже закрыт или ещё не открыт.\n";
        else
            cout << "Нет данных.\n";
    } else {
        printTable(result.get());
    }
}

int main() {
    unique_ptr<PGconn, decltype(&PQfinish)> db(PQconnectdb("dbname=autoservice"), PQfinish);
    if (!db || PQstatus(db.get()) != CONNECTION_OK) {
        cerr << "Не удалось подключиться к autoservice.\n";
        if (db) cerr << PQerrorMessage(db.get());
        return 1;
    }
    if (PQsetClientEncoding(db.get(), "UTF8") != 0) {
        cerr << PQerrorMessage(db.get());
        return 1;
    }

    string line;
    while (true) {
        cout << "\n=== Автосервис ===\n";
        for (size_t i = 0; i < menu.size(); ++i)
            cout << (i < 9 ? " " : "") << i + 1 << ". " << menu[i] << '\n';
        cout << " 0. Выход\nВаш выбор: ";
        if (!getline(cin, line)) break;
        istringstream stream(line);
        int n;
        char extra;
        if (!(stream >> n) || stream >> extra || n < 0 || n > int(menu.size())) {
            cout << "Выберите пункт от 0 до 10.\n";
            continue;
        }
        if (n == 0) break;
        cout << "\n" << menu[n - 1] << '\n';
        runQuery(db.get(), n);
    }
}
