.PHONY: help install run run-gpu run-cpu docker-build docker-run docker-stop docker-logs docker-shell docker-clean compose-up compose-down compose-logs clean lint format test

# Color output
RED := \033[0;31m
GREEN := \033[0;32m
YELLOW := \033[1;33m
BLUE := \033[0;34m
NC := \033[0m # No Color

# Variables
IMAGE_NAME := medical-ai-chat
IMAGE_TAG := latest
CONTAINER_NAME := medical-ai-chat
PORT := 5000
VENV := venv

help:
	@echo "$(BLUE)Medical AI Chat Application - Makefile$(NC)"
	@echo ""
	@echo "$(YELLOW)Local Development:$(NC)"
	@echo "  make install          - Install Python dependencies"
	@echo "  make run              - Run Flask app locally (GPU)"
	@echo "  make run-cpu          - Run Flask app locally (CPU)"
	@echo "  make clean            - Remove virtual environment and cache"
	@echo ""
	@echo "$(YELLOW)Docker Commands:$(NC)"
	@echo "  make docker-build     - Build Docker image"
	@echo "  make docker-run       - Run Docker container (GPU)"
	@echo "  make docker-run-cpu   - Run Docker container (CPU)"
	@echo "  make docker-stop      - Stop Docker container"
	@echo "  make docker-logs      - View container logs"
	@echo "  make docker-shell     - Open shell in container"
	@echo "  make docker-clean     - Remove container and image"
	@echo ""
	@echo "$(YELLOW)Docker Compose:$(NC)"
	@echo "  make compose-up       - Start with docker-compose"
	@echo "  make compose-down     - Stop docker-compose"
	@echo "  make compose-logs     - View compose logs"
	@echo ""
	@echo "$(YELLOW)Code Quality:$(NC)"
	@echo "  make lint             - Run linter (if installed)"
	@echo "  make format           - Format code (if installed)"
	@echo "  make test             - Run tests (if available)"
	@echo ""

# Local Development

install:
	@echo "$(BLUE)Installing Python dependencies...$(NC)"
	python -m venv $(VENV)
	. $(VENV)/bin/activate && pip install -r requirements.txt
	@echo "$(GREEN)✓ Dependencies installed$(NC)"
	@echo "$(YELLOW)Activate with: source $(VENV)/bin/activate$(NC)"

run: install
	@echo "$(BLUE)Running Flask app (GPU mode)...$(NC)"
	. $(VENV)/bin/activate && python app.py

run-cpu: install
	@echo "$(BLUE)Running Flask app (CPU mode)...$(NC)"
	. $(VENV)/bin/activate && CUDA_VISIBLE_DEVICES="" python app.py

# Docker Commands

docker-build:
	@echo "$(BLUE)Building Docker image: $(IMAGE_NAME):$(IMAGE_TAG)$(NC)"
	docker build -t $(IMAGE_NAME):$(IMAGE_TAG) .
	@echo "$(GREEN)✓ Docker image built successfully$(NC)"

docker-run: docker-build
	@echo "$(BLUE)Running Docker container (GPU mode)...$(NC)"
	@if docker ps -a --format '{{.Names}}' | grep -q "^$(CONTAINER_NAME)$$"; then \
		echo "$(YELLOW)Stopping existing container...$(NC)"; \
		docker stop $(CONTAINER_NAME) 2>/dev/null || true; \
		docker rm $(CONTAINER_NAME) 2>/dev/null || true; \
	fi
	docker run -d --gpus all -p $(PORT):5000 --name $(CONTAINER_NAME) $(IMAGE_NAME):$(IMAGE_TAG)
	@echo "$(GREEN)✓ Container started$(NC)"
	@echo "$(YELLOW)Access at: http://localhost:$(PORT)$(NC)"
	@sleep 3 && make docker-health

docker-run-cpu: docker-build
	@echo "$(BLUE)Running Docker container (CPU mode)...$(NC)"
	@if docker ps -a --format '{{.Names}}' | grep -q "^$(CONTAINER_NAME)$$"; then \
		echo "$(YELLOW)Stopping existing container...$(NC)"; \
		docker stop $(CONTAINER_NAME) 2>/dev/null || true; \
		docker rm $(CONTAINER_NAME) 2>/dev/null || true; \
	fi
	docker run -d -p $(PORT):5000 --name $(CONTAINER_NAME) $(IMAGE_NAME):$(IMAGE_TAG)
	@echo "$(GREEN)✓ Container started (CPU mode)$(NC)"
	@echo "$(YELLOW)Access at: http://localhost:$(PORT)$(NC)"
	@sleep 3 && make docker-health

docker-stop:
	@echo "$(BLUE)Stopping Docker container...$(NC)"
	@if docker ps --format '{{.Names}}' | grep -q "^$(CONTAINER_NAME)$$"; then \
		docker stop $(CONTAINER_NAME); \
		echo "$(GREEN)✓ Container stopped$(NC)"; \
	else \
		echo "$(YELLOW)Container not running$(NC)"; \
	fi

docker-logs:
	@echo "$(BLUE)Container logs:$(NC)"
	docker logs -f $(CONTAINER_NAME)

docker-shell:
	@echo "$(BLUE)Opening shell in container...$(NC)"
	docker exec -it $(CONTAINER_NAME) /bin/bash

docker-health:
	@echo "$(BLUE)Checking container health...$(NC)"
	@curl -s http://localhost:$(PORT)/api/health | python -m json.tool || echo "$(RED)Health check failed$(NC)"

docker-clean:
	@echo "$(BLUE)Cleaning up Docker resources...$(NC)"
	@docker stop $(CONTAINER_NAME) 2>/dev/null || true
	@docker rm $(CONTAINER_NAME) 2>/dev/null || true
	@docker rmi $(IMAGE_NAME):$(IMAGE_TAG) 2>/dev/null || true
	@echo "$(GREEN)✓ Cleanup complete$(NC)"

# Docker Compose

compose-up:
	@echo "$(BLUE)Starting with docker-compose...$(NC)"
	docker-compose up -d
	@echo "$(GREEN)✓ Services started$(NC)"
	@sleep 3 && make docker-health

compose-down:
	@echo "$(BLUE)Stopping docker-compose...$(NC)"
	docker-compose down
	@echo "$(GREEN)✓ Services stopped$(NC)"

compose-logs:
	@echo "$(BLUE)Docker Compose logs:$(NC)"
	docker-compose logs -f medical-ai-chat

# Code Quality

lint:
	@echo "$(BLUE)Running linter...$(NC)"
	@command -v pylint >/dev/null 2>&1 || (echo "$(RED)pylint not installed$(NC)" && exit 1)
	pylint app.py config.py
	@echo "$(GREEN)✓ Lint check complete$(NC)"

format:
	@echo "$(BLUE)Formatting code...$(NC)"
	@command -v black >/dev/null 2>&1 || (echo "$(RED)black not installed$(NC)" && exit 1)
	black app.py config.py
	@echo "$(GREEN)✓ Code formatted$(NC)"

test:
	@echo "$(BLUE)Running tests...$(NC)"
	@if [ -f "test_app.py" ]; then \
		python -m pytest test_app.py -v; \
	else \
		echo "$(YELLOW)No tests found$(NC)"; \
	fi

# Cleanup

clean:
	@echo "$(BLUE)Cleaning up...$(NC)"
	@rm -rf $(VENV)
	@find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	@find . -type f -name "*.pyc" -delete
	@find . -type f -name "*.pyo" -delete
	@rm -rf .pytest_cache .mypy_cache htmlcov dist build *.egg-info
	@echo "$(GREEN)✓ Cleanup complete$(NC)"

# Info

info:
	@echo "$(BLUE)=== Project Information ===$(NC)"
	@echo "Image: $(IMAGE_NAME):$(IMAGE_TAG)"
	@echo "Container: $(CONTAINER_NAME)"
	@echo "Port: $(PORT)"
	@echo ""
	@echo "$(BLUE)Docker Images:$(NC)"
	@docker images $(IMAGE_NAME) || echo "No images found"
	@echo ""
	@echo "$(BLUE)Running Containers:$(NC)"
	@docker ps --filter "name=$(CONTAINER_NAME)" || echo "No running containers"

# Shortcuts

rebuild: docker-clean docker-build
	@echo "$(GREEN)✓ Image rebuilt$(NC)"

restart: docker-stop docker-run
	@echo "$(GREEN)✓ Container restarted$(NC)"
