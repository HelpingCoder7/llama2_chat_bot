# Quick Start Guide - Medical AI Chat Application

## 🚀 Getting Started in 5 Minutes

### Option 1: Local Installation (Recommended for Development)

#### Prerequisites
- Python 3.10+
- NVIDIA GPU with CUDA support (or use CPU mode)
- 16GB+ RAM
- 30GB+ disk space

#### Steps

1. **Clone/Access the Repository**
   ```bash
   cd /path/to/llama-2-medi_ai-20260201T150956Z-3-001
   ```

2. **Create Virtual Environment**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install Dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Run the Application**
   ```bash
   python app.py
   ```

5. **Access the Chat Interface**
   - Open your browser: `http://localhost:5000`
   - Start chatting with the medical AI!

---

### Option 2: Docker Deployment (Recommended for Production)

#### Prerequisites
- Docker Desktop with NVIDIA Container Runtime
- 30GB+ disk space

#### Using the Helper Script (Easiest)

1. **Make the script executable**
   ```bash
   chmod +x docker-helper.sh
   ```

2. **Build the image**
   ```bash
   ./docker-helper.sh build
   ```

3. **Run the container**
   ```bash
   ./docker-helper.sh run
   ```

4. **Access the application**
   - Open your browser: `http://localhost:5000`

---

#### Using Docker Compose (Simple)

1. **Start the application**
   ```bash
   docker-compose up -d
   ```

2. **View logs**
   ```bash
   docker-compose logs -f medical-ai-chat
   ```

3. **Stop the application**
   ```bash
   docker-compose down
   ```

---

#### Using Docker CLI (Manual)

1. **Build the image**
   ```bash
   docker build -t medical-ai-chat:latest .
   ```

2. **Run with GPU**
   ```bash
   docker run --gpus all -p 5000:5000 medical-ai-chat:latest
   ```

3. **Or run with CPU (slower)**
   ```bash
   docker run -p 5000:5000 medical-ai-chat:latest
   ```

---

## 📝 Usage Examples

### Via Web Interface
1. Navigate to `http://localhost:5000`
2. Type your medical question in the chat box
3. Press Send or hit Enter
4. Wait for the AI response

### Via API with cURL
```bash
curl -X POST http://localhost:5000/api/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "What is diabetes?"}'
```

### Via Python
```python
import requests

response = requests.post(
    'http://localhost:5000/api/chat',
    json={'message': 'What are symptoms of fever?'}
)
print(response.json()['bot_response'])
```

### Via JavaScript
```javascript
fetch('http://localhost:5000/api/chat', {
  method: 'POST',
  headers: {'Content-Type': 'application/json'},
  body: JSON.stringify({message: 'What is hypertension?'})
})
.then(r => r.json())
.then(data => console.log(data.bot_response));
```

---

## 🔧 Helpful Commands

### Using Docker Helper Script
```bash
# View all available commands
./docker-helper.sh help

# Check if container is healthy
./docker-helper.sh health

# View container logs
./docker-helper.sh logs

# Open shell inside container
./docker-helper.sh shell

# Stop the container
./docker-helper.sh stop

# Clean up everything
./docker-helper.sh clean
```

### Using Docker Compose
```bash
# Start in background
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Remove volumes too
docker-compose down -v
```

### Using Docker CLI
```bash
# Check running containers
docker ps

# View container logs
docker logs <container_id>

# Enter container shell
docker exec -it <container_id> /bin/bash

# Check container stats
docker stats <container_id>
```

---

## 📊 Monitoring

### Check if Model is Loaded
```bash
curl http://localhost:5000/api/health
```

Response should include `"model_loaded": true`

### View Container Logs
```bash
# If using docker-compose
docker-compose logs -f medical-ai-chat

# If using docker directly
docker logs -f <container_id>
```

### Monitor GPU Usage
```bash
nvidia-smi -l 1  # Updates every second
```

---

## ⚡ Performance Tips

1. **First Query Might Be Slow**: Model loads on first use (~30-60 seconds)
2. **GPU Required**: CPU-only mode is very slow (not practical)
3. **Model Quantization**: Uses 4-bit quantization for efficiency
4. **Memory Usage**: Typically 8-12GB VRAM
5. **Response Time**: ~10-30 seconds per query (depending on model and query length)

---

## 🐛 Troubleshooting

### "Port 5000 already in use"
```bash
# Kill the process using port 5000
lsof -ti:5000 | xargs kill -9
# Or run on a different port (modify docker-compose.yml)
```

### "CUDA out of memory"
- Reduce `MAX_RESPONSE_LENGTH` in config
- Use docker-compose to allocate more memory
- Run on CPU mode (slower)

### "Model files not found"
- Ensure `llama-2-medi_ai/` directory exists
- Check all model files are present
- Run from the correct directory

### "Connection refused"
- Ensure container is running: `docker ps`
- Check health: `curl http://localhost:5000/api/health`
- View logs: `docker-compose logs`

### "Model loading takes too long"
- First time always takes longer (downloading models)
- Subsequent runs are faster
- Use Docker volumes to cache models between runs

---

## 📚 Next Steps

1. **Customize System Instructions**: Edit `SYSTEM_INSTRUCTION` in `app.py`
2. **Add Authentication**: Implement API key validation
3. **Deploy to Cloud**: Use AWS, GCP, or Azure
4. **Add Database**: Store conversation history
5. **Fine-tune Model**: Adapt to your specific domain

---

## 🆘 Getting Help

1. Check logs: `docker-compose logs medical-ai-chat`
2. Verify health: `curl http://localhost:5000/api/health`
3. Review README_CHAT_APP.md for detailed documentation
4. Check GPU: `nvidia-smi`

---

## 📋 Checklist Before Deployment

- [ ] Model files are present in `llama-2-medi_ai/` directory
- [ ] Requirements installed or Docker image built
- [ ] Port 5000 is available (or configure alternate port)
- [ ] GPU drivers installed (if using GPU)
- [ ] At least 16GB RAM available
- [ ] At least 30GB free disk space
- [ ] Internet connection (for first model download)

---

Enjoy your Medical AI Chat Application! 🎉
