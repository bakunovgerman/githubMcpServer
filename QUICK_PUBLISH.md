# 🚀 Быстрая публикация на GitHub

## ⚠️ СНАЧАЛА: Безопасность токена!

**Ваш токен был в коде! Немедленно:**

1. **Отзовите токен**: https://github.com/settings/tokens
   - Найдите: `***REMOVED***`
   - Нажмите **Delete**

2. **Создайте новый токен**: https://github.com/settings/tokens/new
   - Права: `public_repo` или `repo`
   - Сохраните в безопасном месте

3. **Установите через переменную окружения:**
   ```bash
   export GITHUB_TOKEN=ваш_новый_токен
   ```

✅ **Токен уже удален из кода!** Проверьте:
```bash
grep -r "ghp_" src/
# Не должно быть результатов
```

---

## 📦 Публикация за 5 минут

### Вариант 1: Автоматический скрипт (проще)

```bash
cd /Users/germanbakunov/Desktop/githubMcp
./publish.sh
```

Скрипт автоматически:
- ✅ Проверит отсутствие токенов
- ✅ Соберет проект
- ✅ Инициализирует Git
- ✅ Создаст коммит
- ✅ Запушит на GitHub

### Вариант 2: Вручную (шаг за шагом)

#### 1. Проверка безопасности
```bash
cd /Users/germanbakunov/Desktop/githubMcp

# Проверьте отсутствие токенов
grep -r "ghp_" .
grep -r "github_pat_" .

# Должно быть пусто!
```

#### 2. Создайте репозиторий на GitHub

1. Перейдите: https://github.com/new
2. Имя: `github-mcp-server`
3. Описание: `MCP server for GitHub API (Kotlin + Ktor)`
4. Видимость: **Public** или **Private**
5. **НЕ добавляйте** README, .gitignore, LICENSE
6. **Create repository**

#### 3. Инициализация Git

```bash
# Инициализация (если еще нет)
git init

# Добавьте все файлы
git add .

# Проверьте что будет добавлено
git status

# ВАЖНО: убедитесь что нет .env файлов!
```

#### 4. Коммит

```bash
git commit -m "Initial commit: GitHub MCP Server v1.0.0

- MCP server implementation in Kotlin
- GitHub API integration
- STDIO and HTTP modes
- Complete documentation"
```

#### 5. Пуш на GitHub

```bash
# Замените YOUR_USERNAME на ваш username
git remote add origin https://github.com/YOUR_USERNAME/github-mcp-server.git

# Отправьте код
git branch -M main
git push -u origin main
```

---

## 📦 Создание релиза

### 1. Соберите JAR
```bash
./gradlew build
```

JAR файл: `build/libs/githubMcp-1.0-SNAPSHOT.jar`

### 2. Создайте релиз на GitHub

1. В репозитории: **Releases** → **Create a new release**
2. Tag: `v1.0.0`
3. Title: `GitHub MCP Server v1.0.0`
4. Описание:
   ```
   Initial release - MCP server for GitHub API integration
   
   Features:
   - List branches in GitHub repositories
   - Get default branch information
   - STDIO mode for Claude Desktop
   - HTTP mode for testing
   ```
5. Прикрепите JAR файл
6. **Publish release**

---

## 🎯 После публикации

### Поделитесь проектом

```bash
# URL вашего проекта:
https://github.com/YOUR_USERNAME/github-mcp-server

# Поделитесь:
# - В Twitter/X
# - В Reddit (r/kotlin, r/programming)
# - В Telegram каналах
# - В Discord серверах
```

### Добавьте badges в README

В начало `README.md`:
```markdown
![Build](https://img.shields.io/badge/build-passing-brightgreen)
![Kotlin](https://img.shields.io/badge/kotlin-2.2.21-purple)
![License](https://img.shields.io/badge/license-MIT-blue)
![MCP](https://img.shields.io/badge/MCP-2024--11--05-orange)
```

### Настройте темы (topics) на GitHub

В репозитории → Settings → Topics:
- `mcp`
- `model-context-protocol`
- `github-api`
- `kotlin`
- `ktor`
- `claude`
- `ai-tools`

---

## 🔍 Проверка после публикации

```bash
# 1. Клонируйте репозиторий в другую папку
cd /tmp
git clone https://github.com/YOUR_USERNAME/github-mcp-server.git
cd github-mcp-server

# 2. Убедитесь что токенов нет
grep -r "ghp_" .
grep -r "github_pat_" .

# 3. Соберите проект
./gradlew build

# 4. Запустите
export GITHUB_TOKEN=ваш_токен
./gradlew run --args="http"

# Если все работает - отлично! 🎉
```

---

## 🆘 Проблемы?

### Ошибка: Permission denied
```bash
# Настройте SSH ключи или используйте Personal Access Token
git remote set-url origin https://YOUR_TOKEN@github.com/YOUR_USERNAME/github-mcp-server.git
```

### Ошибка: Repository not found
```bash
# Проверьте URL
git remote -v

# Обновите если нужно
git remote set-url origin https://github.com/CORRECT_USERNAME/github-mcp-server.git
```

### В Git истории остался токен
См. `SECURITY.md` → "Что делать, если токен утек"

---

## 📚 Дополнительная информация

- **Полная инструкция**: `PUBLISH_GUIDE.md`
- **Безопасность**: `SECURITY.md`
- **Документация**: `README.md`, `README.ru.md`

---

## ✅ Checklist

- [ ] Токен отозван и создан новый
- [ ] Токен удален из кода
- [ ] Проект собирается (`./gradlew build`)
- [ ] Репозиторий создан на GitHub
- [ ] Код запушен
- [ ] Релиз создан с JAR файлом
- [ ] README обновлен (если нужно)
- [ ] Topics добавлены на GitHub

---

## 🎉 Готово!

Теперь ваш MCP сервер доступен публично и может использоваться с Claude Desktop!

**Следующие шаги:**
1. Поделитесь проектом в соцсетях
2. Добавьте в MCP Registry (опционально)
3. Отвечайте на Issues и Pull Requests
4. Развивайте функциональность

Удачи! 🚀
