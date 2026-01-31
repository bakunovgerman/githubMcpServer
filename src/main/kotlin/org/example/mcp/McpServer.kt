package org.example.mcp

import kotlinx.serialization.json.*
import org.example.github.GitHubClient
import org.slf4j.LoggerFactory

class McpServer(private val githubToken: String? = null) {
    private val logger = LoggerFactory.getLogger(McpServer::class.java)
    private val githubClient = GitHubClient(githubToken)
    private val json = Json { 
        ignoreUnknownKeys = true 
        prettyPrint = true
    }

    suspend fun handleRequest(request: JsonRpcRequest): JsonRpcResponse {
        logger.info("Received request: method=${request.method}, id=${request.id}")

        return try {
            when (request.method) {
                "initialize" -> handleInitialize(request)
                "tools/list" -> handleToolsList(request)
                "tools/call" -> handleToolCall(request)
                "ping" -> handlePing(request)
                else -> createErrorResponse(
                    request.id,
                    -32601,
                    "Method not found: ${request.method}"
                )
            }
        } catch (e: Exception) {
            logger.error("Error handling request", e)
            createErrorResponse(
                request.id,
                -32603,
                "Internal error: ${e.message}"
            )
        }
    }

    private fun handleInitialize(request: JsonRpcRequest): JsonRpcResponse {
        val result = InitializeResult(
            protocolVersion = "2024-11-05",
            capabilities = ServerCapabilities(
                tools = ToolsCapability(listChanged = false)
            ),
            serverInfo = ServerInfo(
                name = "github-mcp-server",
                version = "1.0.0"
            )
        )

        return JsonRpcResponse(
            id = request.id,
            result = json.encodeToJsonElement(result)
        )
    }

    private fun handleToolsList(request: JsonRpcRequest): JsonRpcResponse {
        val tools = listOf(
            Tool(
                name = "list_branches",
                description = "Lists all branches in a GitHub repository. Returns branch names, commit SHAs, and protection status.",
                inputSchema = buildJsonObject {
                    put("type", "object")
                    putJsonObject("properties") {
                        putJsonObject("owner") {
                            put("type", "string")
                            put("description", "Repository owner (username or organization)")
                        }
                        putJsonObject("repo") {
                            put("type", "string")
                            put("description", "Repository name")
                        }
                    }
                    putJsonArray("required") {
                        add("owner")
                        add("repo")
                    }
                }
            ),
            Tool(
                name = "get_default_branch",
                description = "Gets the default branch name for a GitHub repository.",
                inputSchema = buildJsonObject {
                    put("type", "object")
                    putJsonObject("properties") {
                        putJsonObject("owner") {
                            put("type", "string")
                            put("description", "Repository owner (username or organization)")
                        }
                        putJsonObject("repo") {
                            put("type", "string")
                            put("description", "Repository name")
                        }
                    }
                    putJsonArray("required") {
                        add("owner")
                        add("repo")
                    }
                }
            )
        )

        val result = ToolsList(tools = tools)

        return JsonRpcResponse(
            id = request.id,
            result = json.encodeToJsonElement(result)
        )
    }

    private suspend fun handleToolCall(request: JsonRpcRequest): JsonRpcResponse {
        val params = request.params ?: return createErrorResponse(
            request.id,
            -32602,
            "Invalid params: params is required"
        )

        val toolName = params["name"]?.jsonPrimitive?.content ?: return createErrorResponse(
            request.id,
            -32602,
            "Invalid params: name is required"
        )

        val arguments = params["arguments"]?.jsonObject ?: return createErrorResponse(
            request.id,
            -32602,
            "Invalid params: arguments is required"
        )

        val result = when (toolName) {
            "list_branches" -> handleListBranches(arguments)
            "get_default_branch" -> handleGetDefaultBranch(arguments)
            else -> CallToolResult(
                content = listOf(TextContent(text = "Unknown tool: $toolName")),
                isError = true
            )
        }

        return JsonRpcResponse(
            id = request.id,
            result = json.encodeToJsonElement(result)
        )
    }

    private suspend fun handleListBranches(arguments: JsonObject): CallToolResult {
        return try {
            val owner = arguments["owner"]?.jsonPrimitive?.content
                ?: return CallToolResult(
                    content = listOf(TextContent(text = "Missing required argument: owner")),
                    isError = true
                )

            val repo = arguments["repo"]?.jsonPrimitive?.content
                ?: return CallToolResult(
                    content = listOf(TextContent(text = "Missing required argument: repo")),
                    isError = true
                )

            logger.info("Fetching branches for $owner/$repo")
            val branches = githubClient.getBranches(owner, repo)

            val branchesText = buildString {
                appendLine("Branches in $owner/$repo:")
                appendLine()
                branches.forEach { branch ->
                    appendLine("- ${branch.name}")
                    appendLine("  Commit: ${branch.commit.sha}")
                    appendLine("  Protected: ${branch.protected}")
                    appendLine()
                }
                appendLine("Total: ${branches.size} branch(es)")
            }

            CallToolResult(
                content = listOf(TextContent(text = branchesText)),
                isError = false
            )
        } catch (e: Exception) {
            logger.error("Error fetching branches", e)
            CallToolResult(
                content = listOf(TextContent(text = "Error: ${e.message}")),
                isError = true
            )
        }
    }

    private suspend fun handleGetDefaultBranch(arguments: JsonObject): CallToolResult {
        return try {
            val owner = arguments["owner"]?.jsonPrimitive?.content
                ?: return CallToolResult(
                    content = listOf(TextContent(text = "Missing required argument: owner")),
                    isError = true
                )

            val repo = arguments["repo"]?.jsonPrimitive?.content
                ?: return CallToolResult(
                    content = listOf(TextContent(text = "Missing required argument: repo")),
                    isError = true
                )

            logger.info("Fetching default branch for $owner/$repo")
            val defaultBranch = githubClient.getDefaultBranch(owner, repo)

            CallToolResult(
                content = listOf(TextContent(text = "Default branch: $defaultBranch")),
                isError = false
            )
        } catch (e: Exception) {
            logger.error("Error fetching default branch", e)
            CallToolResult(
                content = listOf(TextContent(text = "Error: ${e.message}")),
                isError = true
            )
        }
    }

    private fun handlePing(request: JsonRpcRequest): JsonRpcResponse {
        return JsonRpcResponse(
            id = request.id,
            result = buildJsonObject {
                put("status", "pong")
            }
        )
    }

    private fun createErrorResponse(id: JsonElement?, code: Int, message: String): JsonRpcResponse {
        return JsonRpcResponse(
            id = id,
            error = JsonRpcError(code = code, message = message)
        )
    }

    fun close() {
        githubClient.close()
    }
}
