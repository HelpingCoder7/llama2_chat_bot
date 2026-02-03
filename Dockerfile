# Multi-stage Dockerfile for Medical AI Chat Application
# Stage 1: Builder - Install dependencies
FROM nvidia/cuda:12.1.0-devel-ubuntu22.04 as builder

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# Install Python and build tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3.10 \
    python3.10-dev \
    python3-pip \
    build-essential \
    git \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt /tmp/requirements.txt

RUN python3.10 -m pip install --upgrade pip setuptools wheel && \
    python3.10 -m pip install --target /opt/python -r /tmp/requirements.txt


# Stage 2: Runtime - Final application image
FROM nvidia/cuda:12.1.0-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    FLASK_APP=app.py \
    FLASK_ENV=production \
    TORCH_HOME=/app/cache/torch \
    HF_HOME=/app/cache/huggingface \
    CUDA_VISIBLE_DEVICES=0 \
    PYTHONPATH=/opt/python:$PYTHONPATH

# Install minimal runtime dependencies
# RUN apt-get update && apt-get install -y --no-install-recommends \
#     python3.10 \
#     curl \
#     && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3.10 \
    python3-pip \
    python3.10-dev \
    build-essential \
    libatlas-base-dev \
    liblapack-dev \
    gfortran \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Create app directory
WORKDIR /app

# Create necessary directories
RUN mkdir -p /app/cache/torch /app/cache/huggingface /app/templates

# Copy installed Python packages from builder
COPY --from=builder /opt/python /opt/python

# Copy application files
COPY app.py /app/
COPY config.py /app/
COPY requirements.txt /app/
COPY templates/chat.html /app/templates/

# Copy model files
COPY llama-2-medi_ai /app/llama-2-medi_ai/

# Create non-root user for security
RUN useradd -m -u 1000 appuser && \
    chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:5000/api/health || exit 1

# Expose port
EXPOSE 5000

# Run the application
CMD ["python3.10", "app.py"]
