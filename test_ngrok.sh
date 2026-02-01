#!/bin/bash

# Скрипт для тестирования MCP сервера через Ngrok
# Использование: ./test_ngrok.sh https://your-ngrok-url.ngrok-free.app

if [ -z "$1" ]; then
    echo "Использование: ./test_ngrok.sh https://your-ngrok-url.ngrok-free.app"
    echo ""
    echo "Получите Ngrok URL после запуска ./start_ngrok.sh"
    exit 1
fi

NGROK_URL="$1"

echo "🧪 Тестирование MCP сервера через Ngrok"
echo "URL: $NGROK_URL"
echo "=========================================="
echo ""

# Test 1: Health check
echo "1️⃣  Health Check..."
HEALTH=$(curl -s -w "\n%{http_code}" "$NGROK_URL/health")
STATUS_CODE=$(echo "$HEALTH" | tail -n 1)
BODY=$(echo "$HEALTH" | sed '$d')

if [ "$STATUS_CODE" = "200" ]; then
    echo "   ✅ OK - $BODY"
else
    echo "   ❌ FAILED - Status: $STATUS_CODE"
    echo "   Response: $BODY"
fi
echo ""

# Test 2: Root endpoint
echo "2️⃣  Root Endpoint..."
ROOT=$(curl -s -w "\n%{http_code}" "$NGROK_URL/")
STATUS_CODE=$(echo "$ROOT" | tail -n 1)

if [ "$STATUS_CODE" = "200" ]; then
    echo "   ✅ OK"
else
    echo "   ❌ FAILED - Status: $STATUS_CODE"
fi
echo ""

# Test 3: Initialize
echo "3️⃣  MCP Initialize..."
INIT_RESPONSE=$(curl -s -X POST "$NGROK_URL/mcp" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "initialize",
    "params": {}
  }')

if echo "$INIT_RESPONSE" | grep -q "protocolVersion"; then
    echo "   ✅ OK"
    echo "$INIT_RESPONSE" | jq '.' 2>/dev/null || echo "$INIT_RESPONSE"
else
    echo "   ❌ FAILED"
    echo "   $INIT_RESPONSE"
fi
echo ""

# Test 4: Tools list
echo "4️⃣  MCP Tools List..."
TOOLS_RESPONSE=$(curl -s -X POST "$NGROK_URL/mcp" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/list",
    "params": {}
  }')

if echo "$TOOLS_RESPONSE" | grep -q "list_branches"; then
    echo "   ✅ OK"
    echo "$TOOLS_RESPONSE" | jq '.result.tools[].name' 2>/dev/null || echo "$TOOLS_RESPONSE"
else
    echo "   ❌ FAILED"
    echo "   $TOOLS_RESPONSE"
fi
echo ""

# Test 5: Get default branch
echo "5️⃣  Tool Call: get_default_branch (facebook/react)..."
BRANCH_RESPONSE=$(curl -s -X POST "$NGROK_URL/mcp" \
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
  }')

if echo "$BRANCH_RESPONSE" | grep -q "Default branch"; then
    echo "   ✅ OK"
    echo "$BRANCH_RESPONSE" | jq '.result.content[0].text' 2>/dev/null || echo "$BRANCH_RESPONSE"
else
    echo "   ❌ FAILED"
    echo "   $BRANCH_RESPONSE"
fi
echo ""

# Test 6: List branches
echo "6️⃣  Tool Call: list_branches (kotlin/kotlinx.coroutines)..."
BRANCHES_RESPONSE=$(curl -s -X POST "$NGROK_URL/mcp" \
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
  }')

if echo "$BRANCHES_RESPONSE" | grep -q "Branches in"; then
    echo "   ✅ OK"
    echo "$BRANCHES_RESPONSE" | jq '.result.content[0].text' 2>/dev/null || echo "$BRANCHES_RESPONSE"
else
    echo "   ❌ FAILED"
    echo "   $BRANCHES_RESPONSE"
fi
echo ""

echo "=========================================="
echo "✅ Тестирование завершено!"
echo "=========================================="
echo ""
echo "📊 Для просмотра детальной статистики:"
echo "   http://127.0.0.1:4040"
echo ""
