#!/bin/bash

# Скрипт для запуска MCP сервера с Ngrok
# Использование: ./start_ngrok.sh

set -e

echo "🚀 GitHub MCP Server + Ngrok Launcher"
echo "======================================"
echo ""

# Проверка Java
if ! command -v java &> /dev/null; then
    echo "❌ Java не найдена!"
    echo "Установите Java 24 через SDKMAN:"
    echo "  curl -s 'https://get.sdkman.io' | bash"
    echo "  source \"\$HOME/.sdkman/bin/sdkman-init.sh\""
    echo "  sdk install java 24-open"
    exit 1
fi

echo "✅ Java найдена: $(java -version 2>&1 | head -n 1)"

# Проверка Ngrok
if ! command -v ngrok &> /dev/null; then
    echo ""
    echo "❌ Ngrok не установлен!"
    echo ""
    echo "Установите через Homebrew:"
    echo "  brew install ngrok/ngrok/ngrok"
    echo ""
    echo "Или скачайте с:"
    echo "  https://ngrok.com/download"
    echo ""
    exit 1
fi

echo "✅ Ngrok найден: $(ngrok version | head -n 1)"

# Проверка authtoken
if ! ngrok config check &> /dev/null; then
    echo ""
    echo "⚠️  Ngrok authtoken не настроен!"
    echo ""
    echo "1. Зарегистрируйтесь на https://ngrok.com/"
    echo "2. Получите токен: https://dashboard.ngrok.com/get-started/your-authtoken"
    echo "3. Выполните: ngrok config add-authtoken ВАШ_ТОКЕН"
    echo ""
fi

# Проверка GITHUB_TOKEN
if [ -z "$GITHUB_TOKEN" ]; then
    echo ""
    echo "⚠️  GITHUB_TOKEN не установлен!"
    echo "Сервер будет работать с ограничением GitHub API (60 запросов/час)"
    echo ""
    echo "Для снятия ограничений:"
    echo "  export GITHUB_TOKEN=your_token_here"
    echo ""
fi

# Проверка порта
if lsof -Pi :8080 -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo ""
    echo "⚠️  Порт 8080 уже занят!"
    echo ""
    echo "Остановить процесс на порту 8080:"
    echo "  lsof -ti:8080 | xargs kill -9"
    echo ""
    exit 1
fi

echo ""
echo "🔨 Сборка проекта..."
./gradlew build -q

echo ""
echo "✅ Сборка завершена!"
echo ""
echo "======================================"
echo "📡 Запуск сервисов..."
echo "======================================"
echo ""

# Функция для очистки при выходе
cleanup() {
    echo ""
    echo "🛑 Остановка сервисов..."
    kill $SERVER_PID 2>/dev/null || true
    kill $NGROK_PID 2>/dev/null || true
    echo "✅ Все процессы остановлены"
    exit 0
}

trap cleanup EXIT INT TERM

# Запуск MCP сервера в фоне
echo "1️⃣  Запуск MCP сервера на порту 8080..."
./gradlew run --args="http" > mcp_server.log 2>&1 &
SERVER_PID=$!

# Ждем запуска сервера
echo "   Ожидание запуска сервера..."
sleep 5

# Проверка что сервер запустился
if ! ps -p $SERVER_PID > /dev/null; then
    echo "❌ Сервер не запустился! Проверьте mcp_server.log"
    cat mcp_server.log
    exit 1
fi

# Проверка health endpoint
echo "   Проверка сервера..."
if curl -s http://localhost:8080/health > /dev/null 2>&1; then
    echo "   ✅ Сервер работает!"
else
    echo "   ⚠️  Сервер запущен, но не отвечает на /health"
fi

echo ""
echo "2️⃣  Запуск Ngrok туннеля..."

# Запуск Ngrok в фоне
ngrok http 8080 > /dev/null 2>&1 &
NGROK_PID=$!

# Ждем запуска Ngrok
sleep 3

# Получение публичного URL
echo "   Получение публичного URL..."
sleep 2

NGROK_URL=$(curl -s http://127.0.0.1:4040/api/tunnels | grep -o 'https://[^"]*\.ngrok-free\.app' | head -n 1)

echo ""
echo "======================================"
echo "✅ ВСЕ ГОТОВО!"
echo "======================================"
echo ""
echo "🌐 Публичный URL:"
echo "   $NGROK_URL"
echo ""
echo "🔧 Локальный сервер:"
echo "   http://localhost:8080"
echo ""
echo "📊 Ngrok Web Interface:"
echo "   http://127.0.0.1:4040"
echo ""
echo "======================================"
echo "📝 Быстрое тестирование:"
echo "======================================"
echo ""
echo "# Health check:"
echo "curl $NGROK_URL/health"
echo ""
echo "# Initialize MCP:"
echo "curl -X POST $NGROK_URL/mcp \\"
echo "  -H 'Content-Type: application/json' \\"
echo "  -d '{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"initialize\",\"params\":{}}'"
echo ""
echo "# List branches:"
echo "curl -X POST $NGROK_URL/mcp \\"
echo "  -H 'Content-Type: application/json' \\"
echo "  -d '{\"jsonrpc\":\"2.0\",\"id\":2,\"method\":\"tools/call\",\"params\":{\"name\":\"list_branches\",\"arguments\":{\"owner\":\"kotlin\",\"repo\":\"kotlinx.coroutines\"}}}'"
echo ""
echo "======================================"
echo "📋 Логи:"
echo "======================================"
echo ""
echo "  MCP сервер: tail -f mcp_server.log"
echo "  Ngrok Web UI: http://127.0.0.1:4040"
echo ""
echo "======================================"
echo "🛑 Для остановки нажмите Ctrl+C"
echo "======================================"
echo ""

# Ожидание завершения
wait $SERVER_PID
