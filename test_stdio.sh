#!/bin/bash

# Test script for GitHub MCP Server in STDIO mode
# Usage: ./test_stdio.sh

echo "=== Testing GitHub MCP Server (STDIO mode) ==="
echo ""

# Create a temporary file with test requests
cat > /tmp/mcp_test_requests.txt << 'EOF'
{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}
{"jsonrpc":"2.0","id":2,"method":"tools/list"}
{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"get_default_branch","arguments":{"owner":"kotlin","repo":"kotlinx.coroutines"}}}
{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"list_branches","arguments":{"owner":"kotlin","repo":"kotlinx.coroutines"}}}
EOF

echo "Test requests prepared in /tmp/mcp_test_requests.txt"
echo ""
echo "Starting server and sending test requests..."
echo "Note: Make sure GITHUB_TOKEN is set if you want to avoid rate limits"
echo ""

# Run the server with test input
./gradlew run --args="stdio" < /tmp/mcp_test_requests.txt

# Cleanup
rm /tmp/mcp_test_requests.txt

echo ""
echo "=== Test completed ==="
