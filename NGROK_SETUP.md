# Развертывание MCP сервера через Ngrok

## 🚀 Быстрый старт

### Шаг 1: Установка Ngrok

**Через Homebrew (рекомендуется):**
```bash
brew install ngrok/ngrok/ngrok
```

**Альтернативный способ:**
```bash
# Скачать и распаковать
curl -sSL https://ngrok-agent.s3.amazonaws.com/ngrok.amd64.pkg -o ngrok.pkg
sudo installer -pkg ngrok.pkg -target /
```

**Проверка установки:**
```bash
ngrok version
```

### Шаг 2: Регистрация в Ngrok (необходимо)

1. Зарегистрируйтесь на https://ngrok.com/
2. Получите authtoken: https://dashboard.ngrok.com/get-started/your-authtoken
3. Настройте токен:
```bash
ngrok config add-authtoken ВАШ_ТОКЕН_ЗДЕСЬ
```

### Шаг 3: Запуск сервера

Используйте готовый скрипт:
```bash
./start_ngrok.sh
```

Или вручную в двух терминалах:

**Терминал 1 - Запуск MCP сервера:**
```bash
export GITHUB_TOKEN=your_github_token_here
./gradlew run --args="http"
```

**Терминал 2 - Запуск Ngrok:**
```bash
ngrok http 8080
```

### Шаг 4: Получение публичного URL

После запуска Ngrok вы увидите:
```
Forwarding  https://xxxx-xx-xx-xx-xxx.ngrok-free.app -> http://localhost:8080
```

Скопируйте URL типа `https://xxxx-xx-xx-xx-xxx.ngrok-free.app`

### Шаг 5: Тестирование

```bash
# Замените URL на ваш от Ngrok
curl https://xxxx-xx-xx-xx-xxx.ngrok-free.app/health

# Проверка MCP endpoint
curl -X POST https://xxxx-xx-xx-xx-xxx.ngrok-free.app/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "initialize",
    "params": {}
  }'
```

## 📋 Что происходит?

1. **MCP сервер** запускается локально на `localhost:8080`
2. **Ngrok** создает безопасный туннель и дает публичный HTTPS URL
3. Запросы к Ngrok URL перенаправляются на ваш локальный сервер
4. Вы получаете публичный доступ без настройки файрвола/роутера

## 🎯 Возможности Ngrok

### Бесплатный план:
- ✅ HTTPS туннель
- ✅ До 1 активного туннеля одновременно
- ✅ Случайный поддомен (меняется при перезапуске)
- ⚠️ Ограничение: 40 соединений/минуту

### Платный план ($8-10/мес):
- ✅ Постоянный поддомен (например: `mymcp.ngrok.io`)
- ✅ Больше туннелей одновременно
- ✅ Выше лимиты

## 🔧 Дополнительные опции

### Статический поддомен (платная подписка)
```bash
ngrok http 8080 --domain=mymcp.ngrok.io
```

### Просмотр запросов (Web UI)
Ngrok предоставляет веб-интерфейс для мониторинга:
```
http://127.0.0.1:4040
```

### Базовая аутентификация
```bash
ngrok http 8080 --basic-auth="username:password"
```

### Custom region
```bash
ngrok http 8080 --region=eu  # eu, us, ap, au, sa, jp, in
```

## 🛡️ Безопасность

### Рекомендации:

1. **Добавьте базовую аутентификацию:**
```bash
ngrok http 8080 --basic-auth="admin:secure_password_here"
```

2. **Ограничьте IP адреса** (платная версия):
```bash
ngrok http 8080 --cidr-allow 1.2.3.4/32
```

3. **Не храните чувствительные данные** в логах сервера

4. **Используйте GITHUB_TOKEN с минимальными правами:**
   - Только `public_repo` для публичных репозиториев
   - Не давайте права на запись

## 🐛 Устранение проблем

### Ngrok не запускается
```bash
# Проверьте версию
ngrok version

# Переустановите
brew reinstall ngrok
```

### Ошибка "tunnel not found"
Убедитесь, что добавили authtoken:
```bash
ngrok config add-authtoken ВАШ_ТОКЕН
```

### Порт 8080 занят
```bash
# Найдите процесс
lsof -ti:8080

# Остановите его
lsof -ti:8080 | xargs kill -9

# Или используйте другой порт
./gradlew run --args="http 8081"
ngrok http 8081
```

### Rate limit от GitHub API
Проверьте, что установлен GITHUB_TOKEN:
```bash
echo $GITHUB_TOKEN
```

## 📊 Мониторинг

### Ngrok Web Interface
Откройте в браузере:
```
http://127.0.0.1:4040
```

Там вы увидите:
- 📈 Статистику запросов
- 🔍 Детали каждого запроса/ответа
- ⏱️ Время обработки
- 🐛 Ошибки

### Логи сервера
Сервер выводит подробные логи в консоль с уровнями:
- INFO - информационные сообщения
- DEBUG - детальная отладка
- ERROR - ошибки

## 🌐 Интеграция с MCP клиентами

После запуска через Ngrok вы можете использовать публичный URL в любых MCP клиентах:

```json
{
  "mcpServers": {
    "github-remote": {
      "url": "https://xxxx-xx-xx-xx-xxx.ngrok-free.app/mcp",
      "transport": "http",
      "headers": {
        "Content-Type": "application/json"
      }
    }
  }
}
```

## 📝 Примеры использования

### Через curl
```bash
# Initialize
curl -X POST https://YOUR-NGROK-URL.ngrok-free.app/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'

# List branches
curl -X POST https://YOUR-NGROK-URL.ngrok-free.app/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc":"2.0",
    "id":2,
    "method":"tools/call",
    "params":{
      "name":"list_branches",
      "arguments":{"owner":"kotlin","repo":"kotlinx.coroutines"}
    }
  }'
```

### Через Python
```python
import requests

NGROK_URL = "https://YOUR-NGROK-URL.ngrok-free.app/mcp"

response = requests.post(NGROK_URL, json={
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
})

print(response.json())
```

## 🎉 Готово!

Теперь ваш MCP сервер доступен публично через HTTPS и может использоваться из любой точки интернета!

### Полезные ссылки:
- 📖 Ngrok документация: https://ngrok.com/docs
- 🎯 Ngrok dashboard: https://dashboard.ngrok.com
- 💡 MCP Protocol: https://modelcontextprotocol.io
- 🐙 GitHub API: https://docs.github.com/en/rest

---

**Важно:** Для продакшн использования рекомендуется:
- ✅ Платная Ngrok подписка с постоянным доменом
- ✅ Базовая аутентификация
- ✅ Rate limiting на уровне приложения
- ✅ Мониторинг и алертинг
