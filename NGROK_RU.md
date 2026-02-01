# 🚀 Развертывание через Ngrok - Русская версия

## 📖 Что такое Ngrok?

Ngrok - это сервис, который создает безопасный туннель от вашего локального сервера к публичному интернету. Вы получаете HTTPS URL, который можно использовать откуда угодно.

## ⚡ Быстрый старт за 5 шагов

### Шаг 1: Установите Ngrok

```bash
brew install ngrok/ngrok/ngrok
```

Альтернативно скачайте с https://ngrok.com/download

### Шаг 2: Зарегистрируйтесь и получите токен

1. Зарегистрируйтесь (бесплатно): https://ngrok.com/
2. Получите токен: https://dashboard.ngrok.com/get-started/your-authtoken
3. Настройте токен:

```bash
ngrok config add-authtoken ваш_токен_здесь
```

### Шаг 3: (Опционально) Установите GitHub токен

Без токена - лимит 60 запросов/час.
С токеном - лимит 5000 запросов/час.

```bash
export GITHUB_TOKEN=ваш_github_токен
```

### Шаг 4: Запустите все одной командой

```bash
cd /Users/germanbakunov/Desktop/githubMcp
./start_ngrok.sh
```

Вы увидите что-то типа:

```
====================================
✅ ВСЕ ГОТОВО!
====================================

🌐 Публичный URL:
   https://abc-123-456-78-9.ngrok-free.app

🔧 Локальный сервер:
   http://localhost:8080

📊 Ngrok Web Interface:
   http://127.0.0.1:4040
====================================
```

### Шаг 5: Протестируйте

Скопируйте ваш Ngrok URL и запустите:

```bash
./test_ngrok.sh https://abc-123-456-78-9.ngrok-free.app
```

## 🎉 Готово!

Теперь ваш MCP сервер доступен публично через HTTPS!

## 📱 Как использовать

### Через браузер

Откройте в браузере:
```
https://ваш-url.ngrok-free.app
```

### Через curl

```bash
# Проверка здоровья сервера
curl https://ваш-url.ngrok-free.app/health

# Получить дефолтную ветку React
curl -X POST https://ваш-url.ngrok-free.app/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
      "name": "get_default_branch",
      "arguments": {
        "owner": "facebook",
        "repo": "react"
      }
    }
  }'
```

### Через Python

```python
import requests

url = "https://ваш-url.ngrok-free.app/mcp"

response = requests.post(url, json={
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
        "name": "list_branches",
        "arguments": {
            "owner": "kotlin",
            "repo": "kotlinx.coroutines"
        }
    }
})

print(response.json())
```

## 📊 Мониторинг

### Ngrok Web Interface

Откройте http://127.0.0.1:4040 для просмотра:
- Всех входящих запросов
- Времени обработки
- Полных данных запросов/ответов
- Возможности повторить запрос (replay)

### Логи сервера

```bash
# Смотреть логи в реальном времени
tail -f mcp_server.log

# Последние 50 строк
tail -n 50 mcp_server.log

# Поиск ошибок
grep ERROR mcp_server.log
```

## 🛑 Остановка

Нажмите `Ctrl+C` в терминале где запущен `start_ngrok.sh`

Это автоматически остановит:
- MCP сервер
- Ngrok туннель

## 🐛 Решение проблем

### "Java not found"

Установите Java через SDKMAN:

```bash
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"
sdk install java 24-open
```

Проверьте:
```bash
java -version
```

### "ngrok not found"

```bash
# Через Homebrew
brew install ngrok/ngrok/ngrok

# Проверка
ngrok version
```

### "authtoken not configured"

```bash
ngrok config add-authtoken ваш_токен_здесь
```

### "Порт 8080 занят"

```bash
# Найти процесс
lsof -ti:8080

# Остановить процесс
lsof -ti:8080 | xargs kill -9
```

### "Rate limit exceeded" от GitHub

```bash
# Проверьте наличие токена
echo $GITHUB_TOKEN

# Если пусто - установите
export GITHUB_TOKEN=ваш_github_токен
```

## 💡 Полезные команды

### Ручной запуск по отдельности

Если хотите контролировать процесс:

**Терминал 1 - MCP сервер:**
```bash
export GITHUB_TOKEN=ваш_токен
./gradlew run --args="http"
```

**Терминал 2 - Ngrok:**
```bash
ngrok http 8080
```

### Ngrok с аутентификацией

```bash
ngrok http 8080 --basic-auth="username:password"
```

### Ngrok в другом регионе

```bash
ngrok http 8080 --region=eu  # Европа
ngrok http 8080 --region=us  # США
ngrok http 8080 --region=ap  # Азия
```

### Статический домен (платная версия)

```bash
ngrok http 8080 --domain=myapp.ngrok.io
```

## 📚 Дополнительная документация

| Файл | Описание |
|------|----------|
| **QUICK_NGROK.md** | Быстрая инструкция на английском |
| **NGROK_SETUP.md** | Подробное руководство |
| **NGROK_EXAMPLES.md** | Примеры на Python, JS, Rust и др. |
| **NGROK_README.md** | Краткий обзор |
| **CHEATSHEET.md** | Шпаргалка с командами |

## 🌟 Возможности

### Бесплатный план Ngrok включает:

✅ HTTPS туннель
✅ 1 активный туннель одновременно
✅ До 40 соединений/минуту
✅ Случайный поддомен (меняется при перезапуске)

### Платный план ($8-10/мес):

✅ Постоянный поддомен (myapp.ngrok.io)
✅ Больше туннелей одновременно
✅ Выше лимиты соединений
✅ IP whitelist
✅ Без страницы предупреждения

## 🔒 Безопасность

### Важно знать:

⚠️ Ваш сервер будет доступен из интернета
⚠️ Рекомендуется базовая аутентификация для продакшн
⚠️ GitHub токен используйте с минимальными правами

### Рекомендации:

1. Используйте базовую аутентификацию:
```bash
ngrok http 8080 --basic-auth="admin:secure_password"
```

2. Следите за логами:
```bash
tail -f mcp_server.log
```

3. Используйте GitHub токен только с `public_repo` правами

4. Не храните чувствительные данные в логах

## 🎯 Примеры использования

### 1. Тестирование с коллегами

Поделитесь URL с командой для совместного тестирования:
```
https://your-url.ngrok-free.app
```

### 2. Демонстрация клиенту

Покажите работающий API без деплоя на сервер.

### 3. Webhook разработка

Получайте webhooks от GitHub, Slack и др. на локальную машину.

### 4. Мобильная разработка

Тестируйте API с реального мобильного устройства.

### 5. CI/CD интеграция

Запускайте временный сервер для автоматических тестов.

## 📞 Поддержка

### Документация Ngrok:
https://ngrok.com/docs

### MCP Protocol:
https://modelcontextprotocol.io

### GitHub API:
https://docs.github.com/en/rest

### Вопросы по проекту:
Смотрите README.md или README.ru.md

## ✅ Чек-лист

Перед первым запуском убедитесь:

- [ ] Java 24 установлена (`java -version`)
- [ ] Ngrok установлен (`ngrok version`)
- [ ] Ngrok токен настроен (`ngrok config check`)
- [ ] (Опционально) GitHub токен установлен (`echo $GITHUB_TOKEN`)
- [ ] Порт 8080 свободен (`lsof -i:8080`)

Все готово? Запускайте:
```bash
./start_ngrok.sh
```

## 🎉 Успехов!

Теперь ваш MCP сервер доступен из любой точки мира через безопасное HTTPS соединение!

---

**Версия:** 1.0.0  
**Дата:** 1 февраля 2026  
**Автор:** GitHub MCP Server Team
