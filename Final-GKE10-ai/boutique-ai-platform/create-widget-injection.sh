#!/bin/bash
set -e

echo "Creating AI widget injection for existing frontend..."

# Create nginx proxy with widget injection
kubectl apply -f - <<YAML
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-widget-injection
data:
  default.conf: |
    upstream original_frontend {
        server frontend:80;
    }
    
    upstream ai_backend {
        server ai-assistant-all-in-one:80;
    }
    
    server {
        listen 80;
        server_name _;
        
        # Proxy all requests to original frontend
        location / {
            proxy_pass http://original_frontend;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            
            # Inject AI widget into HTML responses
            sub_filter '</body>' '
                <div id="ai-chat-widget" style="position:fixed;bottom:20px;right:20px;z-index:10000;font-family:sans-serif;">
                    <div id="chat-toggle" onclick="toggleAIChat()" style="background:#4285f4;color:white;padding:12px 20px;border-radius:25px;cursor:pointer;box-shadow:0 4px 12px rgba(66,133,244,0.3);">
                        💬 AI Assistant
                    </div>
                    <div id="chat-window" style="display:none;position:absolute;bottom:60px;right:0;width:350px;height:400px;background:white;border-radius:12px;box-shadow:0 8px 32px rgba(0,0,0,0.1);flex-direction:column;">
                        <div style="background:#4285f4;color:white;padding:16px;border-radius:12px 12px 0 0;display:flex;justify-content:space-between;align-items:center;">
                            <h3 style="margin:0;font-size:16px;">AI Shopping Assistant</h3>
                            <span onclick="toggleAIChat()" style="cursor:pointer;font-size:20px;">&times;</span>
                        </div>
                        <div id="chat-messages" style="flex:1;overflow-y:auto;padding:16px;background:#fafafa;">
                            <div style="background:#f1f3f4;padding:12px;border-radius:18px;margin-bottom:12px;">
                                Hi! I can help you find products, check orders, or answer questions about our boutique. What can I do for you?
                            </div>
                        </div>
                        <div style="padding:16px;border-top:1px solid #e0e0e0;">
                            <div style="display:flex;gap:8px;">
                                <input type="text" id="chat-input" placeholder="Ask me anything..." style="flex:1;padding:12px;border:1px solid #e0e0e0;border-radius:20px;outline:none;">
                                <button onclick="sendAIMessage()" style="background:#4285f4;color:white;border:none;padding:12px 20px;border-radius:20px;cursor:pointer;">Send</button>
                            </div>
                        </div>
                    </div>
                </div>
                
                <script>
                let aiChatOpen = false;
                let conversationId = "conv_" + Date.now();
                
                function toggleAIChat() {
                    const chatWindow = document.getElementById("chat-window");
                    aiChatOpen = !aiChatOpen;
                    chatWindow.style.display = aiChatOpen ? "flex" : "none";
                }
                
                function addAIMessage(content, type) {
                    const messages = document.getElementById("chat-messages");
                    const messageDiv = document.createElement("div");
                    messageDiv.style.cssText = "padding:12px;border-radius:18px;margin-bottom:12px;" + 
                        (type === "user" ? "background:#4285f4;color:white;margin-left:20%;" : "background:#f1f3f4;margin-right:20%;");
                    messageDiv.textContent = content;
                    messages.appendChild(messageDiv);
                    messages.scrollTop = messages.scrollHeight;
                }
                
                async function sendAIMessage() {
                    const input = document.getElementById("chat-input");
                    const message = input.value.trim();
                    if (!message) return;
                    
                    addAIMessage(message, "user");
                    input.value = "";
                    
                    try {
                        const response = await fetch("/api/ai-chat", {
                            method: "POST",
                            headers: {"Content-Type": "application/json"},
                            body: JSON.stringify({message: message, conversation_id: conversationId})
                        });
                        const data = await response.json();
                        addAIMessage(data.response, "ai");
                    } catch (error) {
                        addAIMessage("Sorry, I had trouble processing that. Please try again.", "ai");
                    }
                }
                
                document.getElementById("chat-input").addEventListener("keypress", function(e) {
                    if (e.key === "Enter") sendAIMessage();
                });
                </script>
            </body>';
            sub_filter_once on;
            sub_filter_types text/html;
        }
        
        # Route AI API calls to AI backend
        location /api/ai-chat {
            proxy_pass http://ai_backend;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
        }
    }
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend-with-ai-widget
spec:
  replicas: 1
  selector:
    matchLabels:
      app: frontend-with-ai-widget
  template:
    metadata:
      labels:
        app: frontend-with-ai-widget
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 80
        resources:
          requests:
            cpu: 20m
            memory: 32Mi
          limits:
            cpu: 100m
            memory: 128Mi
        volumeMounts:
        - name: nginx-config
          mountPath: /etc/nginx/conf.d
      volumes:
      - name: nginx-config
        configMap:
          name: nginx-widget-injection
---
apiVersion: v1
kind: Service
metadata:
  name: frontend-with-ai-widget
spec:
  type: LoadBalancer
  selector:
    app: frontend-with-ai-widget
  ports:
  - port: 80
    targetPort: 80
YAML

echo "Waiting for deployment..."
kubectl wait --for=condition=available --timeout=300s deployment/frontend-with-ai-widget

echo "Getting enhanced frontend URL..."
kubectl get service frontend-with-ai-widget

echo ""
echo "AI widget injection complete!"
echo "The enhanced frontend now includes AI chat overlay on the original boutique experience."
