#!/bin/bash

# Скрипт для публикации GitHub MCP Server

set -e  # Остановка при ошибках

echo "🚀 GitHub MCP Server - Публикация проекта"
echo "=========================================="
echo ""

# Проверка безопасности
echo "🔒 Шаг 1: Проверка безопасности..."
echo ""

# Поиск токенов в коде
if grep -r "ghp_" src/ 2>/dev/null; then
    echo "❌ ОШИБКА: Найдены GitHub токены в коде!"
    echo "   Удалите все токены перед публикацией!"
    exit 1
fi

if grep -r "github_pat_" src/ 2>/dev/null; then
    echo "❌ ОШИБКА: Найдены GitHub токены в коде!"
    echo "   Удалите все токены перед публикацией!"
    exit 1
fi

echo "✅ Токенов в коде не найдено"
echo ""

# Проверка сборки
echo "🔨 Шаг 2: Сборка проекта..."
echo ""

./gradlew build

if [ $? -eq 0 ]; then
    echo "✅ Проект успешно собран"
else
    echo "❌ Ошибка сборки"
    exit 1
fi
echo ""

# Git инициализация
echo "📦 Шаг 3: Подготовка Git..."
echo ""

if [ ! -d ".git" ]; then
    echo "Инициализация Git репозитория..."
    git init
    echo "✅ Git инициализирован"
else
    echo "✅ Git репозиторий уже существует"
fi
echo ""

# Git status
echo "📋 Статус Git:"
git status
echo ""

# Запрос подтверждения
read -p "❓ Продолжить публикацию? (y/n): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Публикация отменена"
    exit 0
fi
echo ""

# Git add
echo "➕ Добавление файлов..."
git add .
echo "✅ Файлы добавлены"
echo ""

# Git commit
read -p "📝 Введите сообщение коммита (Enter для стандартного): " COMMIT_MESSAGE

if [ -z "$COMMIT_MESSAGE" ]; then
    COMMIT_MESSAGE="Initial commit: GitHub MCP Server v1.0.0

- MCP server implementation in Kotlin
- GitHub API integration with branches support
- STDIO and HTTP modes
- Complete documentation"
fi

git commit -m "$COMMIT_MESSAGE"
echo "✅ Коммит создан"
echo ""

# Git remote
echo "🌐 Настройка remote..."
echo ""
echo "Перейдите на https://github.com/new и создайте новый репозиторий"
echo ""
read -p "Введите URL репозитория (например: https://github.com/username/repo.git): " REPO_URL

if [ -z "$REPO_URL" ]; then
    echo "❌ URL не указан"
    exit 1
fi

# Проверка существующего remote
if git remote | grep -q "origin"; then
    echo "Remote 'origin' уже существует, обновляем..."
    git remote set-url origin "$REPO_URL"
else
    echo "Добавление remote 'origin'..."
    git remote add origin "$REPO_URL"
fi

echo "✅ Remote настроен: $REPO_URL"
echo ""

# Определение ветки
BRANCH=$(git branch --show-current)
if [ -z "$BRANCH" ]; then
    BRANCH="main"
    git branch -M main
fi

echo "📤 Публикация на GitHub..."
echo "Ветка: $BRANCH"
echo ""

# Git push
git push -u origin "$BRANCH"

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 Успешно опубликовано!"
    echo ""
    echo "📍 Ваш проект:"
    echo "   $REPO_URL"
    echo ""
    echo "📋 Следующие шаги:"
    echo "   1. Создайте релиз на GitHub"
    echo "   2. Прикрепите JAR файл из build/libs/"
    echo "   3. Добавьте badges в README"
    echo "   4. Настройте GitHub Actions (опционально)"
    echo ""
    echo "📚 Подробнее: PUBLISH_GUIDE.md"
else
    echo ""
    echo "❌ Ошибка при публикации"
    echo "   Проверьте URL и права доступа"
    exit 1
fi
