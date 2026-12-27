# Настройка Minikube и RBAC

## 1. Запуск Minikube

```bash
cd Task4
minikube start --driver=docker
minikube status
```

## 2. Создание пользователей

### Создать пользователей и контексты `analyst` и `devops`

```bash
./create-users.sh
kubectl config get-contexts
```

## 3. Применение ролей и привязок

[Роли, права и группы пользователей](RBAC.md)

```bash
kubectl config use-context minikube
kubectl apply -f roles.yaml
kubectl apply -f bindings.yaml
```

## 4. Проверка прав

### Analyst

```bash
kubectl config use-context analyst
kubectl auth can-i list pods -A                       # yes
kubectl auth can-i create networkpolicies -n project  # no
```

### DevOps

```bash
kubectl config use-context devops
kubectl auth can-i create networkpolicies -n project  # yes
kubectl auth can-i get secrets -n project             # no
```

### Admin, Engineer и Editor

Проверка от имени группы без создания дополнительных пользователей:

```bash
kubectl config use-context minikube
kubectl auth can-i get secrets -n project --as=check --as-group=team:admins      # yes
kubectl auth can-i get secrets -n kube-system --as=check --as-group=team:admins  # no
kubectl auth can-i patch deployments --subresource=scale -n project --as=check --as-group=team:engineers  # yes
kubectl auth can-i get secrets -n project --as=check --as-group=team:engineers  # no
kubectl auth can-i update configmaps -n project --as=check --as-group=team:editors  # yes
kubectl auth can-i delete configmaps -n project --as=check --as-group=team:editors  # no
```
