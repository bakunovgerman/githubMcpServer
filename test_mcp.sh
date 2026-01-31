#!/bin/bash

# Test script for GitHub MCP Server
# Usage: ./test_mcp.sh

set -e

echo "=== Testing GitHub MCP Server ==="
echo ""

BASE_URL="http://localhost:8080"

# Check if server is running
if ! curl -s "${BASE_URL}/health" > /dev/null; then
    echo "❌ Server is not running on ${BASE_URL}"
    echo "Please start the server with: ./gradlew run --args=\"http\""
    exit 1
fi

echo "✅ Server is running"
echo ""

# Test 1: Initialize
echo "Test 1: Initialize"
RESPONSE=$(curl -s -X POST "${BASE_URL}/mcp" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "initialize"
  }')
echo "$RESPONSE" | jq .
echo ""

# Test 2: List tools
echo "Test 2: List tools"
RESPONSE=$(curl -s -X POST "${BASE_URL}/mcp" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/list"
  }')
echo "$RESPONSE" | jq .
echo ""

# Test 3: Get default branch (kotlin/kotlinx.coroutines)
echo "Test 3: Get default branch for kotlin/kotlinx.coroutines"
RESPONSE=$(curl -s -X POST "${BASE_URL}/mcp" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 3,
    "method": "tools/call",
    "params": {
      "name": "get_default_branch",
      "arguments": {
        "owner": "kotlin",
        "repo": "kotlinx.coroutines"
      }
    }
  }')
echo "$RESPONSE" | jq .
echo ""

# Test 4: List branches (kotlin/kotlinx.coroutines)
echo "Test 4: List branches for kotlin/kotlinx.coroutines"
RESPONSE=$(curl -s -X POST "${BASE_URL}/mcp" \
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
echo "$RESPONSE" | jq .
echo ""

echo "=== All tests completed ==="
