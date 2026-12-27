#!/usr/bin/env bash
set -euo pipefail

# Удаляем временные ключи и сертификаты при выходе, в том числе при ошибке.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

create_user() {
  local user=$1 group=$2

  # Создаём ключ и запрос на сертификат. Kubernetes берёт имя из CN, а группу из O.
  openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -subj "/CN=$user/O=$group" \
    -keyout "$tmp/user.key" -out "$tmp/user.csr"

  # Подписываем сертификат на 30 дней ключом центра сертификации Minikube.
  openssl x509 -req -in "$tmp/user.csr" -days 30 -out "$tmp/user.crt" \
    -CA ~/.minikube/ca.crt -CAkey ~/.minikube/ca.key

  # Встраиваем ключ и сертификат в kubeconfig, чтобы не зависеть от временных файлов.
  kubectl config set-credentials "$user" --embed-certs=true \
    --client-key="$tmp/user.key" --client-certificate="$tmp/user.crt"

  # Создаём контекст с именем пользователя для подключения к Minikube.
  kubectl config set-context "$user" --cluster=minikube --user="$user"
}

# Имена групп должны совпадать с указанными в bindings.yaml.
create_user analyst team:analysts
create_user devops team:devops
