# 📤 Руководство по публикации GitHub MCP Server

## 🔒 ШАГ 0: БЕЗОПАСНОСТЬ (ВАЖНО!)

### ⚠️ Если вы случайно закоммитили токен

**Если токен попал в Git историю:**

1. **Немедленно отзовите токен:**
   - Перейдите: https://github.com/settings/tokens
   - Найдите ваш токен
   - Нажмите **Delete** или **Revoke**

2. **Создайте новый токен:**
   - https://github.com/settings/tokens/new
   - Выберите права: `public_repo` или `repo`
   - Сохраните в безопасном месте (менеджер паролей)

3. **Очистите Git историю** (если токен был закоммичен):
   ```bash
   # ВНИМАНИЕ: Это переписывает историю Git!
   git filter-branch --force --index-filter \
     "git rm --cached --ignore-unmatch src/main/kotlin/Main.kt" \
     --prune-empty --tag-name-filter cat -- --all
   
   # Или используйте более современный инструмент
   git filter-repo --path src/main/kotlin/Main.kt --invert-paths
   ```

4. **Никогда больше не добавляйте токены в код!**

---

## 📋 Подготовка к публикации

### 1. Проверьте .gitignore

Убедитесь, что `.gitignore` содержит:

```gitignore
# Environment variables
.env
.env.local

# Build artifacts
build/
.gradle/

# IDE
.idea/
*.iml
```

### 2. Создайте README для пользователей

Убедитесь, что `README.md` содержит инструкции по настройке токена через переменные окружения.

### 3. Проверьте, что токенов нет в коде

```bash
# Поиск потенциальных токенов в коде
grep -r "ghp_" src/
grep -r "github_pat_" src/

# Не должно быть результатов!
```

---

## 🚀 Публикация на GitHub

### Вариант 1: Через GitHub Desktop (проще)

1. **Скачайте GitHub Desktop:**
   - https://desktop.github.com/

2. **Откройте проект:**
   - File → Add Local Repository
   - Выберите `/Users/germanbakunov/Desktop/githubMcp`

3. **Создайте репозиторий:**
   - Repository → Push to GitHub
   - Выберите имя и видимость (Public/Private)

4. **Опубликуйте:**
   - Нажмите "Publish repository"

### Вариант 2: Через командную строку (рекомендуется)

#### Шаг 1: Инициализация Git

```bash
cd /Users/germanbakunov/Desktop/githubMcp

# Инициализация (если еще не сделано)
git init

# Проверьте, что нет токенов в коде!
grep -r "ghp_" .
```

#### Шаг 2: Создайте репозиторий на GitHub

1. Перейдите на https://github.com/new
2. Введите имя: `github-mcp-server` или `githubMcp`
3. Описание: "MCP server for GitHub API integration (Kotlin + Ktor)"
4. Выберите **Public** (если хотите поделиться) или **Private**
5. **НЕ** добавляйте README, .gitignore, LICENSE (они уже есть)
6. Нажмите "Create repository"

#### Шаг 3: Коммит и пуш

```bash
# Добавьте все файлы
git add .

# Проверьте, что будет закоммичено
git status

# ВАЖНО: Убедитесь, что в списке нет файлов с токенами!

# Создайте коммит
git commit -m "Initial commit: GitHub MCP Server v1.0.0

- MCP server implementation in Kotlin
- GitHub API integration with branches support
- STDIO and HTTP modes
- Complete documentation"

# Добавьте remote (замените на ваш URL)
git remote add origin https://github.com/YOUR_USERNAME/github-mcp-server.git

# Отправьте на GitHub
git push -u origin master
# или
git push -u origin main
```

---

## 📦 Публикация релиза

### 1. Создайте JAR файл

```bash
./gradlew build
```

JAR будет в `build/libs/githubMcp-1.0-SNAPSHOT.jar`

### 2. Создайте релиз на GitHub

1. Перейдите в ваш репозиторий
2. Нажмите **Releases** → **Create a new release**
3. Тег: `v1.0.0`
4. Название: `GitHub MCP Server v1.0.0`
5. Описание:
   ```markdown
   ## GitHub MCP Server v1.0.0
   
   Initial release of GitHub MCP Server - Kotlin implementation of Model Context Protocol for GitHub API.
   
   ### Features
   - List branches in any GitHub repository
   - Get default branch information
   - STDIO mode for MCP clients (Claude Desktop)
   - HTTP mode for testing
   - GitHub token support
   
   ### Installation
   
   Download the JAR file and configure as MCP server.
   See [README.md](README.md) for detailed instructions.
   
   ### Requirements
   - Java 24+
   - GitHub Personal Access Token (optional but recommended)
   ```
6. Прикрепите файл: `githubMcp-1.0-SNAPSHOT.jar`
7. Нажмите **Publish release**

---

## 🌐 Альтернативные способы публикации

### GitLab

```bash
git remote add gitlab https://gitlab.com/YOUR_USERNAME/github-mcp-server.git
git push -u gitlab master
```

### Bitbucket

```bash
git remote add bitbucket https://bitbucket.org/YOUR_USERNAME/github-mcp-server.git
git push -u bitbucket master
```

### Самостоятельный Git сервер

```bash
git remote add myserver ssh://user@myserver.com/path/to/repo.git
git push -u myserver master
```

---

## 📢 Публикация в MCP Registry (опционально)

Если хотите добавить в официальный MCP Registry:

1. Перейдите: https://github.com/modelcontextprotocol/servers
2. Форкните репозиторий
3. Добавьте ваш сервер в список
4. Создайте Pull Request

---

## 🎯 Рекомендации после публикации

### 1. Добавьте GitHub Actions для CI/CD

Создайте `.github/workflows/build.yml`:

```yaml
name: Build and Test

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up JDK 24
      uses: actions/setup-java@v3
      with:
        java-version: '24'
        distribution: 'temurin'
    
    - name: Build with Gradle
      run: ./gradlew build
    
    - name: Upload JAR
      uses: actions/upload-artifact@v3
      with:
        name: githubMcp-jar
        path: build/libs/*.jar
```

### 2. Добавьте badges в README

```markdown
![Build Status](https://github.com/YOUR_USERNAME/github-mcp-server/workflows/Build%20and%20Test/badge.svg)
![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Kotlin](https://img.shields.io/badge/kotlin-2.2.21-purple.svg)
```

### 3. Создайте CONTRIBUTING.md

Добавьте инструкции для контрибьюторов.

### 4. Настройте GitHub Issues

Создайте шаблоны для bug reports и feature requests.

---

## 📊 Мониторинг

После публикации:
- ⭐ Отслеживайте stars
- 🐛 Отвечайте на issues
- 🔄 Принимайте pull requests
- 📝 Обновляйте документацию

---

## 🔐 Checklist перед публикацией

- [ ] Токены удалены из кода
- [ ] Токены добавлены в .gitignore
- [ ] README.md обновлен
- [ ] Проект собирается без ошибок
- [ ] Тесты проходят
- [ ] .gitignore настроен
- [ ] LICENSE добавлена
- [ ] Документация полная
- [ ] Примеры работают
- [ ] Git history не содержит секретов

---

## 🆘 Помощь

Если что-то пошло не так:

### Проблема: Случайно запушил токен

**Решение:**
1. Немедленно отзовите токен на GitHub
2. Очистите Git историю (см. выше)
3. Force push (осторожно!): `git push --force`

### Проблема: Не могу запушить

**Решение:**
```bash
# Проверьте remote
git remote -v

# Обновите URL если нужно
git remote set-url origin https://github.com/YOUR_USERNAME/github-mcp-server.git

# Попробуйте снова
git push -u origin main
```

### Проблема: Конфликты в Git

**Решение:**
```bash
# Получите изменения
git pull origin main --rebase

# Разрешите конфликты
# Затем продолжите
git rebase --continue
```

---

## 🎉 Готово!

После публикации ваш MCP сервер будет доступен для:
- Использования другими разработчиками
- Интеграции с Claude Desktop
- Расширения функциональности сообществом

**URL вашего проекта:**
```
https://github.com/YOUR_USERNAME/github-mcp-server
```

Поделитесь им! 🚀
