#!/bin/bash

# Medical AI Chat Application - Docker Helper Script
# This script provides convenient commands for building and running the Docker container

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
IMAGE_NAME="medical-ai-chat"
IMAGE_TAG="latest"
CONTAINER_NAME="medical-ai-chat"
PORT=5000

# Functions
print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

show_help() {
    cat << EOF
Medical AI Chat Application - Docker Helper

Usage: ./docker-helper.sh [COMMAND]

Commands:
    build           Build the Docker image
    run             Run the container with GPU support
    run-cpu         Run the container without GPU
    stop            Stop the running container
    logs            Show container logs
    shell           Open a shell in the running container
    health          Check container health
    clean           Remove container and image
    compose-up      Start with docker-compose
    compose-down    Stop docker-compose
    help            Show this help message

Examples:
    ./docker-helper.sh build
    ./docker-helper.sh run
    ./docker-helper.sh logs
    ./docker-helper.sh compose-up

EOF
}

build() {
    print_header "Building Docker Image"
    
    if [ ! -f "Dockerfile" ]; then
        print_error "Dockerfile not found in current directory"
        exit 1
    fi
    
    print_info "Building ${IMAGE_NAME}:${IMAGE_TAG}..."
    docker build -t "${IMAGE_NAME}:${IMAGE_TAG}" .
    
    if [ $? -eq 0 ]; then
        print_success "Docker image built successfully"
        print_info "Image size:"
        docker images ${IMAGE_NAME}:${IMAGE_TAG} --format "{{.Size}}"
    else
        print_error "Failed to build Docker image"
        exit 1
    fi
}

run() {
    print_header "Running Docker Container (with GPU)"
    
    # Check if image exists
    if ! docker image inspect "${IMAGE_NAME}:${IMAGE_TAG}" > /dev/null 2>&1; then
        print_warning "Image not found. Building..."
        build
    fi
    
    # Stop existing container if running
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        print_warning "Stopping existing container..."
        docker stop ${CONTAINER_NAME} 2>/dev/null || true
        docker rm ${CONTAINER_NAME} 2>/dev/null || true
    fi
    
    print_info "Starting container with GPU support..."
    docker run -d \
        --gpus all \
        -p ${PORT}:5000 \
        --name ${CONTAINER_NAME} \
        -e CUDA_VISIBLE_DEVICES=0 \
        "${IMAGE_NAME}:${IMAGE_TAG}"
    
    if [ $? -eq 0 ]; then
        print_success "Container started successfully"
        print_info "Access the application at: http://localhost:${PORT}"
        sleep 2
        check_health
    else
        print_error "Failed to start container"
        exit 1
    fi
}

run_cpu() {
    print_header "Running Docker Container (CPU mode)"
    
    # Check if image exists
    if ! docker image inspect "${IMAGE_NAME}:${IMAGE_TAG}" > /dev/null 2>&1; then
        print_warning "Image not found. Building..."
        build
    fi
    
    # Stop existing container if running
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        print_warning "Stopping existing container..."
        docker stop ${CONTAINER_NAME} 2>/dev/null || true
        docker rm ${CONTAINER_NAME} 2>/dev/null || true
    fi
    
    print_warning "Running in CPU mode (slower inference)"
    docker run -d \
        -p ${PORT}:5000 \
        --name ${CONTAINER_NAME} \
        -e CUDA_VISIBLE_DEVICES="" \
        "${IMAGE_NAME}:${IMAGE_TAG}"
    
    if [ $? -eq 0 ]; then
        print_success "Container started successfully (CPU mode)"
        print_info "Access the application at: http://localhost:${PORT}"
        sleep 2
        check_health
    else
        print_error "Failed to start container"
        exit 1
    fi
}

stop() {
    print_header "Stopping Docker Container"
    
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        print_info "Stopping container..."
        docker stop ${CONTAINER_NAME}
        print_success "Container stopped"
    else
        print_warning "Container not running"
    fi
}

logs() {
    print_header "Container Logs"
    
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        docker logs -f ${CONTAINER_NAME}
    else
        print_error "Container not found"
        exit 1
    fi
}

shell() {
    print_header "Opening Shell in Container"
    
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        docker exec -it ${CONTAINER_NAME} /bin/bash
    else
        print_error "Container not running"
        exit 1
    fi
}

check_health() {
    print_header "Checking Container Health"
    
    for i in {1..30}; do
        if curl -f http://localhost:${PORT}/api/health > /dev/null 2>&1; then
            print_success "Container is healthy"
            curl -s http://localhost:${PORT}/api/health | python -m json.tool
            return 0
        fi
        echo -n "."
        sleep 1
    done
    
    print_error "Container health check failed"
    print_info "Check logs: ./docker-helper.sh logs"
    exit 1
}

clean() {
    print_header "Cleaning Up"
    
    print_warning "This will remove the container and image"
    read -p "Are you sure? (y/n) " -n 1 -r
    echo
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "Stopping container..."
        docker stop ${CONTAINER_NAME} 2>/dev/null || true
        
        print_info "Removing container..."
        docker rm ${CONTAINER_NAME} 2>/dev/null || true
        
        print_info "Removing image..."
        docker rmi "${IMAGE_NAME}:${IMAGE_TAG}" 2>/dev/null || true
        
        print_success "Cleanup completed"
    else
        print_info "Cleanup cancelled"
    fi
}

compose_up() {
    print_header "Starting with Docker Compose"
    
    if [ ! -f "docker-compose.yml" ]; then
        print_error "docker-compose.yml not found"
        exit 1
    fi
    
    docker-compose up -d
    
    if [ $? -eq 0 ]; then
        print_success "Docker Compose started successfully"
        sleep 3
        check_health
    else
        print_error "Failed to start Docker Compose"
        exit 1
    fi
}

compose_down() {
    print_header "Stopping Docker Compose"
    
    if [ ! -f "docker-compose.yml" ]; then
        print_error "docker-compose.yml not found"
        exit 1
    fi
    
    docker-compose down
    print_success "Docker Compose stopped"
}

# Main script
case "${1:-help}" in
    build)
        build
        ;;
    run)
        run
        ;;
    run-cpu)
        run_cpu
        ;;
    stop)
        stop
        ;;
    logs)
        logs
        ;;
    shell)
        shell
        ;;
    health)
        check_health
        ;;
    clean)
        clean
        ;;
    compose-up)
        compose_up
        ;;
    compose-down)
        compose_down
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        show_help
        exit 1
        ;;
esac
