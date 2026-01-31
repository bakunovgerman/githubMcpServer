# Быстрый старт

## 1. Проверка Java

Убедитесь, что у вас установлена Java 24:

```bash
java -version
```

Если Java не установлена, установите через [SDKMAN](https://sdkman.io/):

```bash
# Установка SDKMAN
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"

# Установка Java 24
sdk install java 24-open
```

## 2. Настройка GitHub Token (опционально)

```bash
export GITHUB_TOKEN=your_token_here
```

Или создайте файл `.env`:
```bash
echo "GITHUB_TOKEN=your_token_here" > .env
source .env
```

## 3. Сборка проекта

```bash
./gradlew build
```

## 4. Запуск в режиме HTTP (для тестирования)

```bash
./gradlew run --args="http"
```

Сервер будет доступен на `http://localhost:8080`

## 5. Тестирование

В другом терминале:

```bash
./test_mcp.sh
```

## 6. Примеры запросов

### Получить список веток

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

### Получить дефолтную ветку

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

## 7. Использование с Claude Desktop

1. Соберите JAR файл:
```bash
./gradlew build
```

2. Найдите путь к JAR файлу:
```bash
ls -la build/libs/githubMcp-1.0-SNAPSHOT.jar
```

3. Добавьте конфигурацию в Claude Desktop (см. `claude_desktop_config.json`)

4. Перезапустите Claude Desktop

5. Теперь можете спрашивать Claude:
   - "Покажи мне список веток в репозитории kotlin/kotlinx.coroutines"
   - "Какая дефолтная ветка в репозитории facebook/react?"

## 8. Запуск в режиме STDIO (для MCP клиентов)

```bash
./gradlew run --args="stdio"
```

Затем вводите JSON-RPC запросы построчно:

```json
{"jsonrpc":"2.0","id":1,"method":"initialize"}
{"jsonrpc":"2.0","id":2,"method":"tools/list"}
```

## Устранение проблем

### Java не найдена

Убедитесь, что `JAVA_HOME` настроена:

```bash
export JAVA_HOME=$(/usr/libexec/java_home -v 24)
```

### Превышен rate limit GitHub API

Убедитесь, что установлен `GITHUB_TOKEN`:

```bash
echo $GITHUB_TOKEN
```

### Порт 8080 занят

Измените порт в `Main.kt` или остановите другой процесс:

```bash
lsof -ti:8080 | xargs kill -9
```
