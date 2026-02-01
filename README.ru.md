# GitHub MCP Server

> MCP (Model Context Protocol) сервер на Kotlin для работы с GitHub API

## 🚀 Что это?

Это полнофункциональный MCP сервер, написанный на Kotlin с использованием Ktor, который позволяет Claude Desktop (и другим MCP клиентам) взаимодействовать с GitHub API. Сервер предоставляет инструменты для получения информации о ветках репозиториев.

## ✨ Возможности

- 🌿 **Список веток** - получение всех веток репозитория с информацией о коммитах и защите
- 🎯 **Дефолтная ветка** - быстрое получение названия основной ветки
- 🔐 **Поддержка токенов** - работа с GitHub Personal Access Token для избежания rate limits
- 📡 **Два режима работы**:
  - STDIO - для интеграции с MCP клиентами (Claude Desktop)
  - HTTP - для тестирования и отладки
- ⚡ **Асинхронная обработка** - эффективная работа через Kotlin Coroutines
- 🛡️ **Безопасность** - токены хранятся в переменных окружения

## 📋 Требования

- Java 24 или выше
- Gradle 8.x (включен в проект)
- GitHub Personal Access Token (опционально, но рекомендуется)

## 🔧 Установка

### 1. Установка Java (если еще не установлена)

**Через SDKMAN (рекомендуется):**
```bash
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"
sdk install java 24-open
```

**Проверка:**
```bash
java -version
```

### 2. Клонирование проекта

Проект уже находится в `/Users/germanbakunov/Desktop/githubMcp`

### 3. Получение GitHub Token

#### Для локальной разработки:

1. Перейдите на https://github.com/settings/tokens
2. Нажмите "Generate new token (classic)"
3. Выберите права:
   - `public_repo` для публичных репозиториев
   - `repo` для приватных репозиториев
4. Скопируйте токен

#### Для CI/CD (GitHub Actions):

Используйте GitHub Secrets для безопасного хранения токена:

**🚀 Быстрая настройка (3 минуты):** [`SECRETS_QUICKSTART.md`](SECRETS_QUICKSTART.md)  
**📖 Полная инструкция:** [`GITHUB_SECRETS_SETUP.md`](GITHUB_SECRETS_SETUP.md)

### 4. Настройка токена

**Локально:**
```bash
export GITHUB_TOKEN=ghp_your_token_here
```

Или создайте файл `.env`:
```bash
echo "GITHUB_TOKEN=ghp_your_token_here" > .env
source .env
```

**В CI/CD:**
1. Создайте токен: https://github.com/settings/tokens/new
2. Репозиторий → **Settings** → **Secrets and variables** → **Actions**
3. Добавьте секрет `GITHUB_API_TOKEN`
4. ✅ Workflows будут использовать токен автоматически

### 5. Сборка проекта

```bash
cd /Users/germanbakunov/Desktop/githubMcp
./gradlew build
```

## 🎮 Использование

### 🌐 Публичный доступ через Ngrok

Хотите сделать сервер доступным из интернета? Используйте Ngrok!

**⚡ Быстрый запуск:**
```bash
./start_ngrok.sh
```

Подробнее: **[QUICK_NGROK.md](QUICK_NGROK.md)** или **[NGROK_SETUP.md](NGROK_SETUP.md)**

### HTTP режим (для локального тестирования)

Запустите сервер:
```bash
./gradlew run --args="http"
```

Сервер будет доступен на `http://localhost:8080`

Протестируйте:
```bash
./test_mcp.sh
```

### Примеры curl запросов:

**Список веток:**
```bash
curl -X POST http://localhost:8080/mcp \
  -H "Content-Type: application/json" \
  -d '{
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
  }'
```

**Дефолтная ветка:**
```bash
curl -X POST http://localhost:8080/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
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

### STDIO режим (для MCP клиентов)

```bash
./gradlew run --args="stdio"
```

## 🤖 Интеграция с Claude Desktop

### Шаг 1: Соберите JAR файл

```bash
./gradlew build
```

### Шаг 2: Найдите путь к JAR

```bash
ls -la /Users/germanbakunov/Desktop/githubMcp/build/libs/
# githubMcp-1.0-SNAPSHOT.jar
```

### Шаг 3: Настройте Claude Desktop

Откройте конфигурацию Claude Desktop:
```bash
code ~/Library/Application\ Support/Claude/claude_desktop_config.json
```

Добавьте конфигурацию:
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

### Шаг 4: Перезапустите Claude Desktop

Полностью закройте и откройте Claude Desktop заново.

### Шаг 5: Используйте!

Теперь можете задавать Claude вопросы:
- "Покажи все ветки в репозитории kotlin/kotlinx.coroutines"
- "Какая дефолтная ветка в facebook/react?"
- "Сколько веток в ktorio/ktor?"
- "Есть ли защищенные ветки в torvalds/linux?"

## 📚 Документация

### Основная документация
- **README.md** - Основная документация (на английском)
- **QUICKSTART.md** - Быстрый старт
- **EXAMPLES.md** - Детальные примеры использования API
- **PROJECT_STRUCTURE.md** - Описание архитектуры проекта
- **CHEATSHEET.md** - Шпаргалка с быстрыми командами
- **VERSION.md** - История версий и планы развития

### 🌐 Ngrok документация (публичный доступ)
- **NGROK_RU.md** - 🇷🇺 Полное руководство на русском языке
- **QUICK_NGROK.md** - ⚡ Быстрый старт за 3 минуты
- **NGROK_SETUP.md** - Подробная инструкция (на английском)
- **NGROK_EXAMPLES.md** - Примеры на Python, JS, Rust и др.
- **NGROK_FAQ.md** - ❓ Часто задаваемые вопросы
- **NGROK_README.md** - Краткий обзор

## 🛠️ Технологический стек

- **Kotlin** 2.2.21 - основной язык
- **Ktor** 3.0.3 - HTTP сервер и клиент
- **Kotlinx Serialization** 1.7.3 - JSON сериализация
- **Kotlinx Coroutines** 1.9.0 - асинхронность
- **Logback** 1.5.12 - логирование
- **Gradle** - система сборки

## 📁 Структура проекта

```
githubMcp/
├── src/main/kotlin/
│   ├── Main.kt                          # Точка входа приложения
│   └── org/example/
│       ├── github/
│       │   └── GitHubClient.kt          # HTTP клиент для GitHub API
│       └── mcp/
│           ├── Models.kt                # Модели данных MCP протокола
│           └── McpServer.kt             # Основная логика MCP сервера
├── build.gradle.kts                     # Конфигурация Gradle
├── test_mcp.sh                          # Скрипт тестирования (HTTP)
├── test_stdio.sh                        # Скрипт тестирования (STDIO)
└── README.md                            # Документация
```

## 🎯 Доступные инструменты

### 1. list_branches

Получает список всех веток в репозитории.

**Параметры:**
- `owner` (string) - владелец репозитория
- `repo` (string) - название репозитория

**Возвращает:**
- Список веток с именами
- SHA коммитов
- Статус защиты веток
- Общее количество веток

### 2. get_default_branch

Получает название дефолтной ветки репозитория.

**Параметры:**
- `owner` (string) - владелец репозитория
- `repo` (string) - название репозитория

**Возвращает:**
- Название дефолтной ветки (обычно `main` или `master`)

## 🔍 Устранение проблем

### Java не найдена

```bash
# Проверьте установку
java -version

# Установите через SDKMAN
curl -s "https://get.sdkman.io" | bash
sdk install java 24-open
```

### Порт 8080 занят

```bash
# Найдите процесс
lsof -ti:8080

# Остановите его
lsof -ti:8080 | xargs kill -9
```

### GitHub API rate limit

Убедитесь, что установлен `GITHUB_TOKEN`:
```bash
echo $GITHUB_TOKEN
```

Без токена GitHub API ограничивает 60 запросов в час.  
С токеном - 5000 запросов в час.

### Ошибки сборки

```bash
# Очистка и пересборка
./gradlew clean build --refresh-dependencies
```

## 🚦 Быстрый старт за 5 минут

```bash
# 1. Установите Java (если нужно)
java -version

# 2. Установите GitHub Token
export GITHUB_TOKEN=ghp_your_token_here

# 3. Соберите проект
cd /Users/germanbakunov/Desktop/githubMcp
./gradlew build

# 4. Запустите сервер
./gradlew run --args="http"

# 5. В другом терминале - тестируйте
./test_mcp.sh
```

## 📊 Производительность

- ⚡ Асинхронная обработка запросов
- 🚀 Минимальная задержка в STDIO режиме
- 💪 Высокая пропускная способность HTTP сервера на Netty
- 🎯 Эффективная работа с GitHub API

## 🔒 Безопасность

- Токены хранятся только в переменных окружения
- Токены не логируются
- Безопасная передача через Authorization headers
- Валидация всех входных параметров

## 🤝 Вклад в проект

Приветствуются:
- 🐛 Сообщения об ошибках
- 💡 Предложения новых функций
- 🔧 Pull requests
- 📖 Улучшения документации

## 📝 Лицензия

MIT License - свободно используйте в своих проектах!

## 👨‍💻 Автор

GitHub MCP Server - Kotlin реализация Model Context Protocol для работы с GitHub API

---

**Версия:** 1.0.0  
**Дата:** 31 января 2026  
**Статус:** Stable ✅

## 🎉 Готово к использованию!

Теперь вы можете:
1. ✅ Запустить сервер локально для тестирования
2. ✅ Интегрировать с Claude Desktop
3. ✅ Получать информацию о GitHub репозиториях через MCP
4. ✅ Расширять функциональность под свои нужды

Удачи! 🚀
