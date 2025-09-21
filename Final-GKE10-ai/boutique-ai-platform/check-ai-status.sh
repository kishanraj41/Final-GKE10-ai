#!/bin/bash

echo "Checking AI Platform Status..."
echo "=============================="

echo ""
echo "Pods Status:"
kubectl get pods -l tier=ai

echo ""
echo "Services Status:"
kubectl get services -l tier=ai

echo ""
echo "Deployments Status:"
kubectl get deployments -l tier=ai

echo ""
echo "External Access URLs:"
CHAT_GATEWAY_IP=$(kubectl get service chat-gateway -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null)
if [ -n "$CHAT_GATEWAY_IP" ]; then
    echo "AI Chat Gateway: http://$CHAT_GATEWAY_IP"
else
    echo "Chat Gateway IP: <pending>"
fi

echo ""
echo "Recent Events:"
kubectl get events --sort-by='.lastTimestamp' | grep -E "(ai|agent|mcp|a2a)" | tail -5
