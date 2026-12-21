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
    "Просмотр справочников автомобилей, владельцев, механиков и услуг",
    "История ремонта по госномеру",
    "Открытые заказы",
    "Состав и стоимость заказа",
    "Загрузка механиков",
    "Регистрация клиента и автомобиля",
    "Выручка по месяцам",
    "Создание заказа",
    "Добавление услуги в существующий заказ",
    "Закрытие заказа"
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

// Порядок ввода соответствует параметрам $1, $2, ... в SQL-файле.
bool readInputs(int number, vector<string>& inputs) {
    vector<string> prompts;
    switch (number) {
        case 2: prompts = {"Госномер (например, А123ВС54)"}; break;
        case 4:
        case 10: prompts = {"Номер заказа"}; break;
        case 6: prompts = {"Имя и фамилия", "Телефон", "Госномер", "Модель автомобиля"}; break;
        case 8: prompts = {"Номер автомобиля", "Номер механика", "Номер услуги", "Количество"}; break;
        case 9: prompts = {"Номер заказа", "Номер услуги", "Количество"}; break;
        default: return true;
    }

    for (const string& prompt : prompts) {
        cout << prompt << ": ";
        string value;
        if (!getline(cin, value)) return false;
        size_t first = value.find_first_not_of(" \t\r");
        if (first == string::npos) {
            cout << "Поле не может быть пустым.\n";
            return false;
        }
        value = value.substr(first, value.find_last_not_of(" \t\r") - first + 1);
        if (number != 2 && number != 6 && !validId(value)) {
            cout << "Введите целое положительное число.\n";
            return false;
        }
        inputs.push_back(value);
    }
    if (number == 10) {
        cout << "Закрыть заказ №" << inputs[0] << "? (да/нет): ";
        string answer;
        if (!getline(cin, answer) || answer != "да") {
            cout << "Операция отменена.\n";
            return false;
        }
    }
    return true;
}

void runQuery(PGconn* db, int number) {
    ifstream file("sql/" + to_string(number) + ".sql");
    if (!file) {
        cerr << "Файл запроса не найден. Запустите программу из папки проекта.\n";
        return;
    }
    string sql((istreambuf_iterator<char>(file)), {});
    vector<string> inputs;
    if (!readInputs(number, inputs)) return;

    // Указатели берём после заполнения inputs, чтобы строки не перемещались.
    vector<const char*> values;
    for (const string& input : inputs) values.push_back(input.c_str());
    unique_ptr<PGresult, decltype(&PQclear)> result(
        PQexecParams(db, sql.c_str(), static_cast<int>(values.size()), nullptr,
                     values.data(), nullptr, nullptr, 0), PQclear);
    if (!result || PQresultStatus(result.get()) != PGRES_TUPLES_OK) {
        const char* state = result ? PQresultErrorField(result.get(), PG_DIAG_SQLSTATE) : nullptr;
        if (number == 6 && state && string(state) == "23505")
            cout << "Автомобиль с таким госномером уже зарегистрирован.\n";
        else if (number == 9 && state && string(state) == "22003")
            cout << "Слишком большое суммарное количество услуг.\n";
        else
            cerr << "Ошибка запроса: " << PQerrorMessage(db);
    } else if (PQntuples(result.get()) == 0) {
        switch (number) {
            case 6: cout << "Проверьте имя владельца и телефон. Клиент с таким телефоном уже есть.\n"; break;
            case 8: cout << "Автомобиль, механик или услуга не найдены.\n"; break;
            case 9: cout << "Не найден открытый заказ или указанная услуга.\n"; break;
            case 10: cout << "Заказ не найден, уже закрыт или ещё не открыт.\n"; break;
            default: cout << "Нет данных.\n";
        }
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
