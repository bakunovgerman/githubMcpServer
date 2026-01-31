package org.example

import io.ktor.serialization.kotlinx.json.*
import io.ktor.server.application.*
import io.ktor.server.engine.*
import io.ktor.server.netty.*
import io.ktor.server.plugins.contentnegotiation.*
import io.ktor.server.request.*
import io.ktor.server.response.*
import io.ktor.server.routing.*
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.Json
import org.example.mcp.JsonRpcRequest
import org.example.mcp.McpServer
import org.slf4j.LoggerFactory
import kotlin.system.exitProcess

private val logger = LoggerFactory.getLogger("Main")

fun main(args: Array<String>) {
    val mode = args.firstOrNull() ?: "stdio"
    val githubToken = System.getenv("GITHUB_TOKEN")

    if (githubToken == null) {
        logger.warn("GITHUB_TOKEN environment variable not set. API rate limits will apply.")
    }

    when (mode) {
        "stdio" -> runStdioMode(githubToken)
        "http" -> runHttpMode(githubToken)
        else -> {
            println("Usage: java -jar app.jar [stdio|http]")
            exitProcess(1)
        }
    }
}

fun runStdioMode(githubToken: String?) {
    logger.info("Starting MCP server in STDIO mode...")
    val mcpServer = McpServer(githubToken)
    val json = Json {
        ignoreUnknownKeys = true
        prettyPrint = false
    }

    runBlocking {
        try {
            // Read from stdin line by line
            while (true) {
                val line = readLine() ?: break
                
                if (line.isBlank()) continue

                try {
                    logger.debug("Received: $line")
                    val request = json.decodeFromString<JsonRpcRequest>(line)
                    val response = mcpServer.handleRequest(request)
                    val responseJson = json.encodeToString(
                        kotlinx.serialization.serializer(),
                        response
                    )
                    
                    println(responseJson)
                    System.out.flush()
                    logger.debug("Sent: $responseJson")
                } catch (e: Exception) {
                    logger.error("Error processing request: $line", e)
                    System.err.println("Error: ${e.message}")
                }
            }
        } finally {
            mcpServer.close()
        }
    }
}

fun runHttpMode(githubToken: String?) {
    logger.info("Starting MCP server in HTTP mode...")
    val mcpServer = McpServer(githubToken)

    embeddedServer(Netty, port = 8080, host = "0.0.0.0") {
        install(ContentNegotiation) {
            json(Json {
                ignoreUnknownKeys = true
                prettyPrint = true
            })
        }

        routing {
            get("/") {
                call.respondText(
                    """
                    GitHub MCP Server is running!
                    
                    Send POST requests to /mcp with JSON-RPC 2.0 format.
                    
                    Example:
                    POST /mcp
                    {
                      "jsonrpc": "2.0",
                      "id": 1,
                      "method": "initialize",
                      "params": {}
                    }
                    """.trimIndent()
                )
            }

            get("/health") {
                call.respondText("OK")
            }

            post("/mcp") {
                try {
                    val request = call.receive<JsonRpcRequest>()
                    val response = mcpServer.handleRequest(request)
                    call.respond(response)
                } catch (e: Exception) {
                    logger.error("Error handling HTTP request", e)
                    call.respondText("Error: ${e.message}", status = io.ktor.http.HttpStatusCode.InternalServerError)
                }
            }
        }
    }.start(wait = true)
}