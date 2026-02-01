# 🔐 Настройка GitHub Secrets для MCP Server

## Зачем нужны GitHub Secrets?

GitHub Secrets позволяют безопасно хранить токены и другие конфиденциальные данные:
- ✅ Токены не хранятся в коде
- ✅ Токены не видны в логах
- ✅ Доступ только для CI/CD workflows
- ✅ Автоматическое шифрование

---

## 📋 Типы токенов в проекте

### 1. `GITHUB_TOKEN` (встроенный)

**Что это:** Автоматический токен, создаваемый GitHub Actions для каждого workflow.

**Для чего используется:**
- Создание релизов
- Коммиты в репозиторий
- Управление issues и pull requests

**Настройка:** Не требуется, доступен автоматически как `secrets.GITHUB_TOKEN`

**Используется в:**
- `.github/workflows/release.yml` - для создания релизов

### 2. `GITHUB_API_TOKEN` (опциональный, кастомный)

**Что это:** Ваш персональный токен для тестирования API.

**Для чего используется:**
- Интеграционные тесты в CI/CD
- Тестирование реальных API запросов
- Проверка функциональности MCP сервера

**Настройка:** Требуется добавить вручную (инструкция ниже)

**Используется в:**
- `.github/workflows/build.yml` - для опциональных тестов с API

---

## 🚀 Быстрая настройка (за 3 минуты)

### Шаг 1: Создайте Personal Access Token

1. Перейдите: https://github.com/settings/tokens/new
2. Заполните форму:
   - **Note:** `MCP Server CI/CD`
   - **Expiration:** `90 days` (или больше)
   - **Scopes:** выберите права:
     - ✅ `repo` (если репозиторий приватный)
     - ✅ `public_repo` (если репозиторий публичный)
     - ✅ `read:org` (опционально, для организаций)
3. Нажмите **Generate token**
4. **СКОПИРУЙТЕ ТОКЕН** (показывается только один раз!)

### Шаг 2: Добавьте токен в GitHub Secrets

1. Откройте ваш репозиторий на GitHub
2. Перейдите: **Settings** → **Secrets and variables** → **Actions**
3. Нажмите **New repository secret**
4. Заполните:
   - **Name:** `GITHUB_API_TOKEN`
   - **Secret:** вставьте скопированный токен
5. Нажмите **Add secret**

### Шаг 3: Проверьте настройку

1. Сделайте коммит и пуш в репозиторий:
   ```bash
   git add .
   git commit -m "Add GitHub Secrets support"
   git push
   ```

2. Перейдите: **Actions** в вашем репозитории
3. Проверьте, что workflow выполнился успешно
4. В логах должно быть: `✅ API tests would run here if configured`

---

## 📖 Подробная инструкция

### Создание токена с правильными правами

#### Для публичного репозитория:

```
Права (Scopes):
✅ public_repo          - Доступ к публичным репозиториям
□ repo                  - НЕ нужно для публичных
□ workflow             - НЕ нужно для базовых тестов
```

#### Для приватного репозитория:

```
Права (Scopes):
✅ repo                 - Полный доступ к приватным репозиториям
  ✅ repo:status
  ✅ repo_deployment
  ✅ public_repo
  ✅ repo:invite
  ✅ security_events
□ workflow             - Опционально
```

#### Для организации:

```
Дополнительные права:
✅ read:org            - Чтение информации об организации
✅ read:user           - Чтение профиля пользователя
□ admin:org            - НЕ нужно
```

### Добавление секрета в репозиторий

#### Вариант A: Через веб-интерфейс

1. **Откройте репозиторий:**
   ```
   https://github.com/ВАШ_USERNAME/github-mcp-server
   ```

2. **Перейдите в настройки:**
   ```
   Settings → Secrets and variables → Actions
   ```

3. **Добавьте секрет:**
   - Нажмите `New repository secret`
   - Name: `GITHUB_API_TOKEN`
   - Secret: ваш токен
   - `Add secret`

#### Вариант B: Через GitHub CLI

```bash
# Установите GitHub CLI (если еще не установлен)
brew install gh

# Авторизуйтесь
gh auth login

# Добавьте секрет
gh secret set GITHUB_API_TOKEN
# Вставьте токен и нажмите Enter
```

### Проверка секрета

```bash
# Список всех секретов (значения не показываются)
gh secret list

# Должен быть виден:
# GITHUB_API_TOKEN  Updated YYYY-MM-DD
```

---

## 🔍 Использование в Workflows

### Build workflow (автоматическое использование)

`.github/workflows/build.yml` уже настроен:

```yaml
- name: Test with GitHub API (optional)
  if: ${{ secrets.GITHUB_API_TOKEN != '' }}
  env:
    GITHUB_TOKEN: ${{ secrets.GITHUB_API_TOKEN }}
  run: |
    echo "Testing with GitHub API token..."
    # Интеграционные тесты
    ./gradlew integrationTest --no-daemon
```

**Особенности:**
- Шаг выполняется только если секрет добавлен (`if: ${{ secrets.GITHUB_API_TOKEN != '' }}`)
- Если секрета нет - workflow не упадет
- Токен доступен как переменная окружения `GITHUB_TOKEN`

### Release workflow (встроенный токен)

`.github/workflows/release.yml` использует встроенный токен:

```yaml
- name: Create Release
  uses: softprops/action-gh-release@v1
  env:
    GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

**Встроенный токен:**
- Создается автоматически для каждого workflow
- Имеет права для управления репозиторием
- Не требует настройки

---

## 🛡️ Безопасность

### Что можно делать с секретами:

✅ Использовать в env переменных
✅ Передавать в шаги workflow
✅ Использовать в условиях (`if`)

### Что НЕЛЬЗЯ делать:

❌ Выводить секреты в логи (`echo ${{ secrets.TOKEN }}`)
❌ Сохранять в артефакты
❌ Отправлять в публичные API
❌ Коммитить в код

### Защита от утечек

GitHub автоматически:
- Маскирует секреты в логах (`***`)
- Блокирует случайный вывод значений
- Шифрует значения при хранении

**Пример защиты:**
```bash
# Если попытаться вывести:
echo ${{ secrets.GITHUB_API_TOKEN }}

# В логах будет:
echo ***
```

---

## 🧪 Тестирование локально

### Симуляция CI окружения

```bash
# Установите act (для локального запуска workflows)
brew install act

# Создайте .secrets файл (НЕ коммитить!)
echo "GITHUB_API_TOKEN=ваш_токен" > .secrets

# Запустите workflow локально
act -s GITHUB_API_TOKEN="$(cat .secrets)"

# Или используйте переменную окружения
export GITHUB_TOKEN="ваш_токен"
act
```

### Тестирование без CI

```bash
# Установите токен локально
export GITHUB_TOKEN="ваш_токен"

# Запустите приложение
./gradlew run --args="stdio"

# Или соберите и запустите JAR
./gradlew build
java -jar build/libs/githubMcp-1.0-SNAPSHOT.jar stdio
```

---

## 📋 Checklist настройки

### Перед началом:
- [ ] У вас есть доступ к GitHub репозиторию
- [ ] У вас есть права на добавление секретов (owner/admin)
- [ ] GitHub CLI установлен (опционально)

### Создание токена:
- [ ] Токен создан: https://github.com/settings/tokens/new
- [ ] Выбраны правильные права (scopes)
- [ ] Токен скопирован в безопасное место
- [ ] Токен НЕ закоммичен в код

### Добавление секрета:
- [ ] Секрет добавлен в Settings → Secrets → Actions
- [ ] Имя секрета: `GITHUB_API_TOKEN`
- [ ] Секрет проверен через `gh secret list`

### Проверка работы:
- [ ] Workflow успешно выполняется
- [ ] В логах нет ошибок
- [ ] Токен не виден в логах
- [ ] Приложение работает с API

---

## ❓ Часто задаваемые вопросы

### Q: Нужно ли добавлять GITHUB_TOKEN?
**A:** Нет, `GITHUB_TOKEN` создается автоматически. Добавлять нужно только `GITHUB_API_TOKEN` для опциональных тестов.

### Q: Что если я не добавлю GITHUB_API_TOKEN?
**A:** Workflow будет работать нормально, просто пропустит шаг с API тестами.

### Q: Можно ли использовать один токен для разных репозиториев?
**A:** Да, но лучше создавать отдельные токены для каждого проекта для безопасности.

### Q: Как обновить токен после истечения срока?
**A:** 
1. Создайте новый токен
2. Перейдите в Settings → Secrets → Actions
3. Нажмите на `GITHUB_API_TOKEN`
4. Нажмите `Update secret`
5. Вставьте новый токен

### Q: Как удалить секрет?
**A:**
```bash
# Через CLI
gh secret delete GITHUB_API_TOKEN

# Или через веб: Settings → Secrets → Actions → Delete
```

### Q: Можно ли использовать секреты в форках?
**A:** По умолчанию нет, для безопасности. Можно включить в Settings → Actions → Fork pull request workflows.

### Q: Токен виден в Pull Requests от форков?
**A:** Нет, секреты не доступны в PR от форков по соображениям безопасности.

---

## 🔗 Полезные ссылки

- [GitHub Docs: Secrets](https://docs.github.com/en/actions/security-guides/encrypted-secrets)
- [GitHub Docs: Personal Access Tokens](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/creating-a-personal-access-token)
- [GitHub CLI](https://cli.github.com/)
- [Act - Run workflows locally](https://github.com/nektos/act)

---

## 📞 Нужна помощь?

Если что-то не работает:

1. **Проверьте права токена:** он должен иметь нужные scopes
2. **Проверьте имя секрета:** должно быть точно `GITHUB_API_TOKEN`
3. **Проверьте логи workflow:** могут быть подсказки
4. **Проверьте срок действия токена:** возможно, истек

**Создайте Issue:** https://github.com/ВАШ_USERNAME/github-mcp-server/issues

---

**🎉 Готово! Теперь ваш проект использует GitHub Secrets для безопасного хранения токенов!**
