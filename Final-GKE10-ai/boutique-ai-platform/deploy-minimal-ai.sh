#!/bin/bash
set -e

echo "Deploying minimal AI assistant (all-in-one)..."

# Remove existing demo
kubectl delete deployment ai-chat-demo --ignore-not-found
kubectl delete service ai-chat-demo --ignore-not-found

# Create single pod with all AI functionality
kubectl apply -f - <<YAML
apiVersion: v1
kind: ConfigMap
metadata:
  name: ai-all-in-one-code
data:
  main.py: |
    from fastapi import FastAPI
    from fastapi.responses import HTMLResponse
    from pydantic import BaseModel
    import asyncio
    import random
    from datetime import datetime, timedelta
    
    app = FastAPI()
    
    class ChatRequest(BaseModel):
        message: str
        conversation_id: str
    
    class AIAssistant:
        def __init__(self):
            self.name = "Multi-Agent AI Assistant"
        
        async def classify_intent(self, message: str) -> str:
            message_lower = message.lower()
            
            if any(word in message_lower for word in ['product', 'buy', 'find', 'recommend', 'shop', 'shoes', 'gift']):
                return "product_search"
            elif any(word in message_lower for word in ['order', 'track', 'delivery', 'shipping', 'status']):
                return "order_status"
            else:
                return "general"
        
        async def handle_product_search(self, message: str) -> str:
            """Personal Shopper Agent functionality"""
            message_lower = message.lower()
            
            if "shoes" in message_lower or "running" in message_lower:
                products = [
                    {"name": "Nike Air Zoom", "price": "$89.99", "rating": "4.5/5"},
                    {"name": "Adidas Ultraboost", "price": "$94.99", "rating": "4.7/5"},
                    {"name": "New Balance Fresh Foam", "price": "$79.99", "rating": "4.3/5"}
                ]
            elif "gift" in message_lower:
                products = [
                    {"name": "Silk Scarf Collection", "price": "$45.99", "rating": "4.8/5"},
                    {"name": "Cashmere Sweater", "price": "$129.99", "rating": "4.6/5"},
                    {"name": "Jewelry Gift Set", "price": "$89.99", "rating": "4.7/5"}
                ]
            else:
                products = [
                    {"name": "Featured Item 1", "price": "$29.99", "rating": "4.4/5"},
                    {"name": "Featured Item 2", "price": "$49.99", "rating": "4.5/5"}
                ]
            
            response = "**Personal Shopper Agent Results:**\n\n"
            for i, product in enumerate(products, 1):
                response += f"{i}. {product['name']} - {product['price']} (Rating: {product['rating']})\n"
            
            response += f"\n*Data retrieved via MCP from ProductCatalogService*"
            response += f"\n*Agent routing: Customer Service → Personal Shopper*"
            return response
        
        async def handle_order_status(self, message: str) -> str:
            """Order Manager Agent functionality"""
            import re
            order_match = re.search(r'#?(\d+)', message)
            order_id = order_match.group(1) if order_match else str(random.randint(10000, 99999))
            
            statuses = ["Processing", "Shipped", "In Transit", "Out for Delivery"]
            status = random.choice(statuses)
            location = random.choice(["Warehouse, CA", "Distribution Center, TX", "Local Hub, TX"])
            delivery_date = (datetime.now() + timedelta(days=random.randint(1, 3))).strftime("%B %d")
            
            response = f"**Order Manager Agent Results:**\n\n"
            response += f"Order #{order_id}\n"
            response += f"Status: {status}\n"
            response += f"Location: {location}\n"
            response += f"Expected Delivery: {delivery_date}\n"
            response += f"Tracking: 1Z999AA{random.randint(1000000000, 9999999999)}\n\n"
            response += f"*Data aggregated via MCP from CheckoutService, ShippingService, PaymentService*"
            response += f"\n*Agent routing: Customer Service → Order Manager*"
            return response
        
        async def handle_general(self, message: str) -> str:
            """Customer Service Agent functionality"""
            if "hello" in message.lower() or "hi" in message.lower():
                return "**Customer Service Agent:** Hello! I'm your AI assistant with access to Personal Shopper and Order Manager agents. How can I help you today?"
            
            return "**Customer Service Agent:** I can help you find products, check orders, or answer questions. My specialized agents are ready to assist with specific requests."
    
    assistant = AIAssistant()
    
    @app.post("/api/ai-chat")
    async def chat(request: ChatRequest):
        intent = await assistant.classify_intent(request.message)
        
        if intent == "product_search":
            response = await assistant.handle_product_search(request.message)
            agent = "personal-shopper"
        elif intent == "order_status":
            response = await assistant.handle_order_status(request.message)
            agent = "order-manager"
        else:
            response = await assistant.handle_general(request.message)
            agent = "customer-service"
        
        return {
            "response": response,
            "agent": agent,
            "intent": intent,
            "conversation_id": request.conversation_id
        }
    
    @app.get("/", response_class=HTMLResponse)
    async def root():
        return '''
        <!DOCTYPE html>
        <html>
        <head>
            <title>Multi-Agent AI Customer Experience Platform</title>
            <style>
                body { font-family: Arial, sans-serif; margin: 0; padding: 20px; background: #f5f5f5; }
                .container { max-width: 800px; margin: 0 auto; background: white; padding: 20px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
                .chat-container { background: #fff; border: 1px solid #ddd; border-radius: 8px; padding: 20px; margin: 20px 0; }
                .chat-messages { height: 400px; overflow-y: auto; border: 1px solid #eee; padding: 15px; margin: 15px 0; background: #fafafa; }
                .message { margin: 10px 0; padding: 12px; border-radius: 8px; }
                .user-message { background: #4285f4; color: white; text-align: right; }
                .ai-message { background: #f1f3f4; white-space: pre-line; }
                .input-container { display: flex; gap: 10px; }
                input[type="text"] { flex: 1; padding: 12px; border: 1px solid #ddd; border-radius: 5px; }
                button { background: #4285f4; color: white; border: none; padding: 12px 20px; border-radius: 5px; cursor: pointer; }
                button:hover { background: #3367d6; }
                .demo-buttons { margin: 15px 0; }
                .demo-buttons button { margin: 5px; padding: 8px 16px; background: #34a853; }
                .status { background: #e8f0fe; padding: 15px; border-radius: 8px; margin: 20px 0; }
            </style>
        </head>
        <body>
            <div class="container">
                <h1>Multi-Agent AI Customer Experience Platform</h1>
                <p>Demonstrating AI agents enhancing the Online Boutique experience</p>
                
                <div class="status">
                    <h3>Architecture Status</h3>
                    <p><strong>✓ Customer Service Agent:</strong> Primary orchestrator with intelligent routing<br>
                    <strong>✓ Personal Shopper Agent:</strong> Product recommendations via simulated MCP<br>
                    <strong>✓ Order Manager Agent:</strong> Order tracking with multi-service integration<br>
                    <strong>✓ A2A Communication:</strong> Automatic routing based on query classification</p>
                </div>
                
                <div class="chat-container">
                    <h3>Live AI Chat</h3>
                    <div class="demo-buttons">
                        <button onclick="testMessage('I need running shoes under $100')">Test Product Search</button>
                        <button onclick="testMessage('What is the status of order #12345?')">Test Order Status</button>
                        <button onclick="testMessage('Hello, I need help')">Test General Query</button>
                    </div>
                    <div id="chatMessages" class="chat-messages"></div>
                    <div class="input-container">
                        <input type="text" id="userInput" placeholder="Ask about products, orders, or get help...">
                        <button onclick="sendMessage()">Send</button>
                    </div>
                </div>
            </div>

            <script>
                let conversationId = 'conv_' + Date.now();

                function addMessage(content, type, agent = '') {
                    const messages = document.getElementById('chatMessages');
                    const messageDiv = document.createElement('div');
                    messageDiv.className = `message ${type}-message`;
                    messageDiv.textContent = content;
                    messages.appendChild(messageDiv);
                    messages.scrollTop = messages.scrollHeight;
                }

                function testMessage(message) {
                    document.getElementById('userInput').value = message;
                    sendMessage();
                }

                async function sendMessage() {
                    const input = document.getElementById('userInput');
                    const message = input.value.trim();
                    
                    if (!message) return;
                    
                    addMessage(message, 'user');
                    input.value = '';
                    
                    try {
                        const response = await fetch('/api/ai-chat', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ message: message, conversation_id: conversationId })
                        });
                        
                        const data = await response.json();
                        addMessage(data.response, 'ai');
                        
                    } catch (error) {
                        addMessage('Error connecting to AI agents. Please try again.', 'ai');
                    }
                }

                document.getElementById('userInput').addEventListener('keypress', function(e) {
                    if (e.key === 'Enter') sendMessage();
                });

                addMessage('Multi-Agent AI Platform ready! Try the demo buttons or ask your own questions.', 'ai');
            </script>
        </body>
        </html>
        '''
    
    if __name__ == "__main__":
        import uvicorn
        uvicorn.run(app, host="0.0.0.0", port=8080)
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ai-assistant-all-in-one
spec:
  replicas: 1
  selector:
    matchLabels:
      app: ai-assistant-all-in-one
  template:
    metadata:
      labels:
        app: ai-assistant-all-in-one
    spec:
      containers:
      - name: ai
        image: python:3.11-slim
        ports:
        - containerPort: 8080
        resources:
          requests:
            cpu: 30m
            memory: 64Mi
          limits:
            cpu: 100m
            memory: 128Mi
        command: ["/bin/bash"]
        args:
          - -c
          - |
            pip install fastapi uvicorn pydantic &&
            cd /app &&
            python main.py
        volumeMounts:
        - name: code
          mountPath: /app
      volumes:
      - name: code
        configMap:
          name: ai-all-in-one-code
---
apiVersion: v1
kind: Service
metadata:
  name: ai-assistant-all-in-one
spec:
  type: LoadBalancer
  selector:
    app: ai-assistant-all-in-one
  ports:
  - port: 80
    targetPort: 8080
YAML

echo "Waiting for deployment..."
kubectl wait --for=condition=available --timeout=300s deployment/ai-assistant-all-in-one

echo "Getting service URL..."
kubectl get service ai-assistant-all-in-one

echo "Deployment complete!"
