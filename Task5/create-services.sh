#!/bin/sh

echo 'Note: Calico requires running minikube start --cni=calico'

kubectl create namespace prop-development

kubectl run front-end-app --image=nginx --labels role=front-end --expose --port 80 -n prop-development
kubectl run back-end-api-app --image=nginx --labels role=back-end-api --expose --port 80 -n prop-development
kubectl run admin-front-end-app --image=nginx --labels role=admin-front-end --expose --port 80 -n prop-development
kubectl run admin-back-end-api-app  --image=nginx --labels role=admin-back-end-api --expose --port 80 -n prop-development

kubectl apply -f non-admin-api-allow.yaml

echo 'waiting for nginx to be ready'
kubectl wait --for=condition=ready pod --all --timeout=60s -n prop-development

kubectl exec -it $(kubectl get pod -l role=front-end -n prop-development -o name) -n prop-development -- curl --max-time 2 back-end-api-app
kubectl exec -it $(kubectl get pod -l role=front-end -n prop-development -o name) -n prop-development -- curl --max-time 2 admin-back-end-api-app
