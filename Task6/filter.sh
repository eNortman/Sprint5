#!/bin/sh

rm audit-extract.json

cat ./audit.log | jq -R 'fromjson |
  select(.objectRef.resource == "secrets" and .verb=="list")' | tee -a audit-extract.json | jq '
  [
    "Доступ к секретам:",
    "   - Кто: \(.impersonatedUser.username // .user.username)",
    "   - Где: \(.sourceIPs[0] // "unknown")",
    "   - Действие: \(.responseObject.message // "Действие разрешено")",
    ""
  ] | .[]'

cat ./audit.log | jq -R -r 'fromjson? | 
  select(.objectRef.subresource == "exec")' | tee -a audit-extract.json | jq '
  [
    "Подозрительный EXEC:",
    "   - Кто: \(.user.username)",
    "   - Где: \(.sourceIPs[0])",
    "   - Куда: \(.objectRef.namespace)/\(.objectRef.name)",
    "   - Команда: \(.requestURI)"
  ] | .[]' 

  cat ./audit.log | jq -R -r 'fromjson? | 
  select(.objectRef.resource=="pods" and .requestObject.spec.containers[]?.securityContext.privileged==true)' | tee -a audit-extract.json | jq '
    [
    "Создание привилегированного пода",
    "   - Кто: \(.user.username)",
    "   - Под: \(.objectRef.namespace)/\(.objectRef.name // "название не задано")",
    "   - Образ: \(.requestObject.spec.containers[0].image)",
    ""
  ] | .[]'

  cat ./audit.log | jq -R -r 'fromjson? | 
  select(
    (.objectRef.name // ""| contains("audit")) or 
    (.requestURI // "" | contains("audit")) or
    (.objectRef.name == "kube-apiserver")
  )' | tee -a audit-extract.json | jq '
  select(.verb == "delete" or .verb == "patch" or .verb == "update") |
  [
    " Попытка изменения настроек аудита",
    "   - Кто: \(.user.username)",
    "   - Действие: \(.verb)",
    "   - Ресурс: \(.objectRef.resource)/\(.objectRef.name // "unknown")",
    ""
  ] | .[]'

  cat ./audit.log | jq -R -r 'fromjson? | 
  select(.objectRef.resource == "rolebindings" or .objectRef.resource == "clusterrolebindings") |
  select(.verb == "create" or .verb == "update" or .verb == "patch")' | tee -a audit-extract.json | jq '
  [
    "Эскалация привилегий",
    "   - Кто выдал: \(.user.username)",
    "   - Кому выдал: \(.requestObject.subjects[]?.kind): \(.requestObject.subjects[]?.name)",
    "   - Название привязки: \(.objectRef.name)",
    "   - Роль: \(.requestObject.roleRef.name)",
    "   - Время: \(.requestReceivedTimestamp)",
    ""
  ] | .[]'