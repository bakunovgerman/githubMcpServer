# 📝 Примеры использования MCP сервера через Ngrok

После запуска `./start_ngrok.sh` вы получите URL типа:
```
https://xxxx-xx-xx-xx-xxx.ngrok-free.app
```

Замените `YOUR_NGROK_URL` на ваш реальный URL во всех примерах ниже.

## 🧪 Тестирование через curl

### 1. Health Check
```bash
curl https://YOUR_NGROK_URL/health
```

Ожидаемый ответ: `OK`

### 2. Initialize MCP
```bash
curl -X POST https://YOUR_NGROK_URL/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "initialize",
    "params": {}
  }'
```

Ожидаемый ответ:
```json
{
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

### 3. List Available Tools
```bash
curl -X POST https://YOUR_NGROK_URL/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/list",
    "params": {}
  }'
```

### 4. Get Default Branch
```bash
curl -X POST https://YOUR_NGROK_URL/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 3,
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

### 5. List All Branches
```bash
curl -X POST https://YOUR_NGROK_URL/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 4,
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

## 🐍 Python примеры

### Базовый клиент
```python
import requests
import json

class McpClient:
    def __init__(self, ngrok_url):
        self.url = f"{ngrok_url}/mcp"
        self.request_id = 0
    
    def _call(self, method, params=None):
        self.request_id += 1
        payload = {
            "jsonrpc": "2.0",
            "id": self.request_id,
            "method": method,
            "params": params or {}
        }
        
        response = requests.post(
            self.url,
            json=payload,
            headers={"Content-Type": "application/json"}
        )
        
        return response.json()
    
    def initialize(self):
        return self._call("initialize")
    
    def list_tools(self):
        return self._call("tools/list")
    
    def get_default_branch(self, owner, repo):
        return self._call("tools/call", {
            "name": "get_default_branch",
            "arguments": {
                "owner": owner,
                "repo": repo
            }
        })
    
    def list_branches(self, owner, repo):
        return self._call("tools/call", {
            "name": "list_branches",
            "arguments": {
                "owner": owner,
                "repo": repo
            }
        })

# Использование
client = McpClient("https://YOUR_NGROK_URL")

# Initialize
init_response = client.initialize()
print("Server info:", init_response["result"]["serverInfo"])

# List tools
tools = client.list_tools()
print("Available tools:", [t["name"] for t in tools["result"]["tools"]])

# Get default branch
default_branch = client.get_default_branch("facebook", "react")
print("React default branch:", default_branch["result"]["content"][0]["text"])

# List branches
branches = client.list_branches("kotlin", "kotlinx.coroutines")
print(branches["result"]["content"][0]["text"])
```

### Асинхронный клиент (aiohttp)
```python
import aiohttp
import asyncio

class AsyncMcpClient:
    def __init__(self, ngrok_url):
        self.url = f"{ngrok_url}/mcp"
        self.request_id = 0
    
    async def _call(self, method, params=None):
        self.request_id += 1
        payload = {
            "jsonrpc": "2.0",
            "id": self.request_id,
            "method": method,
            "params": params or {}
        }
        
        async with aiohttp.ClientSession() as session:
            async with session.post(self.url, json=payload) as response:
                return await response.json()
    
    async def get_default_branch(self, owner, repo):
        return await self._call("tools/call", {
            "name": "get_default_branch",
            "arguments": {"owner": owner, "repo": repo}
        })
    
    async def list_branches(self, owner, repo):
        return await self._call("tools/call", {
            "name": "list_branches",
            "arguments": {"owner": owner, "repo": repo}
        })

# Использование
async def main():
    client = AsyncMcpClient("https://YOUR_NGROK_URL")
    
    # Параллельные запросы
    results = await asyncio.gather(
        client.get_default_branch("facebook", "react"),
        client.get_default_branch("microsoft", "vscode"),
        client.list_branches("kotlin", "kotlinx.coroutines")
    )
    
    for result in results:
        print(result["result"]["content"][0]["text"])

asyncio.run(main())
```

## 📱 JavaScript/TypeScript примеры

### Node.js с fetch
```javascript
class McpClient {
  constructor(ngrokUrl) {
    this.url = `${ngrokUrl}/mcp`;
    this.requestId = 0;
  }

  async call(method, params = {}) {
    this.requestId++;
    
    const response = await fetch(this.url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        jsonrpc: '2.0',
        id: this.requestId,
        method,
        params,
      }),
    });

    return response.json();
  }

  async initialize() {
    return this.call('initialize');
  }

  async listTools() {
    return this.call('tools/list');
  }

  async getDefaultBranch(owner, repo) {
    return this.call('tools/call', {
      name: 'get_default_branch',
      arguments: { owner, repo },
    });
  }

  async listBranches(owner, repo) {
    return this.call('tools/call', {
      name: 'list_branches',
      arguments: { owner, repo },
    });
  }
}

// Использование
const client = new McpClient('https://YOUR_NGROK_URL');

// Get default branch
const result = await client.getDefaultBranch('facebook', 'react');
console.log(result.result.content[0].text);

// List branches
const branches = await client.listBranches('kotlin', 'kotlinx.coroutines');
console.log(branches.result.content[0].text);
```

### TypeScript с типами
```typescript
interface JsonRpcRequest {
  jsonrpc: '2.0';
  id: number;
  method: string;
  params?: Record<string, any>;
}

interface JsonRpcResponse<T = any> {
  jsonrpc?: '2.0';
  id: number;
  result?: T;
  error?: {
    code: number;
    message: string;
  };
}

interface ToolCallResult {
  content: Array<{
    type: 'text';
    text: string;
  }>;
  isError?: boolean;
}

class TypedMcpClient {
  private url: string;
  private requestId: number = 0;

  constructor(ngrokUrl: string) {
    this.url = `${ngrokUrl}/mcp`;
  }

  private async call<T>(
    method: string,
    params?: Record<string, any>
  ): Promise<JsonRpcResponse<T>> {
    this.requestId++;

    const request: JsonRpcRequest = {
      jsonrpc: '2.0',
      id: this.requestId,
      method,
      params,
    };

    const response = await fetch(this.url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(request),
    });

    return response.json();
  }

  async getDefaultBranch(
    owner: string,
    repo: string
  ): Promise<string> {
    const response = await this.call<ToolCallResult>('tools/call', {
      name: 'get_default_branch',
      arguments: { owner, repo },
    });

    if (response.error) {
      throw new Error(response.error.message);
    }

    return response.result!.content[0].text;
  }

  async listBranches(
    owner: string,
    repo: string
  ): Promise<string> {
    const response = await this.call<ToolCallResult>('tools/call', {
      name: 'list_branches',
      arguments: { owner, repo },
    });

    if (response.error) {
      throw new Error(response.error.message);
    }

    return response.result!.content[0].text;
  }
}

// Использование
const client = new TypedMcpClient('https://YOUR_NGROK_URL');

try {
  const defaultBranch = await client.getDefaultBranch('facebook', 'react');
  console.log('Default branch:', defaultBranch);

  const branches = await client.listBranches('kotlin', 'kotlinx.coroutines');
  console.log(branches);
} catch (error) {
  console.error('Error:', error);
}
```

## 🦀 Rust пример

```rust
use reqwest;
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};

#[derive(Serialize)]
struct JsonRpcRequest {
    jsonrpc: String,
    id: u32,
    method: String,
    params: Value,
}

#[derive(Deserialize, Debug)]
struct JsonRpcResponse {
    id: u32,
    result: Option<Value>,
    error: Option<Value>,
}

struct McpClient {
    url: String,
    request_id: u32,
    client: reqwest::Client,
}

impl McpClient {
    fn new(ngrok_url: &str) -> Self {
        Self {
            url: format!("{}/mcp", ngrok_url),
            request_id: 0,
            client: reqwest::Client::new(),
        }
    }

    async fn call(&mut self, method: &str, params: Value) -> Result<JsonRpcResponse, reqwest::Error> {
        self.request_id += 1;

        let request = JsonRpcRequest {
            jsonrpc: "2.0".to_string(),
            id: self.request_id,
            method: method.to_string(),
            params,
        };

        let response = self.client
            .post(&self.url)
            .json(&request)
            .send()
            .await?
            .json::<JsonRpcResponse>()
            .await?;

        Ok(response)
    }

    async fn get_default_branch(&mut self, owner: &str, repo: &str) -> Result<String, reqwest::Error> {
        let params = json!({
            "name": "get_default_branch",
            "arguments": {
                "owner": owner,
                "repo": repo
            }
        });

        let response = self.call("tools/call", params).await?;
        
        if let Some(result) = response.result {
            Ok(result["content"][0]["text"].as_str().unwrap_or("").to_string())
        } else {
            Ok("Error".to_string())
        }
    }
}

#[tokio::main]
async fn main() {
    let mut client = McpClient::new("https://YOUR_NGROK_URL");
    
    match client.get_default_branch("facebook", "react").await {
        Ok(branch) => println!("Default branch: {}", branch),
        Err(e) => eprintln!("Error: {}", e),
    }
}
```

## 🔧 Интеграция с MCP клиентами

### Claude Desktop (через HTTP транспорт)

Если вы хотите использовать Ngrok URL в Claude Desktop (экспериментально):

```json
{
  "mcpServers": {
    "github-remote": {
      "url": "https://YOUR_NGROK_URL/mcp",
      "transport": "http"
    }
  }
}
```

**Примечание:** Claude Desktop в основном поддерживает STDIO транспорт. HTTP транспорт может требовать дополнительной конфигурации.

### Postman Collection

Создайте коллекцию в Postman:

1. **Base URL**: `https://YOUR_NGROK_URL`
2. **Headers**: 
   - `Content-Type: application/json`

Добавьте запросы:
- `GET /health`
- `GET /`
- `POST /mcp` (с различными JSON-RPC методами)

### VS Code REST Client

Создайте файл `test.http`:

```http
### Health Check
GET https://YOUR_NGROK_URL/health

### Initialize
POST https://YOUR_NGROK_URL/mcp
Content-Type: application/json

{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "initialize",
  "params": {}
}

### List Tools
POST https://YOUR_NGROK_URL/mcp
Content-Type: application/json

{
  "jsonrpc": "2.0",
  "id": 2,
  "method": "tools/list",
  "params": {}
}

### Get Default Branch
POST https://YOUR_NGROK_URL/mcp
Content-Type: application/json

{
  "jsonrpc": "2.0",
  "id": 3,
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

## 🔍 Мониторинг и отладка

### Просмотр логов
```bash
# В реальном времени
tail -f mcp_server.log

# Последние 50 строк
tail -n 50 mcp_server.log

# Поиск ошибок
grep ERROR mcp_server.log
```

### Ngrok Web Interface

Откройте http://127.0.0.1:4040 для просмотра:
- Всех HTTP запросов
- Времени обработки
- Заголовков запросов/ответов
- Replay запросов

### Тестирование нагрузки

```bash
# Apache Bench
ab -n 100 -c 10 https://YOUR_NGROK_URL/health

# wrk
wrk -t2 -c10 -d30s https://YOUR_NGROK_URL/health
```

---

## 💡 Полезные советы

1. **Сохраните Ngrok URL**: При бесплатном плане URL меняется при каждом запуске
2. **Используйте переменные окружения**: Не храните URL в коде
3. **Добавьте аутентификацию**: Для продакшн использования
4. **Мониторьте rate limits**: GitHub API имеет ограничения
5. **Проверяйте GITHUB_TOKEN**: Без него всего 60 запросов/час

## 📚 Дополнительные ресурсы

- [MCP Protocol Specification](https://modelcontextprotocol.io)
- [Ngrok Documentation](https://ngrok.com/docs)
- [GitHub API Documentation](https://docs.github.com/en/rest)
