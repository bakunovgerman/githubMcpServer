# 🚀 Развертывание MCP сервера через Ngrok

## ⚡ Быстрый старт (3 минуты)

### 1. Установите Ngrok
```bash
brew install ngrok/ngrok/ngrok
```

### 2. Получите токен
1. Регистрация: https://ngrok.com/
2. Токен: https://dashboard.ngrok.com/get-started/your-authtoken
3. Настройка:
```bash
ngrok config add-authtoken ВАШ_ТОКЕН
```

### 3. Установите GitHub Token (опционально)
```bash
export GITHUB_TOKEN=your_github_token_here
```

### 4. Запустите!
```bash
./start_ngrok.sh
```

Скрипт автоматически:
- ✅ Соберет проект
- ✅ Запустит MCP сервер (порт 8080)
- ✅ Запустит Ngrok туннель
- ✅ Выведет публичный HTTPS URL

### 5. Тестирование
```bash
# Скопируйте URL из вывода start_ngrok.sh
./test_ngrok.sh https://xxxx.ngrok-free.app
```

## 📊 Что вы получаете

После запуска:

✅ **Публичный HTTPS URL** - доступен из любой точки интернета
✅ **Безопасное соединение** - автоматический HTTPS сертификат
✅ **Web интерфейс** - http://127.0.0.1:4040 для мониторинга
✅ **Логи** - все запросы видны в реальном времени

## 🎯 Основные файлы

| Файл | Описание |
|------|----------|
| `start_ngrok.sh` | Запуск сервера + Ngrok одной командой |
| `test_ngrok.sh` | Тестирование через Ngrok URL |
| `QUICK_NGROK.md` | Краткая инструкция (3 минуты) |
| `NGROK_SETUP.md` | Подробное руководство |
| `NGROK_EXAMPLES.md` | Примеры на Python, JS, Rust и др. |

## 💡 Использование

### Через curl
```bash
curl https://YOUR-URL.ngrok-free.app/health
```

### Через Python
```python
import requests

url = "https://YOUR-URL.ngrok-free.app/mcp"
response = requests.post(url, json={
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
        "name": "get_default_branch",
        "arguments": {"owner": "facebook", "repo": "react"}
    }
})
print(response.json())
```

## 🔧 Команды

### Запуск
```bash
./start_ngrok.sh                    # Запустить все
```

### Мониторинг
```bash
tail -f mcp_server.log              # Логи сервера
open http://127.0.0.1:4040         # Ngrok Web UI
```

### Остановка
```bash
Ctrl+C                              # В терминале с start_ngrok.sh
```

## 🐛 Проблемы?

### Java не найдена
```bash
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"
sdk install java 24-open
```

### Ngrok не установлен
```bash
brew install ngrok/ngrok/ngrok
```

### Порт 8080 занят
```bash
lsof -ti:8080 | xargs kill -9
```

## 📚 Документация

- **[QUICK_NGROK.md](QUICK_NGROK.md)** - Быстрая инструкция за 3 минуты
- **[NGROK_SETUP.md](NGROK_SETUP.md)** - Подробное руководство
- **[NGROK_EXAMPLES.md](NGROK_EXAMPLES.md)** - Примеры на разных языках
- **[CHEATSHEET.md](CHEATSHEET.md)** - Шпаргалка с командами

## 🌟 Преимущества Ngrok

✅ Публичный доступ без настройки файрвола/роутера
✅ Автоматический HTTPS сертификат
✅ Web интерфейс для отладки
✅ Replay функция для повтора запросов
✅ Поддержка базовой аутентификации
✅ Выбор региона (EU, US, Asia и др.)

## 🔒 Безопасность

Для продакшн использования рекомендуется:

```bash
# Добавить базовую аутентификацию
ngrok http 8080 --basic-auth="admin:secure_password"

# Платная версия - статический домен + IP whitelist
ngrok http 8080 --domain=myapp.ngrok.io --cidr-allow 1.2.3.4/32
```

## 🎉 Готово!

Теперь ваш MCP сервер доступен публично!

### Что дальше?

1. ✅ Поделитесь URL с коллегами
2. ✅ Интегрируйте в свои приложения
3. ✅ Используйте в CI/CD для тестирования
4. ✅ Подключите к внешним MCP клиентам

---

**Вопросы?** Смотрите [NGROK_SETUP.md](NGROK_SETUP.md) для подробностей
