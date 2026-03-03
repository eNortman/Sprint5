# Задание 7. Аудит и обеспечение соответствия политике безопасности контейнеров

## 1. Подготовка

Для запуска потребуется minikube. Я проверял на  minikube version: v1.37.0 on docker engine on Ubuntu 25.10 (x86-64)

Находясь в каталоге Task7 запустить скрипт

```shell
$ ./initrun.sh
```

Скрипт очистит контейнеры minikube, разместит политику аудита для проброса в контейнер, запустит minicube, установит gatekeeper и начнет вывод лога в консоль и файл audit.log

для создания namespace выполнить команду:

```shell
kubectl apply -f ./01-create-namespace.yaml
```
вывод `namespace/audit-zone created` означает успешное выполнение

## 2. Проверка PodSecurity

1. Перейти в каталог verify командой `cd verify`
2. запустить скрипт `validate-security.sh`

Будет выполнена тетсирование разветывание подов (dry-run) с безопасной и небезопасной настройкой. Пример вывода:

```
$ ./validate-security.sh 
namespace/audit-zone unchanged


-- insecure ---
Error from server (Forbidden): error when creating "../insecure-manifest/01-privileged-pod.yaml": pods "privileged-pod" is forbidden: violates PodSecurity "restricted:latest": privileged (container "exploit-container" must not set securityContext.privileged=true), allowPrivilegeEscalation != false (container "exploit-container" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "exploit-container" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "exploit-container" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "exploit-container" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")
Error from server (Forbidden): error when creating "../insecure-manifest/02-hostpath-pod.yaml": pods "hostpath-pod" is forbidden: violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "storage-thief" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "storage-thief" must set securityContext.capabilities.drop=["ALL"]), restricted volume types (volume "host-volume" uses restricted volume type "hostPath"), runAsNonRoot != true (pod or container "storage-thief" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "storage-thief" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")
Error from server (Forbidden): error when creating "../insecure-manifest/03-root-user-pod.yaml": pods "root-user-pod" is forbidden: violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "root-container" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "root-container" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (container "root-container" must not set securityContext.runAsNonRoot=false), runAsUser=0 (container "root-container" must not set runAsUser=0), seccompProfile (pod or container "root-container" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")


-- secure ---
pod/privileged-pod created (server dry run)
pod/hostpath-pod created (server dry run)
pod/root-user-pod created (server dry run)

```


## 3. Проверка OPA Gatekee

1. Проверить, что вы находитесь в каталог verify командой `pwd`
2. запустить скрипт `./verify-admission.sh`

Будут применены шаблоны и политики безопасности контейнеров. 
Также повторно будет протестировано развертывание "небезопасных" и "безопасных" подов.

```
$ ./verify-admission.sh 
namespace/audit-zone unchanged
constrainttemplate.templates.gatekeeper.sh/k8spsphost unchanged
constrainttemplate.templates.gatekeeper.sh/k8spspprivileged unchanged
constrainttemplate.templates.gatekeeper.sh/k8spsprunasnonroot unchanged
k8spsphost.constraints.gatekeeper.sh/hostpath created
k8spspprivileged.constraints.gatekeeper.sh/privileged created
k8spsprunasnonroot.constraints.gatekeeper.sh/run-as-non-root created


-- insecure ---
Error from server (Forbidden): error when creating "../insecure-manifest/01-privileged-pod.yaml": pods "privileged-pod" is forbidden: violates PodSecurity "restricted:latest": privileged (container "exploit-container" must not set securityContext.privileged=true), allowPrivilegeEscalation != false (container "exploit-container" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "exploit-container" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "exploit-container" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "exploit-container" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")
Error from server (Forbidden): error when creating "../insecure-manifest/02-hostpath-pod.yaml": pods "hostpath-pod" is forbidden: violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "storage-thief" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "storage-thief" must set securityContext.capabilities.drop=["ALL"]), restricted volume types (volume "host-volume" uses restricted volume type "hostPath"), runAsNonRoot != true (pod or container "storage-thief" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "storage-thief" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")
Error from server (Forbidden): error when creating "../insecure-manifest/03-root-user-pod.yaml": pods "root-user-pod" is forbidden: violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "root-container" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "root-container" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (container "root-container" must not set securityContext.runAsNonRoot=false), runAsUser=0 (container "root-container" must not set runAsUser=0), seccompProfile (pod or container "root-container" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")


-- secure ---
pod/privileged-pod created (server dry run)
pod/hostpath-pod created (server dry run)
pod/root-user-pod created (server dry run)

```