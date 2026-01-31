# Структура проекта GitHub MCP Server

## Обзор

Этот проект реализует MCP (Model Context Protocol) сервер на Kotlin для работы с GitHub API. Сервер предоставляет инструменты для получения информации о ветках репозиториев через стандартизированный протокол MCP.

## Структура файлов

```
githubMcp/
├── src/
│   └── main/
│       ├── kotlin/
│       │   └── org/example/
│       │       ├── Main.kt                    # Точка входа приложения
│       │       ├── github/
│       │       │   └── GitHubClient.kt        # HTTP клиент для GitHub API
│       │       └── mcp/
│       │           ├── Models.kt              # Модели данных MCP протокола
│       │           └── McpServer.kt           # Основная логика MCP сервера
│       └── resources/
│           └── logback.xml                    # Конфигурация логирования
│
├── gradle/                                    # Gradle wrapper файлы
│   └── wrapper/
│       ├── gradle-wrapper.jar
│       └── gradle-wrapper.properties
│
├── build.gradle.kts                           # Конфигурация сборки проекта
├── settings.gradle.kts                        # Настройки Gradle проекта
├── gradle.properties                          # Свойства Gradle
├── gradlew                                    # Gradle wrapper (Unix)
├── gradlew.bat                                # Gradle wrapper (Windows)
│
├── README.md                                  # Основная документация
├── QUICKSTART.md                              # Руководство по быстрому старту
├── EXAMPLES.md                                # Примеры использования API
├── PROJECT_STRUCTURE.md                       # Этот файл
│
├── claude_desktop_config.json                 # Пример конфигурации для Claude Desktop
├── test_mcp.sh                                # Скрипт тестирования (HTTP режим)
├── test_stdio.sh                              # Скрипт тестирования (STDIO режим)
│
└── .gitignore                                 # Игнорируемые Git файлы
```

## Описание ключевых файлов

### Основной код

#### `Main.kt`
Точка входа приложения. Содержит:
- Логику запуска в STDIO режиме (для MCP клиентов)
- Логику запуска в HTTP режиме (для тестирования)
- Обработку аргументов командной строки
- Настройку Ktor сервера

**Режимы работы:**
- `stdio` - стандартный режим для MCP протокола (ввод/вывод через stdin/stdout)
- `http` - HTTP сервер на порту 8080 для тестирования

#### `github/GitHubClient.kt`
HTTP клиент для взаимодействия с GitHub API:
- `getBranches(owner, repo)` - получение списка всех веток
- `getDefaultBranch(owner, repo)` - получение имени дефолтной ветки
- Поддержка GitHub Personal Access Token для избежания rate limits
- Обработка ошибок GitHub API

**Используемые API endpoints:**
- `GET /repos/{owner}/{repo}/branches` - список веток
- `GET /repos/{owner}/{repo}` - информация о репозитории

#### `mcp/Models.kt`
Модели данных для JSON-RPC и MCP протокола:
- `JsonRpcRequest` - запрос в формате JSON-RPC 2.0
- `JsonRpcResponse` - ответ в формате JSON-RPC 2.0
- `JsonRpcError` - структура ошибки
- `InitializeResult` - результат инициализации MCP сервера
- `Tool` - описание инструмента (tool)
- `CallToolResult` - результат выполнения инструмента

#### `mcp/McpServer.kt`
Основная логика MCP сервера:
- Обработка JSON-RPC запросов
- Реализация MCP методов:
  - `initialize` - инициализация протокола
  - `tools/list` - список доступных инструментов
  - `tools/call` - вызов инструмента
  - `ping` - проверка работоспособности
- Два инструмента:
  - `list_branches` - список веток репозитория
  - `get_default_branch` - дефолтная ветка

### Конфигурация

#### `build.gradle.kts`
Конфигурация сборки Gradle:
- Зависимости проекта:
  - Ktor Server & Client
  - Kotlinx Serialization
  - Logback для логирования
- Настройки компиляции Kotlin
- Конфигурация application plugin

**Версии зависимостей:**
- Kotlin: 2.2.21
- Ktor: 3.0.3
- Kotlinx Serialization: 1.7.3

#### `logback.xml`
Конфигурация логирования:
- Вывод логов в stderr (для совместимости с STDIO режимом)
- Уровень логирования: INFO для большинства компонентов
- DEBUG для org.example пакета

### Документация

#### `README.md`
Полная документация проекта:
- Описание возможностей
- Требования к системе
- Инструкции по установке
- Примеры использования
- Настройка GitHub Token
- Интеграция с Claude Desktop

#### `QUICKSTART.md`
Краткое руководство для быстрого старта:
- Проверка Java
- Настройка окружения
- Быстрая сборка и запуск
- Базовое тестирование
- Устранение проблем

#### `EXAMPLES.md`
Детальные примеры использования:
- Все доступные JSON-RPC методы
- Примеры запросов и ответов
- Использование с curl
- Интеграция с Python, Node.js, Kotlin
- Обработка ошибок

#### `PROJECT_STRUCTURE.md`
Этот файл - описание структуры проекта

### Тестирование

#### `test_mcp.sh`
Скрипт для тестирования HTTP режима:
- Проверка работоспособности сервера
- Тестирование всех методов
- Использование curl и jq
- Примеры с реальными репозиториями

#### `test_stdio.sh`
Скрипт для тестирования STDIO режима:
- Подача тестовых запросов через stdin
- Проверка работы в режиме MCP клиента
- Автоматизированное тестирование

#### `claude_desktop_config.json`
Пример конфигурации для Claude Desktop:
- Путь к JAR файлу
- Настройка GITHUB_TOKEN
- Готовая конфигурация для копирования

## Зависимости

### Runtime зависимости

1. **Ktor Server** - HTTP сервер
   - `ktor-server-core`
   - `ktor-server-netty`
   - `ktor-server-content-negotiation`

2. **Ktor Client** - HTTP клиент для GitHub API
   - `ktor-client-core`
   - `ktor-client-cio`
   - `ktor-client-content-negotiation`
   - `ktor-client-logging`

3. **Kotlinx Serialization** - JSON сериализация
   - `kotlinx-serialization-json`
   - `ktor-serialization-kotlinx-json`

4. **Kotlinx Coroutines** - асинхронность
   - `kotlinx-coroutines-core`

5. **Logback** - логирование
   - `logback-classic`

### Build зависимости

- Kotlin JVM plugin
- Kotlin Serialization plugin
- Application plugin (для создания runnable JAR)

## Архитектурные решения

### 1. Модульность
Код разделен на логические модули:
- `github` - работа с GitHub API
- `mcp` - реализация MCP протокола
- `Main` - точка входа и интеграция

### 2. Асинхронность
Все операции с GitHub API выполняются асинхронно через Kotlin Coroutines:
- Не блокируют главный поток
- Эффективное использование ресурсов
- Поддержка concurrent запросов

### 3. Обработка ошибок
Многоуровневая обработка ошибок:
- GitHub API ошибки (404, 403, и т.д.)
- JSON-RPC ошибки (неверный метод, параметры)
- Внутренние ошибки сервера

### 4. Конфигурируемость
- GitHub token через переменные окружения
- Выбор режима работы (STDIO/HTTP)
- Настраиваемое логирование

### 5. Тестируемость
- HTTP режим для простого тестирования
- Скрипты для автоматизированного тестирования
- Примеры интеграции с разными языками

## Расширение функциональности

### Добавление нового инструмента

1. Добавьте метод в `GitHubClient.kt`:
```kotlin
suspend fun getCommits(owner: String, repo: String): List<Commit> {
    // реализация
}
```

2. Добавьте handler в `McpServer.kt`:
```kotlin
private suspend fun handleGetCommits(arguments: JsonObject): CallToolResult {
    // реализация
}
```

3. Зарегистрируйте инструмент в `handleToolsList()`:
```kotlin
Tool(
    name = "get_commits",
    description = "Gets commits from a repository",
    inputSchema = // JSON schema
)
```

4. Добавьте case в `handleToolCall()`:
```kotlin
"get_commits" -> handleGetCommits(arguments)
```

### Добавление новых endpoints

Для HTTP режима добавьте маршруты в `Main.kt`:
```kotlin
routing {
    get("/custom") {
        // обработчик
    }
}
```

## Производительность

- **STDIO режим:** минимальные накладные расходы, прямая работа с stdin/stdout
- **HTTP режим:** полноценный веб-сервер на Netty
- **GitHub API:** кэширование возможно добавить для уменьшения количества запросов
- **Память:** минимальный footprint благодаря Kotlin и корутинам

## Безопасность

1. **GitHub Token:**
   - Хранится в переменных окружения
   - Не логируется
   - Передается через Authorization header

2. **Валидация входных данных:**
   - Проверка наличия обязательных параметров
   - Валидация через JSON Schema

3. **Обработка ошибок:**
   - Безопасное отображение ошибок пользователю
   - Детальное логирование для отладки

## Следующие шаги

Возможные улучшения:
1. Добавить кэширование GitHub API ответов
2. Поддержка пагинации для больших репозиториев
3. Дополнительные инструменты (pull requests, issues, commits)
4. Метрики и мониторинг
5. Docker контейнеризация
6. Юнит и интеграционные тесты
7. CI/CD pipeline
