#!/bin/bash

echo "🔧 Настройка /etc/hosts для локального доступа к KubeLab..."
echo ""
echo "Добавьте следующие строки в /etc/hosts:"
echo ""
echo "127.0.0.1 kubelab.local"
echo "127.0.0.1 *.kubelab.local"
echo ""
echo "Выполните команду:"
echo ""
echo "sudo bash -c 'echo \"127.0.0.1 kubelab.local\" >> /etc/hosts'"
echo ""
echo "Для wildcard поддоменов (агенты) используйте dnsmasq или добавьте каждый поддомен вручную"
