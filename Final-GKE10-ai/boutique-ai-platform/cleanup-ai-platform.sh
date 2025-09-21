#!/bin/bash

echo "Cleaning up AI Platform..."

kubectl delete deployment -l tier=ai
kubectl delete service -l tier=ai
kubectl delete configmap -l tier=ai

echo "AI Platform cleaned up!"
