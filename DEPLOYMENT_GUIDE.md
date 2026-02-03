# Deployment Guide - Medical AI Chat Application

## 🌍 Deployment Platforms

This guide covers deploying the Medical AI Chat Application to various platforms.

---

## 🖥️ Local Machine Deployment

### Prerequisites
- Python 3.10+
- NVIDIA GPU (optional, uses CPU if not available)
- CUDA 12.1 (if using GPU)
- 16GB+ RAM

### Steps

1. **Install Dependencies**
   ```bash
   python -m venv venv
   source venv/bin/activate
   pip install -r requirements.txt
   ```

2. **Run Application**
   ```bash
   python app.py
   ```

3. **Access**
   ```
   http://localhost:5000
   ```

---

## 🐳 Docker Deployment

### Prerequisites
- Docker Desktop
- NVIDIA Container Runtime (for GPU support)

### Quick Start

```bash
# Build image
docker build -t medical-ai-chat:latest .

# Run with GPU
docker run --gpus all -p 5000:5000 medical-ai-chat:latest

# Or use docker-compose
docker-compose up -d
```

### Access
```
http://localhost:5000
```

---

## ☁️ Cloud Deployment

### AWS Deployment

#### Option 1: EC2 with Docker

**Prerequisites**
- AWS Account
- EC2 instance (p3.2xlarge with GPU recommended)
- AMI: Deep Learning AMI (CUDA 12, Docker pre-installed)

**Steps**

1. **Launch EC2 Instance**
   ```bash
   # Instance type: p3.2xlarge (GPU)
   # Root volume: 50GB gp3
   # Security group: Allow ports 5000, 22
   ```

2. **Connect and Clone Repository**
   ```bash
   ssh -i your-key.pem ubuntu@your-instance-ip
   git clone <your-repo>
   cd medical-ai-chat
   ```

3. **Setup and Run**
   ```bash
   # Using Docker
   docker-compose up -d
   
   # Or local Python
   python -m venv venv
   source venv/bin/activate
   pip install -r requirements.txt
   python app.py
   ```

4. **Access Application**
   ```
   http://your-instance-ip:5000
   ```

#### Option 2: AWS SageMaker

1. **Create Notebook Instance**
   - Type: ml.p3.2xlarge
   - Lifecycle: Clone repository

2. **In Notebook**
   ```bash
   !pip install -r requirements.txt
   !python app.py
   ```

3. **Expose Port**
   - Update security group to allow port 5000

#### Option 3: ECS (Elastic Container Service)

1. **Create ECR Repository**
   ```bash
   aws ecr create-repository --repository-name medical-ai-chat
   ```

2. **Build and Push Image**
   ```bash
   aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
   
   docker build -t medical-ai-chat:latest .
   
   docker tag medical-ai-chat:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/medical-ai-chat:latest
   
   docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/medical-ai-chat:latest
   ```

3. **Create ECS Task Definition**
   ```json
   {
     "family": "medical-ai-chat",
     "networkMode": "awsvpc",
     "requiresCompatibilities": ["FARGATE"],
     "cpu": "4096",
     "memory": "30720",
     "containerDefinitions": [
       {
         "name": "medical-ai-chat",
         "image": "<account-id>.dkr.ecr.us-east-1.amazonaws.com/medical-ai-chat:latest",
         "portMappings": [
           {
             "containerPort": 5000,
             "hostPort": 5000,
             "protocol": "tcp"
           }
         ],
         "environment": [
           {"name": "CUDA_VISIBLE_DEVICES", "value": "0"}
         ]
       }
     ]
   }
   ```

4. **Create ECS Service**
   - Cluster: Create or select
   - Task definition: medical-ai-chat
   - Launch type: FARGATE
   - Replicas: 1
   - Load balancer: Application Load Balancer

---

### Google Cloud Platform (GCP) Deployment

#### Option 1: Compute Engine with Docker

**Steps**

1. **Create VM Instance**
   ```bash
   gcloud compute instances create medical-ai-chat \
     --image-family=deep-learning-platform-ubuntu \
     --image-project=deeplearning-platform-release \
     --machine-type=n1-standard-8 \
     --accelerator=type=nvidia-tesla-t4,count=1 \
     --zone=us-central1-a
   ```

2. **Connect and Setup**
   ```bash
   gcloud compute ssh medical-ai-chat --zone=us-central1-a
   
   git clone <your-repo>
   cd medical-ai-chat
   docker-compose up -d
   ```

3. **Configure Firewall**
   ```bash
   gcloud compute firewall-rules create allow-5000 \
     --allow=tcp:5000 \
     --source-ranges=0.0.0.0/0
   ```

#### Option 2: Cloud Run

**Note**: Cloud Run doesn't support GPUs, but can work for CPU inference

1. **Build and Push to Container Registry**
   ```bash
   docker build -t gcr.io/your-project/medical-ai-chat .
   docker push gcr.io/your-project/medical-ai-chat
   ```

2. **Deploy to Cloud Run**
   ```bash
   gcloud run deploy medical-ai-chat \
     --image gcr.io/your-project/medical-ai-chat \
     --platform managed \
     --region us-central1 \
     --memory 32Gi \
     --cpu 4
   ```

#### Option 3: Vertex AI

1. **Create Custom Training Job**
   - Container image: gcr.io/your-project/medical-ai-chat
   - Machine type: n1-standard-8 with 1x T4 GPU
   - Replicas: 1

2. **Deploy to Endpoint**
   - Create endpoint
   - Deploy model to endpoint
   - Set traffic to 100%

---

### Microsoft Azure Deployment

#### Option 1: Virtual Machine

1. **Create GPU VM**
   ```bash
   az group create --name medical-ai --location eastus
   
   az vm create \
     --resource-group medical-ai \
     --name medical-ai-vm \
     --image UbuntuLTS \
     --size Standard_NC6s_v3
   ```

2. **Install Dependencies and Run**
   ```bash
   ssh azureuser@your-vm-ip
   
   # Install Docker
   curl -fsSL https://get.docker.com -o get-docker.sh
   sudo sh get-docker.sh
   
   # Run application
   docker-compose up -d
   ```

#### Option 2: Azure Container Instances (ACI)

```bash
az container create \
  --resource-group medical-ai \
  --name medical-ai-chat \
  --image your-registry.azurecr.io/medical-ai-chat:latest \
  --cpu 4 \
  --memory 32 \
  --port 5000 \
  --environment-variables CUDA_VISIBLE_DEVICES=0
```

#### Option 3: Azure Kubernetes Service (AKS)

1. **Create AKS Cluster**
   ```bash
   az aks create \
     --resource-group medical-ai \
     --name medical-ai-aks \
     --node-count 1 \
     --vm-set-type VirtualMachineScaleSets \
     --load-balancer-sku standard \
     --gpu-instance-profile K80
   ```

2. **Deploy Application**
   ```bash
   kubectl apply -f deployment.yaml
   ```

---

## 🔄 Production Best Practices

### 1. Reverse Proxy (Nginx)

```nginx
upstream medical_ai {
    server 127.0.0.1:5000;
}

server {
    listen 80;
    server_name your-domain.com;
    
    location / {
        proxy_pass http://medical_ai;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    
    location /api/ {
        proxy_pass http://medical_ai;
        proxy_buffering off;
    }
}
```

### 2. HTTPS/SSL (Let's Encrypt)

```bash
# Install Certbot
sudo apt-get install certbot python3-certbot-nginx

# Get certificate
sudo certbot certonly --standalone -d your-domain.com

# Auto-renew
sudo systemctl enable certbot.timer
```

### 3. Process Manager (Gunicorn + Supervisor)

**requirements-prod.txt**
```
gunicorn==21.2.0
```

**gunicorn_config.py**
```python
workers = 4
worker_class = "sync"
bind = "0.0.0.0:5000"
timeout = 120
max_requests = 1000
```

**supervisor.conf**
```ini
[program:medical-ai-chat]
command=/home/app/venv/bin/gunicorn -c gunicorn_config.py app:app
directory=/home/app
user=app
autostart=true
autorestart=true
startsecs=10
stopwaitsecs=10
```

### 4. Logging and Monitoring

```bash
# Install monitoring tools
pip install prometheus-flask-exporter
pip install python-json-logger

# Run with PM2
npm install -g pm2
pm2 start app.py --name "medical-ai-chat"
```

### 5. Health Checks and Auto-Recovery

```bash
# Docker health check (already in Dockerfile)
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:5000/api/health || exit 1

# Kubernetes liveness probe
livenessProbe:
  httpGet:
    path: /api/health
    port: 5000
  initialDelaySeconds: 30
  periodSeconds: 10
```

---

## 📊 Scaling Considerations

### Horizontal Scaling

```bash
# Docker Swarm
docker service create --replicas 3 medical-ai-chat:latest

# Kubernetes
kubectl scale deployment medical-ai-chat --replicas=3
```

### Load Balancing

Use load balancer for distributing traffic:
- AWS ALB (Application Load Balancer)
- Google Cloud Load Balancing
- Azure Load Balancer
- Nginx

### Caching

```python
from functools import lru_cache
from flask_caching import Cache

cache = Cache(app, config={'CACHE_TYPE': 'redis'})

@app.route('/api/chat', methods=['POST'])
@cache.cached(timeout=300, key_prefix='chat_')
def chat():
    # Implementation
    pass
```

---

## 🔒 Security Checklist

- [ ] Use HTTPS/SSL certificates
- [ ] Enable firewall rules
- [ ] Use API keys/authentication
- [ ] Implement rate limiting
- [ ] Run as non-root user
- [ ] Keep dependencies updated
- [ ] Use environment variables for secrets
- [ ] Enable logging and monitoring
- [ ] Regular backups
- [ ] Security patches applied

---

## 📈 Performance Optimization

### Model Optimization
```python
# Already implemented: 4-bit quantization
# Can add: torch.jit, ONNX export, quantization-aware training
```

### Caching
- Cache model on container
- Use Redis for response caching
- Implement CDN for static files

### Database
- Use PostgreSQL for history
- Redis for sessions
- Elasticsearch for logging

---

## 🚀 Continuous Deployment

### GitHub Actions Example

```yaml
name: Deploy to Production

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      
      - name: Build Docker image
        run: docker build -t medical-ai-chat:${{ github.sha }} .
      
      - name: Push to registry
        run: |
          echo "${{ secrets.REGISTRY_PASSWORD }}" | docker login -u "${{ secrets.REGISTRY_USERNAME }}" --password-stdin
          docker push medical-ai-chat:${{ github.sha }}
      
      - name: Deploy to production
        run: |
          ssh user@prod-server 'docker pull medical-ai-chat:${{ github.sha }} && docker-compose up -d'
```

---

## 🆘 Troubleshooting Deployment

### Out of Memory
```bash
# Increase swap
sudo fallocate -l 8G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

### GPU Not Detected
```bash
# Check GPU
nvidia-smi

# Verify Docker GPU support
docker run --rm --gpus all nvidia/cuda:12.1-runtime-ubuntu22.04 nvidia-smi
```

### Slow Response Times
- Check GPU utilization: `nvidia-smi`
- Monitor memory: `free -h`
- Check network latency: `ping`

---

## 📞 Support

For deployment issues:
1. Check logs: `docker-compose logs -f`
2. Verify health: `curl http://localhost:5000/api/health`
3. Check GPU: `nvidia-smi`
4. Review documentation

---

*Last Updated: February 2, 2026*
