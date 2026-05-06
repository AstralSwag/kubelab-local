# KubeLab - Локальное развертывание в Docker Desktop Kubernetes

Эта папка содержит упрощенные манифесты для развертывания KubeLab в локальном кластере Docker Desktop Kubernetes.

## Предварительные требования

1. **Docker Desktop** с включенным Kubernetes
   - Откройте Docker Desktop → Settings → Kubernetes → Enable Kubernetes
   - Дождитесь запуска кластера

2. **kubectl** - должен быть установлен и настроен
   ```bash
   kubectl version --client
   ```

## Быстрый старт

### Вариант 1: Использование скрипта (рекомендуется)

```bash
cd deploy-local
chmod +x deploy.sh
./deploy.sh
```

### Вариант 2: Ручное развертывание

```bash
cd deploy-local

# Применить все манифесты
kubectl apply -f 00-namespace.yaml
kubectl apply -f 01-serviceaccount.yaml
kubectl apply -f 02-configmap.yaml
kubectl apply -f 03-persistentvolume.yaml
kubectl apply -f 04-deployment.yaml
kubectl apply -f 05-service.yaml

# Дождаться готовности
kubectl wait --for=condition=available --timeout=300s deployment/kubelab -n kubelab
```

## Доступ к KubeLab

После успешного развертывания приложение доступно по двум адресам:

- **Через Ingress**: http://127.0.0.1.nip.io
- **Через NodePort**: http://localhost:30090
- **Админ панель PocketBase**: http://127.0.0.1.nip.io/_ или http://localhost:30090/_

> **Примечание**: Скрипт `deploy.sh` автоматически устанавливает nginx-ingress controller, если он еще не установлен.

## Первоначальная настройка

### 1. Создание администратора

Откройте http://localhost:30090/_ и создайте администратора PocketBase:
- Email: ваш email
- Password: ваш пароль

### 2. Настройка коллекций

В админ панели PocketBase:
1. Перейдите в Settings → Collections
2. Найдите коллекции `labs` и `exercises`
3. Отключите правило `create` для этих коллекций (как показано в основном README)

### 3. Загрузка лабораторных работ

Используйте скрипт `kubelab-fill` для загрузки лабораторных работ:

```bash
cd ../kubelab-fill

# Создайте .env файл
cat > .env << EOF
POCKETBASE_URL=http://127.0.0.1.nip.io
POCKETBASE_ADMIN_EMAIL=ваш_email
POCKETBASE_ADMIN_PASSWORD=ваш_пароль
WORKSHOP_REPO=https://github.com/natrontech/kubelab-workshops
EOF

# Установите зависимости и запустите
pip install -r requirements.txt  # если есть requirements.txt
python upload.py
```

### 4. Создание пользователя

В админ панели PocketBase:
1. Перейдите в Collections → users
2. Создайте нового пользователя:
   - username: ваше имя
   - email: ваш email
   - password: ваш пароль
   - role: `user`
   - verified: `true`

### 5. Вход в систему

Откройте http://127.0.0.1.nip.io и войдите с созданными учетными данными.

## Управление развертыванием

### Проверка статуса

```bash
# Проверить поды
kubectl get pods -n kubelab

# Проверить сервисы
kubectl get svc -n kubelab

# Проверить ingress
kubectl get ingress -n kubelab

# Проверить все ресурсы
kubectl get all -n kubelab
```

### Просмотр логов

```bash
# Логи в реальном времени
kubectl logs -f deployment/kubelab -n kubelab

# Последние 100 строк
kubectl logs --tail=100 deployment/kubelab -n kubelab
```

### Перезапуск

```bash
# Перезапустить deployment
kubectl rollout restart deployment/kubelab -n kubelab

# Проверить статус перезапуска
kubectl rollout status deployment/kubelab -n kubelab
```

### Удаление

```bash
# Удалить все ресурсы KubeLab
kubectl delete namespace kubelab

# Удалить PersistentVolume (он не в namespace)
kubectl delete pv kubelab-pv
```

## Устранение неполадок

### Pod не запускается

```bash
# Проверить события
kubectl describe pod -n kubelab -l app=kubelab

# Проверить логи
kubectl logs -n kubelab -l app=kubelab
```

### Проблемы с доступом

1. Убедитесь, что сервис работает:
   ```bash
   kubectl get svc -n kubelab
   ```

2. Проверьте, что NodePort 30090 не занят:
   ```bash
   lsof -i :30090  # на macOS/Linux
   ```

3. Попробуйте port-forward как альтернативу:
   ```bash
   kubectl port-forward -n kubelab svc/kubelab-service 8090:8090
   # Затем откройте http://localhost:8090
   ```

### Проблемы с хранилищем

```bash
# Проверить PV и PVC
kubectl get pv
kubectl get pvc -n kubelab

# Проверить детали
kubectl describe pv kubelab-pv
kubectl describe pvc kubelab-pvc -n kubelab
```

## Конфигурация

Основные настройки находятся в `02-configmap.yaml`:

- `LOCAL`: `true` - использовать локальный kubeconfig
- `KUBELAB_AGENT_IMAGE`: образ агента для сессий
- `PODS_LIMIT`: лимит подов на сессию
- `STORAGE_LIMIT`: лимит хранилища на сессию

Для изменения конфигурации:

```bash
# Отредактируйте configmap
kubectl edit configmap kubelab-config -n kubelab

# Или примените измененный файл
kubectl apply -f 02-configmap.yaml

# Перезапустите deployment
kubectl rollout restart deployment/kubelab -n kubelab
```

## Ограничения локального развертывания

1. **TLS**: TLS не настроен для локального использования (используется HTTP)
2. **Ресурсы**: Лимиты ресурсов снижены для локального использования (2Gi RAM вместо 16Gi)
3. **Масштабирование**: Одна реплика для простоты
4. **Ingress Controller**: Автоматически устанавливается nginx-ingress controller при первом запуске

## Дополнительно: Управление Ingress Controller

Ingress controller устанавливается автоматически скриптом `deploy.sh`. Для ручного управления:

```bash
# Проверить статус ingress controller
kubectl get pods -n ingress-nginx

# Проверить логи ingress controller
kubectl logs -n ingress-nginx -l app.kubernetes.io/component=controller

# Удалить ingress controller (если нужно)
kubectl delete namespace ingress-nginx
```

## Полезные команды

```bash
# Открыть shell в поде KubeLab
kubectl exec -it -n kubelab deployment/kubelab -- /bin/sh

# Проверить использование ресурсов
kubectl top pod -n kubelab

# Экспортировать логи в файл
kubectl logs deployment/kubelab -n kubelab > kubelab.log

# Проверить все namespace
kubectl get ns
```

## Поддержка

Для получения дополнительной информации:
- Основной README: ../README.md
- GitHub Issues: https://github.com/natrontech/kubelab/issues
- Документация: https://kubelab.natron.io
