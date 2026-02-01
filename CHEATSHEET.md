# GitHub MCP Server - Шпаргалка

## Быстрые команды

### Сборка
```bash
./gradlew build
```

### 🌐 Запуск с Ngrok (публичный доступ)
```bash
# Установка Ngrok
brew install ngrok/ngrok/ngrok

# Настройка токена (один раз)
ngrok config add-authtoken YOUR_TOKEN

# Запуск всего одной командой
./start_ngrok.sh

# Тестирование через Ngrok
./test_ngrok.sh https://your-ngrok-url.ngrok-free.app
```

### Запуск (HTTP режим для локального тестирования)
```bash
./gradlew run --args="http"
# Сервер будет на http://localhost:8080
```

### Запуск (STDIO режим для MCP клиентов)
```bash
export GITHUB_TOKEN=your_token_here
./gradlew run --args="stdio"
```

### Тестирование
```bash
# HTTP режим (локально)
./test_mcp.sh

# STDIO режим
./test_stdio.sh

# Ngrok режим (публично)
./test_ngrok.sh https://your-ngrok-url.ngrok-free.app
```

## Быстрые запросы (curl)

### Список веток
```bash
curl -X POST http://localhost:8080/mcp -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"list_branches","arguments":{"owner":"kotlin","repo":"kotlinx.coroutines"}}}'
```

### Дефолтная ветка
```bash
curl -X POST http://localhost:8080/mcp -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"get_default_branch","arguments":{"owner":"facebook","repo":"react"}}}'
```

### Инициализация
```bash
curl -X POST http://localhost:8080/mcp -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","id":1,"method":"initialize"}'
```

### Список инструментов
```bash
curl -X POST http://localhost:8080/mcp -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

## Конфигурация Claude Desktop

1. Соберите проект:
```bash
./gradlew build
```

2. Скопируйте путь к JAR:
```bash
pwd
# /Users/germanbakunov/Desktop/githubMcp
ls build/libs/
# githubMcp-1.0-SNAPSHOT.jar
```

3. Добавьте в `~/Library/Application Support/Claude/claude_desktop_config.json`:
```json
{
  "mcpServers": {
    "github": {
      "command": "java",
      "args": [
        "-jar",
        "/Users/germanbakunov/Desktop/githubMcp/build/libs/githubMcp-1.0-SNAPSHOT.jar",
        "stdio"
      ],
      "env": {
        "GITHUB_TOKEN": "ghp_your_token_here"
      }
    }
  }
}
```

4. Перезапустите Claude Desktop

## GitHub Token

### Создание токена
1. https://github.com/settings/tokens
2. Generate new token (classic)
3. Выберите `public_repo` или `repo`
4. Скопируйте токен

### Использование
```bash
export GITHUB_TOKEN=ghp_your_token_here
```

Или создайте `.env`:
```bash
echo "GITHUB_TOKEN=ghp_your_token_here" > .env
source .env
```

## Структура JSON-RPC запроса

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "METHOD_NAME",
  "params": {
    "name": "TOOL_NAME",
    "arguments": {
      "arg1": "value1",
      "arg2": "value2"
    }
  }
}
```

## Доступные методы

| Метод | Описание |
|-------|----------|
| `initialize` | Инициализация MCP сервера |
| `tools/list` | Получить список доступных инструментов |
| `tools/call` | Вызвать инструмент |
| `ping` | Проверка работоспособности |

## Доступные инструменты

| Инструмент | Параметры | Описание |
|------------|-----------|----------|
| `list_branches` | `owner`, `repo` | Список всех веток репозитория |
| `get_default_branch` | `owner`, `repo` | Название дефолтной ветки |

## Устранение проблем

### Java не найдена
```bash
# Проверка
java -version

# Установка через SDKMAN
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"
sdk install java 24-open
```

### Порт 8080 занят
```bash
# Найти процесс
lsof -ti:8080

# Убить процесс
lsof -ti:8080 | xargs kill -9
```

### Rate limit GitHub API
```bash
# Проверить наличие токена
echo $GITHUB_TOKEN

# Установить токен
export GITHUB_TOKEN=your_token_here
```

### Ошибки сборки
```bash
# Очистка и пересборка
./gradlew clean build --refresh-dependencies
```

## Ngrok команды

### Установка и настройка
```bash
# Установка
brew install ngrok/ngrok/ngrok

# Настройка токена
ngrok config add-authtoken YOUR_TOKEN

# Проверка версии
ngrok version
```

### Запуск туннеля
```bash
# Базовый туннель
ngrok http 8080

# С базовой аутентификацией
ngrok http 8080 --basic-auth="username:password"

# Статический поддомен (платная версия)
ngrok http 8080 --domain=myapp.ngrok.io

# Выбор региона
ngrok http 8080 --region=eu  # eu, us, ap, au, sa, jp, in
```

### Мониторинг
```bash
# Ngrok Web Interface
open http://127.0.0.1:4040

# Логи сервера
tail -f mcp_server.log
```

### Примеры запросов к Ngrok URL
```bash
# Health check
curl https://your-url.ngrok-free.app/health

# Initialize MCP
curl -X POST https://your-url.ngrok-free.app/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'

# List branches
curl -X POST https://your-url.ngrok-free.app/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"list_branches","arguments":{"owner":"kotlin","repo":"kotlinx.coroutines"}}}'
```

## Полезные ссылки

- **Документация:** `README.md`, `README.ru.md`
- **Быстрый старт:** `QUICKSTART.md`
- **Ngrok за 3 минуты:** `QUICK_NGROK.md` ⚡
- **Ngrok подробно:** `NGROK_SETUP.md`
- **Примеры с Ngrok:** `NGROK_EXAMPLES.md`
- **Примеры:** `EXAMPLES.md`
- **Структура:** `PROJECT_STRUCTURE.md`

## Вопросы через Claude Desktop

После настройки можете спрашивать:
- "Покажи все ветки в kotlin/kotlinx.coroutines"
- "Какая дефолтная ветка в facebook/react?"
- "Сколько веток в ktorio/ktor?"
- "Есть ли защищенные ветки в torvalds/linux?"

## Файлы проекта

```
githubMcp/
├── src/main/kotlin/
│   ├── Main.kt              # Точка входа
│   ├── org/example/
│   │   ├── github/
│   │   │   └── GitHubClient.kt    # GitHub API клиент
│   │   └── mcp/
│   │       ├── Models.kt          # MCP модели
│   │       └── McpServer.kt       # MCP сервер
├── build.gradle.kts         # Gradle конфигурация
├── test_mcp.sh             # Тест HTTP режима
├── test_stdio.sh           # Тест STDIO режима
└── README.md               # Полная документация
```

## Режимы работы

### STDIO (для MCP клиентов)
- Ввод/вывод через stdin/stdout
- Стандартный режим для Claude Desktop
- Запуск: `./gradlew run --args="stdio"`

### HTTP (для тестирования)
- REST API на порту 8080
- Удобно для отладки с curl/Postman
- Запуск: `./gradlew run --args="http"`

## Производительность

- Асинхронная обработка через Kotlin Coroutines
- Минимальная задержка в STDIO режиме
- HTTP сервер на Netty для высокой производительности
- Эффективная работа с GitHub API

## Следующие шаги

1. ✅ Склонировать/скачать проект
2. ✅ Установить Java 24
3. ✅ Получить GitHub Token
4. ✅ Собрать проект: `./gradlew build`
5. ✅ Протестировать: `./gradlew run --args="http"` + `./test_mcp.sh`
6. ✅ Настроить Claude Desktop (см. выше)
7. ✅ Использовать!

---

**Готово к работе!** 🚀
