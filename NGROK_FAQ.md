# ❓ Ngrok FAQ - Часто задаваемые вопросы

## Общие вопросы

### Что такое Ngrok?

Ngrok - это инструмент, который создает безопасный туннель между вашим локальным сервером и интернетом. Он дает вам публичный HTTPS URL, который перенаправляет трафик на ваш localhost.

### Зачем использовать Ngrok с MCP сервером?

- 🌐 Публичный доступ без настройки файрвола/роутера
- 🔒 Автоматический HTTPS сертификат
- 🐛 Web интерфейс для отладки запросов
- 🤝 Легко поделиться с коллегами для тестирования
- 📱 Тестирование с мобильных устройств
- 🔗 Получение webhooks от внешних сервисов

### Сколько стоит Ngrok?

**Бесплатный план:**
- ✅ HTTPS туннель
- ✅ 1 активный туннель
- ✅ 40 соединений/минуту
- ⚠️ Случайный URL (меняется при перезапуске)

**Платный план ($8-10/мес):**
- ✅ Постоянный URL (например: myapp.ngrok.io)
- ✅ Больше туннелей одновременно
- ✅ Выше лимиты
- ✅ IP whitelist
- ✅ Без страницы предупреждения

Для большинства случаев бесплатного плана достаточно.

### Безопасно ли использовать Ngrok?

Да, но помните:

✅ **Безопасно:**
- Трафик шифруется через HTTPS
- Ngrok - надежная компания с хорошей репутацией
- Используется многими разработчиками

⚠️ **Предосторожности:**
- Ваш сервер будет доступен из интернета
- Используйте базовую аутентификацию для продакшн
- Не храните чувствительные данные в логах
- GitHub токен используйте с минимальными правами

## Установка и настройка

### Как установить Ngrok на Mac?

```bash
brew install ngrok/ngrok/ngrok
```

### Как установить Ngrok на Linux?

```bash
# Скачать
curl -sSL https://ngrok-agent.s3.amazonaws.com/ngrok.amd64.tgz | tar xz

# Переместить в PATH
sudo mv ngrok /usr/local/bin/
```

### Как установить Ngrok на Windows?

1. Скачайте с https://ngrok.com/download
2. Распакуйте ZIP
3. Добавьте в PATH или запускайте из папки

### Где получить Ngrok токен?

1. Зарегистрируйтесь: https://ngrok.com/
2. Получите токен: https://dashboard.ngrok.com/get-started/your-authtoken
3. Настройте:
```bash
ngrok config add-authtoken ваш_токен_здесь
```

### Где хранится конфигурация Ngrok?

Mac/Linux: `~/.ngrok2/ngrok.yml`
Windows: `%USERPROFILE%\.ngrok2\ngrok.yml`

## Запуск и использование

### Как запустить все одной командой?

```bash
./start_ngrok.sh
```

Этот скрипт автоматически:
- Соберет проект
- Запустит MCP сервер
- Запустит Ngrok
- Выведет публичный URL

### Как запустить вручную?

**Терминал 1:**
```bash
export GITHUB_TOKEN=your_token
./gradlew run --args="http"
```

**Терминал 2:**
```bash
ngrok http 8080
```

### Как получить мой Ngrok URL?

После запуска `./start_ngrok.sh` URL будет показан:
```
🌐 Публичный URL:
   https://abc-123.ngrok-free.app
```

Или откройте http://127.0.0.1:4040

### URL меняется каждый раз - как это исправить?

Это нормальное поведение бесплатного плана.

**Решения:**
1. Платный план с постоянным поддоменом ($8-10/мес)
2. Используйте переменные окружения в коде
3. Обновляйте конфигурацию после каждого запуска

### Как использовать собственный домен?

Требуется платная подписка:
```bash
ngrok http 8080 --domain=myapp.ngrok.io
```

### Как добавить аутентификацию?

```bash
ngrok http 8080 --basic-auth="username:password"
```

Теперь все запросы требуют HTTP Basic Auth.

### Как выбрать регион Ngrok?

```bash
ngrok http 8080 --region=eu  # Европа
ngrok http 8080 --region=us  # США
ngrok http 8080 --region=ap  # Азия-Тихий океан
ngrok http 8080 --region=au  # Австралия
ngrok http 8080 --region=sa  # Южная Америка
ngrok http 8080 --region=jp  # Япония
ngrok http 8080 --region=in  # Индия
```

## Проблемы и решения

### "ngrok not found"

**Решение:**
```bash
# Mac
brew install ngrok/ngrok/ngrok

# Linux
curl -sSL https://ngrok-agent.s3.amazonaws.com/ngrok.amd64.tgz | tar xz
sudo mv ngrok /usr/local/bin/

# Проверка
ngrok version
```

### "authtoken not configured"

**Решение:**
```bash
ngrok config add-authtoken ваш_токен_здесь
```

Получите токен: https://dashboard.ngrok.com/get-started/your-authtoken

### "Java not found"

**Решение:**
```bash
# Через SDKMAN
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"
sdk install java 24-open

# Проверка
java -version
```

### "Порт 8080 уже используется"

**Решение:**
```bash
# Найти процесс
lsof -ti:8080

# Остановить
lsof -ti:8080 | xargs kill -9

# Или используйте другой порт
./gradlew run --args="http"  # изменить порт в Main.kt
```

### "Failed to connect to ngrok"

**Причины:**
1. Нет интернета
2. Файрвол блокирует Ngrok
3. Проблемы с сетью

**Решение:**
```bash
# Проверьте интернет
curl https://google.com

# Проверьте статус Ngrok
curl https://status.ngrok.com

# Переустановите
brew reinstall ngrok
```

### "tunnel not found" или "404"

**Причины:**
1. MCP сервер не запущен
2. Неправильный порт

**Решение:**
```bash
# Проверьте что сервер работает
curl http://localhost:8080/health

# Проверьте порт
lsof -i:8080

# Перезапустите все
./start_ngrok.sh
```

### "Rate limit exceeded"

**От Ngrok:**
Бесплатный план ограничен 40 соединениями/минуту.
Решение: Подождите или купите платный план.

**От GitHub API:**
Без токена - 60 запросов/час.
Решение:
```bash
export GITHUB_TOKEN=your_github_token
./start_ngrok.sh
```

### Ngrok показывает предупреждающую страницу

Это нормально для бесплатного плана. Нажмите "Visit Site" для продолжения.

Для убирания страницы нужна платная подписка.

### Сервер не отвечает или работает медленно

**Причины:**
1. Медленный интернет
2. Далекий регион Ngrok
3. Высокая нагрузка

**Решение:**
```bash
# Выберите ближайший регион
ngrok http 8080 --region=eu  # для Европы

# Проверьте логи
tail -f mcp_server.log

# Проверьте Ngrok Web UI
open http://127.0.0.1:4040
```

## GitHub Token

### Нужен ли GitHub токен?

Нет, но настоятельно рекомендуется.

**Без токена:**
- ❌ 60 запросов/час
- ❌ Только публичные репозитории

**С токеном:**
- ✅ 5000 запросов/час
- ✅ Доступ к приватным репозиториям (если токен имеет права)

### Как создать GitHub токен?

1. https://github.com/settings/tokens
2. "Generate new token (classic)"
3. Выберите права:
   - `public_repo` для публичных репозиториев
   - `repo` для приватных репозиториев
4. Скопируйте токен

### Как использовать GitHub токен?

```bash
export GITHUB_TOKEN=ghp_your_token_here
./start_ngrok.sh
```

Или создайте `.env`:
```bash
echo "GITHUB_TOKEN=ghp_your_token_here" > .env
source .env
```

### Где хранить GitHub токен?

✅ **Правильно:**
- Переменные окружения
- `.env` файл (добавьте в `.gitignore`)
- Менеджеры секретов (1Password, LastPass)

❌ **Неправильно:**
- В коде
- В git репозитории
- В логах

## Мониторинг и отладка

### Как смотреть логи сервера?

```bash
# Реальное время
tail -f mcp_server.log

# Последние 50 строк
tail -n 50 mcp_server.log

# Поиск ошибок
grep ERROR mcp_server.log
```

### Как посмотреть запросы в Ngrok?

Откройте http://127.0.0.1:4040

Там вы увидите:
- Все HTTP запросы
- Заголовки
- Тела запросов/ответов
- Время обработки
- Статус коды

### Как повторить запрос?

В Ngrok Web UI (http://127.0.0.1:4040):
1. Найдите запрос
2. Нажмите "Replay"

### Как тестировать через curl?

```bash
# Health check
curl https://your-url.ngrok-free.app/health

# MCP запрос
curl -X POST https://your-url.ngrok-free.app/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'
```

Или используйте готовый скрипт:
```bash
./test_ngrok.sh https://your-url.ngrok-free.app
```

## Продакшн использование

### Подходит ли Ngrok для продакшн?

**Для разработки/тестирования:** ✅ Отлично
**Для продакшн:** ⚠️ С оговорками

**Рекомендации для продакшн:**
1. Платная подписка с постоянным доменом
2. Базовая аутентификация
3. IP whitelist (платная версия)
4. Мониторинг и алертинг
5. Rate limiting на уровне приложения

### Альтернативы Ngrok для продакшн?

- **Облачные платформы:**
  - Heroku
  - Fly.io
  - Railway
  - Render
  
- **Контейнеры:**
  - Docker + VPS
  - Kubernetes
  
- **Serverless:**
  - AWS Lambda
  - Google Cloud Functions
  - Vercel

### Как добавить HTTPS на своем сервере?

Если вы разворачиваете без Ngrok:
- Let's Encrypt (бесплатно)
- Cloudflare (бесплатно)
- AWS Certificate Manager (бесплатно)

## Дополнительные функции

### Можно ли использовать WebSockets?

Да, Ngrok поддерживает WebSockets.
Текущий MCP сервер их не использует, но можно добавить.

### Можно ли использовать TCP туннель?

Да:
```bash
ngrok tcp 8080
```

Но для HTTP рекомендуется HTTP туннель.

### Есть ли API у Ngrok?

Да: https://ngrok.com/docs/api

Можно программно:
- Создавать туннели
- Получать информацию
- Управлять конфигурацией

### Как использовать Ngrok в Docker?

```dockerfile
FROM openjdk:24
COPY . /app
WORKDIR /app
RUN ./gradlew build

# Установить Ngrok
RUN wget https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz
RUN tar xvzf ngrok-v3-stable-linux-amd64.tgz -C /usr/local/bin

# Запуск
CMD java -jar build/libs/githubMcp-1.0-SNAPSHOT.jar http & \
    ngrok http 8080
```

### Как использовать Ngrok в CI/CD?

```yaml
# GitHub Actions example
- name: Start MCP Server
  run: |
    export GITHUB_TOKEN=${{ secrets.GITHUB_TOKEN }}
    ./gradlew run --args="http" &
    
- name: Start Ngrok
  run: |
    ngrok authtoken ${{ secrets.NGROK_TOKEN }}
    ngrok http 8080 &
    
- name: Run tests
  run: ./test_ngrok.sh $(ngrok api tunnels list | jq -r .tunnels[0].public_url)
```

## Полезные ресурсы

### Документация
- Ngrok: https://ngrok.com/docs
- MCP Protocol: https://modelcontextprotocol.io
- GitHub API: https://docs.github.com/en/rest

### Локальные файлы
- `QUICK_NGROK.md` - Быстрый старт
- `NGROK_SETUP.md` - Подробное руководство
- `NGROK_EXAMPLES.md` - Примеры кода
- `NGROK_RU.md` - Русская документация
- `CHEATSHEET.md` - Шпаргалка

### Сообщество
- Ngrok Community: https://ngrok.com/community
- GitHub Issues: https://github.com/inconshreveable/ngrok/issues

---

**Не нашли ответ?**

Смотрите полную документацию в файлах:
- NGROK_SETUP.md
- NGROK_RU.md
- README.ru.md
