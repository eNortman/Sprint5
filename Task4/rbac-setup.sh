#!/bin/sh

echo 'Note: Calico requires running minikube start --cni=calico'

kubectl create namespace prop-development

kubectl apply -f rbac-setup.yaml