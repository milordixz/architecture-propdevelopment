# Настройка сетевых политик в Minikube

## 1. Запуск Minikube

```bash
cd Task5
minikube start --driver=docker --cni=calico
kubectl config use-context minikube
```

## 2. Создание сервисов Nginx

```bash
kubectl create namespace task5
kubectl -n task5 run front-end-app --image=nginx:alpine --labels=role=front-end --expose --port=80
kubectl -n task5 run back-end-api-app --image=nginx:alpine --labels=role=back-end-api --expose --port=80
kubectl -n task5 run admin-front-end-app --image=nginx:alpine --labels=role=admin-front-end --expose --port=80
kubectl -n task5 run admin-back-end-api-app --image=nginx:alpine --labels=role=admin-back-end-api --expose --port=80
```

## 3. Применение сетевых политик

```bash
kubectl apply -f network-policies.yaml
kubectl -n task5 get networkpolicies
```

## 4. Проверка доступа

### Внутри каждой пары — ответ Nginx

```bash
kubectl -n task5 exec front-end-app -- wget -qO- -T 2 http://back-end-api-app
kubectl -n task5 exec back-end-api-app -- wget -qO- -T 2 http://front-end-app
kubectl -n task5 exec admin-front-end-app -- wget -qO- -T 2 http://admin-back-end-api-app
kubectl -n task5 exec admin-back-end-api-app -- wget -qO- -T 2 http://admin-front-end-app
```

### Между разными парами — тайм-аут

```bash
kubectl -n task5 exec front-end-app -- wget -T 2 -O- http://admin-back-end-api-app
kubectl -n task5 exec admin-front-end-app -- wget -T 2 -O- http://back-end-api-app
```

### Из Alpine без метки `role` — тайм-аут

```bash
kubectl -n task5 run test-$RANDOM --rm -it --restart=Never --image=alpine -- sh
```
