# 🚀 Быстрый запуск с Ngrok (3 минуты)

## Шаг 1: Установите Ngrok

```bash
brew install ngrok/ngrok/ngrok
```

## Шаг 2: Получите токен Ngrok

1. Зарегистрируйтесь: https://ngrok.com/
2. Получите токен: https://dashboard.ngrok.com/get-started/your-authtoken
3. Настройте:

```bash
ngrok config add-authtoken ВАШ_ТОКЕН_ЗДЕСЬ
```

## Шаг 3: Установите GitHub Token (опционально)

```bash
export GITHUB_TOKEN=your_github_token_here
```

Без токена будет лимит 60 запросов/час к GitHub API.

## Шаг 4: Запустите все одной командой!

```bash
./start_ngrok.sh
```

Скрипт автоматически:
- ✅ Соберет проект
- ✅ Запустит MCP сервер на порту 8080
- ✅ Запустит Ngrok туннель
- ✅ Выведет публичный URL

## Шаг 5: Тестирование

После запуска скопируйте URL из вывода (например: `https://xxxx.ngrok-free.app`) и протестируйте:

```bash
./test_ngrok.sh https://xxxx.ngrok-free.app
```

## 🎉 Готово!

Ваш MCP сервер теперь доступен публично через HTTPS!

### Полезные ссылки во время работы:

- **Ngrok Web Interface**: http://127.0.0.1:4040 (для просмотра запросов)
- **Логи сервера**: `tail -f mcp_server.log`

### Остановка:

Нажмите `Ctrl+C` в терминале где запущен `start_ngrok.sh`

---

## 🐛 Проблемы?

### "Java not found"
```bash
# Установите Java через SDKMAN
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"
sdk install java 24-open
```

### "ngrok not found"
```bash
brew install ngrok/ngrok/ngrok
```

### "Порт 8080 занят"
```bash
lsof -ti:8080 | xargs kill -9
```

### "authtoken not configured"
```bash
ngrok config add-authtoken ВАШ_ТОКЕН
```

---

Полная документация: **NGROK_SETUP.md**
