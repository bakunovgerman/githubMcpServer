# GitHub MCP Server

MCP (Model Context Protocol) сервер на Kotlin для работы с GitHub API. Позволяет получать информацию о ветках репозиториев через стандартный MCP протокол.

## Возможности

- ✅ Получение списка всех веток репозитория
- ✅ Получение информации о дефолтной ветке
- ✅ Поддержка GitHub API токенов для избежания rate limits
- ✅ Работа через STDIO (стандарт MCP)
- ✅ HTTP режим для тестирования

## Требования

- Java 24 или выше
- Gradle 8.x
- GitHub Personal Access Token (опционально, но рекомендуется)

## Установка

1. Клонируйте репозиторий:
```bash
git clone <your-repo-url>
cd githubMcp
```

2. Установите зависимости:
```bash
./gradlew build
```

## Настройка GitHub Token

Для избежания rate limits GitHub API рекомендуется использовать Personal Access Token:

### Для локальной разработки:

1. Перейдите в GitHub Settings → Developer settings → Personal access tokens
2. Создайте новый token с правами `public_repo` (для публичных репозиториев) или `repo` (для приватных)
3. Экспортируйте токен:

```bash
export GITHUB_TOKEN=your_token_here
```

### Для CI/CD (GitHub Actions):

Используйте GitHub Secrets для безопасного хранения токена:

**🚀 Быстрая настройка (3 минуты):** [`SECRETS_QUICKSTART.md`](SECRETS_QUICKSTART.md)  
**📖 Полная инструкция:** [`GITHUB_SECRETS_SETUP.md`](GITHUB_SECRETS_SETUP.md)

Краткая инструкция:
1. Создайте токен: https://github.com/settings/tokens/new
2. В вашем репозитории: **Settings** → **Secrets and variables** → **Actions**
3. Добавьте секрет `GITHUB_API_TOKEN` с вашим токеном
4. ✅ Готово! Workflows будут использовать токен автоматически

## Запуск

### STDIO режим (для использования с MCP клиентами)

```bash
./gradlew run --args="stdio"
```

### HTTP режим (для тестирования)

```bash
./gradlew run --args="http"
```

Сервер будет доступен на `http://localhost:8080`

## Использование

### Доступные инструменты

#### 1. list_branches

Получает список всех веток в репозитории.

**Параметры:**
- `owner` (string) - владелец репозитория
- `repo` (string) - название репозитория

**Пример запроса:**
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/call",
  "params": {
    "name": "list_branches",
    "arguments": {
      "owner": "torvalds",
      "repo": "linux"
    }
  }
}
```

#### 2. get_default_branch

Получает название дефолтной ветки репозитория.

**Параметры:**
- `owner` (string) - владелец репозитория
- `repo` (string) - название репозитория

**Пример запроса:**
```json
{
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
}
```

### Тестирование через HTTP

После запуска в HTTP режиме можно использовать curl:

```bash
# Инициализация
curl -X POST http://localhost:8080/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "initialize"
  }'

# Получить список инструментов
curl -X POST http://localhost:8080/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/list"
  }'

# Получить список веток
curl -X POST http://localhost:8080/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 3,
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

### Использование с Claude Desktop (или другими MCP клиентами)

Добавьте в конфигурацию MCP клиента:

```json
{
  "mcpServers": {
    "github": {
      "command": "java",
      "args": [
        "-jar",
        "/path/to/githubMcp/build/libs/githubMcp-1.0-SNAPSHOT.jar",
        "stdio"
      ],
      "env": {
        "GITHUB_TOKEN": "your_token_here"
      }
    }
  }
}
```

## Архитектура

Проект состоит из следующих компонентов:

- **Models.kt** - модели данных для JSON-RPC и MCP протокола
- **McpServer.kt** - основная логика MCP сервера
- **GitHubClient.kt** - клиент для работы с GitHub API
- **Main.kt** - точка входа с поддержкой STDIO и HTTP режимов

## Разработка

### Сборка проекта

```bash
./gradlew build
```

### Создание JAR файла

```bash
./gradlew shadowJar
```

JAR файл будет находиться в `build/libs/`

### Запуск тестов

```bash
./gradlew test
```

## Технологический стек

- **Kotlin 2.2.21**
- **Ktor 3.0.3** - HTTP сервер и клиент
- **Kotlinx Serialization** - сериализация JSON
- **Logback** - логирование
- **Gradle** - система сборки

## Лицензия

MIT

## Автор

GitHub MCP Server - Kotlin реализация Model Context Protocol для работы с GitHub API
