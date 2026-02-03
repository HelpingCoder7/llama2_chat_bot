# Medical AI Chat Application

A Flask-based chat application powered by Llama-2 fine-tuned for medical assistance. Features a modern web interface and REST API endpoints.

## Features

- 🏥 Medical AI Assistant powered by Llama-2 with LoRA adapters
- 💬 Real-time chat interface with responsive design
- 🔄 REST API endpoints for integration
- 🐳 Multi-stage Docker build for optimized images
- ⚡ GPU support with CUDA
- 🔒 Non-root user execution for security
- 📊 Model quantization (4-bit) for efficient inference
- 🏥 System instruction for medical context

## Project Structure

```
.
├── app.py                      # Flask application
├── main.py                     # Original inference script
├── requirements.txt            # Python dependencies
├── Dockerfile                  # Multi-stage Docker build
├── docker-compose.yml          # Docker Compose configuration
├── .dockerignore              # Docker build optimization
├── llama-2-medi_ai/           # Fine-tuned model and adapters
│   ├── adapter_config.json
│   ├── adapter_model.safetensors
│   ├── tokenizer.model
│   ├── tokenizer.json
│   └── ...
└── templates/
    └── chat.html              # Web interface
```

## Prerequisites

- Python 3.10+
- CUDA 12.1 (for GPU support)
- 16GB RAM (recommended)
- 30GB+ disk space (for models)
- Docker and Docker Compose (for containerized deployment)

## Local Setup

### 1. Create Virtual Environment

```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

### 2. Install Dependencies

```bash
pip install -r requirements.txt
```

### 3. Run the Application

```bash
python app.py
```

The application will start on `http://localhost:5000`

## API Endpoints

### Health Check

```bash
GET /api/health
```

Response:
```json
{
  "status": "healthy",
  "model_loaded": true
}
```

### Chat Endpoint

```bash
POST /api/chat
Content-Type: application/json

{
  "message": "What is diabetes?"
}
```

Response:
```json
{
  "user_message": "What is diabetes?",
  "bot_response": "Diabetes is a chronic condition...",
  "status": "success"
}
```

### Stream Endpoint (for real-time responses)

```bash
POST /api/chat/stream
Content-Type: application/json

{
  "message": "What is diabetes?"
}
```

## Docker Deployment

### Build the Docker Image

```bash
docker build -t medical-ai-chat:latest .
```

### Run with Docker

```bash
docker run --gpus all -p 5000:5000 medical-ai-chat:latest
```

### Run with Docker Compose

```bash
docker-compose up -d
```

### View Logs

```bash
docker-compose logs -f medical-ai-chat
```

### Stop the Container

```bash
docker-compose down
```

## Docker Image Information

### Multi-Stage Build Benefits

1. **Stage 1 (Builder)**: 
   - Installs build tools and dependencies
   - Creates a large intermediate image
   - Not included in final image

2. **Stage 2 (Runtime)**:
   - Only includes runtime dependencies
   - Copies pre-built packages from builder stage
   - Significantly smaller final image size
   - Improves security with reduced attack surface

### Image Optimization

- Uses NVIDIA CUDA base image for GPU support
- 4-bit model quantization for reduced memory usage
- Non-root user execution for enhanced security
- Health checks for monitoring
- Minimal runtime dependencies

## Configuration

### Environment Variables

- `FLASK_ENV`: Set to `production` for deployment
- `CUDA_VISIBLE_DEVICES`: GPU device IDs (default: 0)
- `TORCH_HOME`: PyTorch cache directory
- `HF_HOME`: Hugging Face cache directory

### Model Configuration

Edit the following in `app.py`:

```python
SYSTEM_INSTRUCTION = (
    "You are a medical AI assistant. "
    "Read the clinical request and answer clearly in natural language. "
    # ... customize as needed
)

NEW_MODEL_PATH = "llama-2-medi_ai"
BASE_MODEL_NAME = "NousResearch/Llama-2-7b-chat-hf"
```

## Performance Tips

1. **GPU Memory**: The model runs in 4-bit quantization to fit in 8-12GB VRAM
2. **Batch Processing**: Current implementation handles single requests; modify for batch processing
3. **Caching**: Use Docker volumes to cache models between runs
4. **Response Length**: Adjust `max_length` parameter in `generate_response()` function

## Troubleshooting

### Out of Memory Errors

- Reduce `max_length` in the response generation
- Ensure only one inference runs at a time
- Check available GPU memory: `nvidia-smi`

### Model Loading Issues

- Verify model files exist in `llama-2-medi_ai/` directory
- Check internet connection for downloading base model on first run
- Ensure `transformers` and `peft` are correctly installed

### API Connection Issues

- Ensure Flask app is running on port 5000
- Check firewall settings
- Verify health endpoint: `curl http://localhost:5000/api/health`

## Usage Examples

### Using cURL

```bash
curl -X POST http://localhost:5000/api/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "What are symptoms of hypertension?"}'
```

### Using Python

```python
import requests

url = "http://localhost:5000/api/chat"
data = {"message": "What is a fever?"}
response = requests.post(url, json=data)
print(response.json())
```

### Using JavaScript/Fetch

```javascript
fetch('http://localhost:5000/api/chat', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({ message: 'What is blood pressure?' })
})
.then(r => r.json())
.then(data => console.log(data.bot_response));
```

## Model Details

- **Base Model**: Llama-2-7b-chat-hf
- **Fine-tuning**: LoRA adapters for medical domain
- **Quantization**: 4-bit NF4 quantization
- **Context Length**: 4096 tokens (standard Llama-2)
- **Response Max Length**: Configurable (default: 500 tokens)

## System Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| RAM | 12GB | 16GB+ |
| VRAM | 8GB | 12GB+ |
| Disk | 30GB | 50GB |
| CPU | 4 cores | 8+ cores |
| GPU | Any NVIDIA | RTX 3070+ |

## Security Considerations

1. **Authentication**: Add API key authentication before production deployment
2. **Rate Limiting**: Implement rate limiting on API endpoints
3. **Input Validation**: Current implementation validates message field
4. **HTTPS**: Use reverse proxy (nginx, Apache) with SSL in production
5. **Non-root User**: Docker runs as non-root `appuser`

## Development Roadmap

- [ ] Add user authentication and API keys
- [ ] Implement conversation history/memory
- [ ] Add request rate limiting
- [ ] Support for multiple models
- [ ] Async request handling with Celery
- [ ] Admin dashboard for monitoring
- [ ] Fine-tuning interface for custom models
- [ ] Multi-language support

## Contributing

Feel free to submit issues and enhancement requests!

## License

This project is provided as-is for medical AI research and education purposes.

## Support

For issues or questions, please create an issue in the repository.

## Disclaimer

This AI assistant is designed for educational and research purposes. For any real medical advice, please consult with qualified healthcare professionals. The model's responses should not be used as a substitute for professional medical diagnosis or treatment.
