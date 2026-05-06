#!/bin/bash

set -e

echo "🚀 Загрузка лабораторных работ в KubeLab..."

# Проверка наличия Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 не найден. Установите Python3."
    exit 1
fi

echo "✅ Python3 найден"

# Проверка наличия .env файла
if [ ! -f .env ]; then
    echo "❌ Файл .env не найден в kubelab-fill/"
    echo "Создайте файл .env на основе .env.example"
    exit 1
fi

echo "✅ Файл .env найден"

# Загрузка переменных окружения
source .env

# Проверка доступности KubeLab API
echo ""
echo "🔍 Проверка доступности KubeLab API..."
if ! curl -s -f http://localhost:30090/api/health > /dev/null 2>&1; then
    echo "⚠️  API не отвечает на /api/health, но продолжаем..."
fi

# Установка зависимостей
echo ""
echo "📦 Установка зависимостей Python..."
pip3 install requests 2>/dev/null || pip install requests 2>/dev/null || echo "⚠️  Не удалось установить requests, возможно уже установлен"

echo ""
echo "=========================================="
echo "⚠️  ВАЖНО: Перед запуском убедитесь, что:"
echo "=========================================="
echo "1. Вы создали администратора в PocketBase"
echo "   Откройте: http://localhost:30090/_"
echo ""
echo "2. Вы отключили правило 'create' для коллекций:"
echo "   - labs"
echo "   - exercises"
echo ""
echo "   В админ панели: Settings → Collections → labs/exercises"
echo "   → API Rules → Снимите галочку с 'create'"
echo ""
echo "=========================================="
echo ""
read -p "Вы выполнили эти шаги? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Выполните необходимые шаги и запустите скрипт снова"
    exit 1
fi

echo ""
echo "📤 Загрузка лабораторных работ..."
python3 upload.py

if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo "✅ Лабораторные работы успешно загружены!"
    echo "=========================================="
    echo ""
    echo "Следующие шаги:"
    echo "1. Включите обратно правило 'create' для labs и exercises"
    echo "2. Создайте пользователя в админ панели:"
    echo "   Collections → users → New record"
    echo "   - username: ваше_имя"
    echo "   - email: ваш_email"
    echo "   - password: ваш_пароль"
    echo "   - role: user"
    echo "   - verified: true"
    echo ""
    echo "3. Откройте KubeLab: http://localhost:30090"
    echo "=========================================="
else
    echo ""
    echo "❌ Ошибка при загрузке лабораторных работ"
    echo "Проверьте:"
    echo "- Правильность настроек в .env"
    echo "- Доступность KubeLab API"
    echo "- Отключены ли правила создания для labs и exercises"
    exit 1
fi
