# 🔒 Безопасность

## ⚠️ КРИТИЧЕСКИ ВАЖНО: Работа с токенами

### Никогда не добавляйте токены в код!

**❌ ПЛОХО:**
```kotlin
val githubToken = "***REMOVED***"
```

**✅ ХОРОШО:**
```kotlin
val githubToken = System.getenv("GITHUB_TOKEN")
```

### Почему это опасно?

1. **Публичный доступ**: Если репозиторий публичный, токен увидит весь мир
2. **Git история**: Даже если удалить токен позже, он останется в Git истории
3. **Автоматическое сканирование**: GitHub автоматически сканирует токены и отзывает их
4. **Несанкционированный доступ**: Злоумышленники могут использовать токен от вашего имени

## 🛡️ Правильная работа с токенами

### Метод 1: Переменные окружения (рекомендуется)

**Локальная разработка:**
```bash
export GITHUB_TOKEN=your_token_here
```

**Для постоянного использования (добавьте в ~/.zshrc или ~/.bashrc):**
```bash
echo 'export GITHUB_TOKEN=your_token_here' >> ~/.zshrc
source ~/.zshrc
```

**Для одного запуска:**
```bash
GITHUB_TOKEN=your_token_here ./gradlew run --args="stdio"
```

### Метод 2: .env файл (для локальной разработки)

1. Создайте файл `.env`:
```bash
GITHUB_TOKEN=your_token_here
```

2. Добавьте `.env` в `.gitignore` (уже добавлено!)

3. Загрузите перед запуском:
```bash
source .env
./gradlew run
```

**ВАЖНО**: `.env` файл никогда не должен попадать в Git!

### Метод 3: Менеджер секретов

**macOS Keychain:**
```bash
# Сохранение
security add-generic-password -a ${USER} -s github_token -w your_token_here

# Получение
GITHUB_TOKEN=$(security find-generic-password -a ${USER} -s github_token -w)
```

**Linux (gnome-keyring):**
```bash
# Установка
sudo apt install gnome-keyring

# Использование через secret-tool
secret-tool store --label='GitHub Token' github token
```

### Метод 4: Конфигурационные файлы

**Создайте `config/secrets.yml`** (уже в .gitignore):
```yaml
github:
  token: your_token_here
```

**Загрузите в коде** (если нужно):
```kotlin
// Используйте библиотеку для чтения YAML
val config = loadConfig("config/secrets.yml")
val token = config["github"]["token"]
```

## 🚨 Что делать, если токен утек

### 1. Немедленно отзовите токен

1. Перейдите: https://github.com/settings/tokens
2. Найдите скомпрометированный токен
3. Нажмите **Delete** или **Revoke**

### 2. Создайте новый токен

1. https://github.com/settings/tokens/new
2. Выберите необходимые права
3. Сохраните в безопасном месте (менеджер паролей)

### 3. Очистите Git историю (если токен был закоммичен)

**Вариант A: git filter-branch**
```bash
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch путь/к/файлу/с/токеном" \
  --prune-empty --tag-name-filter cat -- --all
```

**Вариант B: git-filter-repo (рекомендуется)**
```bash
# Установка
pip install git-filter-repo

# Удаление файла из истории
git filter-repo --path путь/к/файлу --invert-paths

# Удаление конкретной строки
git filter-repo --replace-text <(echo "токен==>***REMOVED***")
```

**Вариант C: BFG Repo-Cleaner (быстрый)**
```bash
# Скачайте BFG
wget https://repo1.maven.org/maven2/com/madgag/bfg/1.14.0/bfg-1.14.0.jar

# Удалите токены
java -jar bfg-1.14.0.jar --replace-text passwords.txt repo.git
```

### 4. Force push (ОСТОРОЖНО!)

```bash
git push --force --all
git push --force --tags
```

**⚠️ ВНИМАНИЕ**: Force push переписывает историю для всех!

## ✅ Checklist безопасности перед публикацией

- [ ] Токены удалены из кода
- [ ] `.env` файл в `.gitignore`
- [ ] `secrets.yml` в `.gitignore`
- [ ] Проверка кода: `grep -r "ghp_" .`
- [ ] Проверка кода: `grep -r "github_pat_" .`
- [ ] Git история не содержит токенов
- [ ] README содержит инструкции по настройке токенов
- [ ] Пример конфигурации использует переменные окружения

## 🔍 Автоматическая проверка

### Pre-commit hook

Создайте `.git/hooks/pre-commit`:

```bash
#!/bin/bash

# Проверка токенов перед коммитом
if git diff --cached | grep -E "ghp_|github_pat_"; then
    echo "❌ ОШИБКА: Найдены GitHub токены!"
    echo "   Удалите токены перед коммитом"
    exit 1
fi

echo "✅ Проверка токенов пройдена"
```

Сделайте исполняемым:
```bash
chmod +x .git/hooks/pre-commit
```

### GitHub Secret Scanning

GitHub автоматически сканирует публичные репозитории на наличие токенов.

**Если GitHub найдет токен:**
- Токен будет автоматически отозван
- Вы получите email уведомление
- В репозитории появится Security Alert

## 📚 Лучшие практики

### 1. Минимальные права токена

Создавайте токены с минимально необходимыми правами:
- `public_repo` - только для публичных репозиториев
- `repo` - только если нужен доступ к приватным

### 2. Ротация токенов

Регулярно обновляйте токены (каждые 3-6 месяцев).

### 3. Отдельные токены для разных целей

Не используйте один токен для всего:
- Токен для разработки
- Токен для CI/CD
- Токен для продакшена

### 4. Мониторинг использования

Проверяйте логи использования токена: https://github.com/settings/security-log

### 5. Двухфакторная аутентификация

Включите 2FA на GitHub: https://github.com/settings/security

## 🚫 Что НЕ нужно делать

❌ Хардкодить токены в коде  
❌ Коммитить `.env` файлы  
❌ Отправлять токены в Slack/Discord/Email  
❌ Использовать токены в URL  
❌ Логировать токены  
❌ Хранить токены в публичных gist  
❌ Использовать `console.log(token)` или `println(token)`

## 📞 Сообщить о проблеме безопасности

Если вы нашли уязвимость безопасности в этом проекте:

1. **НЕ создавайте публичный Issue**
2. Отправьте email: security@yourproject.com (замените на ваш)
3. Опишите проблему детально
4. Мы ответим в течение 48 часов

## 🔗 Полезные ссылки

- [GitHub Token Security](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure)
- [Git Secret Management](https://git-secret.io/)
- [OWASP Secrets Management](https://owasp.org/www-community/vulnerabilities/Use_of_hard-coded_password)
- [12 Factor App - Config](https://12factor.net/config)

---

**Помните**: Безопасность токенов - это ваша ответственность! 🔒
