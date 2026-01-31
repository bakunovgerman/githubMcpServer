# Примеры использования GitHub MCP Server

## JSON-RPC API

### 1. Инициализация

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "initialize",
  "params": {}
}
```

**Ответ:**
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "protocolVersion": "2024-11-05",
    "capabilities": {
      "tools": {
        "listChanged": false
      }
    },
    "serverInfo": {
      "name": "github-mcp-server",
      "version": "1.0.0"
    }
  }
}
```

### 2. Получение списка доступных инструментов

```json
{
  "jsonrpc": "2.0",
  "id": 2,
  "method": "tools/list"
}
```

**Ответ:**
```json
{
  "jsonrpc": "2.0",
  "id": 2,
  "result": {
    "tools": [
      {
        "name": "list_branches",
        "description": "Lists all branches in a GitHub repository. Returns branch names, commit SHAs, and protection status.",
        "inputSchema": {
          "type": "object",
          "properties": {
            "owner": {
              "type": "string",
              "description": "Repository owner (username or organization)"
            },
            "repo": {
              "type": "string",
              "description": "Repository name"
            }
          },
          "required": ["owner", "repo"]
        }
      },
      {
        "name": "get_default_branch",
        "description": "Gets the default branch name for a GitHub repository.",
        "inputSchema": {
          "type": "object",
          "properties": {
            "owner": {
              "type": "string",
              "description": "Repository owner (username or organization)"
            },
            "repo": {
              "type": "string",
              "description": "Repository name"
            }
          },
          "required": ["owner", "repo"]
        }
      }
    ]
  }
}
```

### 3. Получение списка веток репозитория

```json
{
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
}
```

**Ответ:**
```json
{
  "jsonrpc": "2.0",
  "id": 3,
  "result": {
    "content": [
      {
        "type": "text",
        "text": "Branches in kotlin/kotlinx.coroutines:\n\n- master\n  Commit: abc123...\n  Protected: true\n\n- develop\n  Commit: def456...\n  Protected: false\n\nTotal: 2 branch(es)"
      }
    ],
    "isError": false
  }
}
```

### 4. Получение дефолтной ветки

```json
{
  "jsonrpc": "2.0",
  "id": 4,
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

**Ответ:**
```json
{
  "jsonrpc": "2.0",
  "id": 4,
  "result": {
    "content": [
      {
        "type": "text",
        "text": "Default branch: main"
      }
    ],
    "isError": false
  }
}
```

### 5. Ping (проверка работоспособности)

```json
{
  "jsonrpc": "2.0",
  "id": 5,
  "method": "ping"
}
```

**Ответ:**
```json
{
  "jsonrpc": "2.0",
  "id": 5,
  "result": {
    "status": "pong"
  }
}
```

## Примеры использования с curl

### Получить список веток для популярных репозиториев

**Kotlin Coroutines:**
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
  }' | jq .
```

**React:**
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
        "owner": "facebook",
        "repo": "react"
      }
    }
  }' | jq .
```

**Ktor:**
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
        "owner": "ktorio",
        "repo": "ktor"
      }
    }
  }' | jq .
```

## Использование с Claude Desktop

После настройки в Claude Desktop, вы можете задавать вопросы на естественном языке:

1. **"Покажи мне все ветки в репозитории kotlin/kotlinx.coroutines"**
   - Claude автоматически вызовет `list_branches` с правильными параметрами

2. **"Какая дефолтная ветка в репозитории facebook/react?"**
   - Claude вызовет `get_default_branch`

3. **"Сколько веток в репозитории ktorio/ktor?"**
   - Claude получит список веток и посчитает их количество

4. **"Есть ли защищенные ветки в репозитории torvalds/linux?"**
   - Claude проанализирует список веток и найдет защищенные

## Обработка ошибок

### Репозиторий не найден

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "content": [
      {
        "type": "text",
        "text": "Error: GitHub API error: 404 Not Found"
      }
    ],
    "isError": true
  }
}
```

### Превышен rate limit

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "content": [
      {
        "type": "text",
        "text": "Error: GitHub API error: 403 Forbidden"
      }
    ],
    "isError": true
  }
}
```

**Решение:** Используйте GitHub Personal Access Token через переменную окружения `GITHUB_TOKEN`

### Неверные параметры

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "content": [
      {
        "type": "text",
        "text": "Missing required argument: owner"
      }
    ],
    "isError": true
  }
}
```

## Интеграция с другими инструментами

### Python

```python
import json
import requests

def list_branches(owner, repo):
    payload = {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "tools/call",
        "params": {
            "name": "list_branches",
            "arguments": {
                "owner": owner,
                "repo": repo
            }
        }
    }
    
    response = requests.post(
        "http://localhost:8080/mcp",
        json=payload
    )
    
    return response.json()

# Использование
result = list_branches("kotlin", "kotlinx.coroutines")
print(json.dumps(result, indent=2))
```

### Node.js

```javascript
const fetch = require('node-fetch');

async function listBranches(owner, repo) {
  const payload = {
    jsonrpc: "2.0",
    id: 1,
    method: "tools/call",
    params: {
      name: "list_branches",
      arguments: {
        owner,
        repo
      }
    }
  };
  
  const response = await fetch('http://localhost:8080/mcp', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload),
  });
  
  return await response.json();
}

// Использование
listBranches('kotlin', 'kotlinx.coroutines')
  .then(result => console.log(JSON.stringify(result, null, 2)));
```

### Kotlin

```kotlin
import io.ktor.client.*
import io.ktor.client.call.*
import io.ktor.client.request.*
import io.ktor.client.plugins.contentnegotiation.*
import io.ktor.serialization.kotlinx.json.*
import kotlinx.serialization.json.*

suspend fun listBranches(owner: String, repo: String): JsonObject {
    val client = HttpClient {
        install(ContentNegotiation) {
            json()
        }
    }
    
    val payload = buildJsonObject {
        put("jsonrpc", "2.0")
        put("id", 1)
        put("method", "tools/call")
        putJsonObject("params") {
            put("name", "list_branches")
            putJsonObject("arguments") {
                put("owner", owner)
                put("repo", repo)
            }
        }
    }
    
    val response: JsonObject = client.post("http://localhost:8080/mcp") {
        setBody(payload)
    }.body()
    
    client.close()
    return response
}

// Использование
suspend fun main() {
    val result = listBranches("kotlin", "kotlinx.coroutines")
    println(result)
}
```
