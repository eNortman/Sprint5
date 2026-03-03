# Отчёт по результатам анализа Kubernetes Audit Log

## Подозрительные события

1. Доступ к секретам:
    - Кто: system:serviceaccount:secure-ops:monitoring"
    - Где: 192.168.49.1"
    - Действие: secrets is forbidden: User \"system:serviceaccount:secure-ops:monitoring\" cannot list resource \"secrets\" in API group \"\" in the namespace \"kube-system\""
    - Почему подозрительно: возможна попытка изменения или создания способа получения доступа

2. Привилегированные поды:
    - Кто: minikube-user
    - Под: secure-ops/privileged-pod
    - Образ: alpine
    - Комментарий: фактически работа пода с правами хостовой ОС

3. Использование kubectl exec в чужом поде:
    - Кто: minikube-user"
    - Где: 192.168.49.1"
    - Куда: kube-system/coredns-7d764666f9-5vhw5"
    - Команда: /api/v1/namespaces/kube-system/pods/coredns-7d764666f9-5vhw5/exec?command=cat&command=%2Fetc%2Fresolv.conf&container=coredns&stderr=true&stdout=true"

4. Создание RoleBinding с правами cluster-admin:
    - Кто выдал: minikube-user"
    - Название привязки: escalate-binding"
    - Роль: null"
    - Время: 2026-03-03T09:07:28.029813Z"
    - К чему привело: к повышению привелегий пользователя

5. Удаление audit-policy.yaml:
   - Кто: sudo (не отобразилось в аудите)
   - Возможные последствия: невозможность отслеживания действий в системе
