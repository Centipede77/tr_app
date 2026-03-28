# Finance Tracker

Flutter-додаток для обліку доходів та витрат з авторизацією, аналітикою та конвертером валют.

## Функції

- Login / Register через власний `json-server` API
- access token і захищені `/transactions` endpoints
- список транзакцій з фільтрацією: всі / доходи / витрати
- додавання, редагування, видалення транзакцій
- баланс = доходи - витрати
- аналітика витрат по категоріях
- конвертер валют
- кешування курсів валют на 1 годину через Hive

## Структура

- `lib/` — Flutter-клієнт
- `backend/` — локальний API на `json-server` + `express`

## 1. Запуск backend

Встанови Node.js, потім у терміналі:

```bash
cd backend
npm install
npm start
```

Backend запуститься на:

```text
http://localhost:3000
```

### Тестовий користувач

```text
email: demo@test.com
password: 123456
```

## 2. Запуск Flutter

У корені проєкту:

```bash
flutter pub get
flutter run -d chrome
```

Для Android емулятора:

```bash
flutter run
```

## API

### Auth
- `POST /auth/register`
- `POST /auth/login`

### Transactions
- `GET /transactions`
- `POST /transactions`
- `PUT /transactions/:id`
- `DELETE /transactions/:id`

Усі `/transactions` потребують `Authorization: Bearer <token>`.

## Кешування курсів

Курси зберігаються в Hive-box `cacheBox`.
Ключ:
- `rates_cache`

Кеш оновлюється, якщо:
- кеш відсутній
- від останнього оновлення пройшло більше 1 години

## Корисні команди

```bash
flutter clean
flutter pub get
flutter run -d chrome
```

Якщо порт 3000 зайнятий, зміни його у:
- `backend/server.js`
- `lib/core/network/api_endpoints.dart`
