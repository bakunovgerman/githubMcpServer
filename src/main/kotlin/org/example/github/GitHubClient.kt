package org.example.github

import io.ktor.client.*
import io.ktor.client.call.*
import io.ktor.client.engine.cio.*
import io.ktor.client.plugins.contentnegotiation.*
import io.ktor.client.plugins.logging.*
import io.ktor.client.request.*
import io.ktor.http.*
import io.ktor.serialization.kotlinx.json.*
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

@Serializable
data class GitHubBranch(
    val name: String,
    val commit: GitHubCommit,
    val protected: Boolean
)

@Serializable
data class GitHubCommit(
    val sha: String,
    val url: String
)

class GitHubClient(private val token: String? = null) {
    private val client = HttpClient(CIO) {
        install(ContentNegotiation) {
            json(Json {
                ignoreUnknownKeys = true
                prettyPrint = true
            })
        }
        install(Logging) {
            logger = Logger.DEFAULT
            level = LogLevel.INFO
        }
    }

    suspend fun getBranches(owner: String, repo: String): List<GitHubBranch> {
        val response = client.get("https://api.github.com/repos/$owner/$repo/branches") {
            headers {
                append(HttpHeaders.Accept, "application/vnd.github.v3+json")
                append(HttpHeaders.UserAgent, "MCP-GitHub-Server")
                token?.let {
                    append(HttpHeaders.Authorization, "Bearer $it")
                }
            }
        }

        return if (response.status.isSuccess()) {
            response.body<List<GitHubBranch>>()
        } else {
            throw Exception("GitHub API error: ${response.status}")
        }
    }

    suspend fun getDefaultBranch(owner: String, repo: String): String {
        val response = client.get("https://api.github.com/repos/$owner/$repo") {
            headers {
                append(HttpHeaders.Accept, "application/vnd.github.v3+json")
                append(HttpHeaders.UserAgent, "MCP-GitHub-Server")
                token?.let {
                    append(HttpHeaders.Authorization, "Bearer $it")
                }
            }
        }

        return if (response.status.isSuccess()) {
            @Serializable
            data class RepoInfo(val default_branch: String)
            response.body<RepoInfo>().default_branch
        } else {
            throw Exception("GitHub API error: ${response.status}")
        }
    }

    fun close() {
        client.close()
    }
}
