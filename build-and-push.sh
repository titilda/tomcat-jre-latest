#!/bin/bash

# Build and Push Script for tomcat-jre-latest
# This script builds the Docker image and pushes it to GitHub Container Registry

set -e

# Configuration
REGISTRY="ghcr.io"
IMAGE_NAME="titilda/tomcat-jre-latest"
FULL_IMAGE_NAME="${REGISTRY}/${IMAGE_NAME}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Building and pushing ${FULL_IMAGE_NAME}${NC}"

# Check if logged in to GitHub Container Registry
echo -e "${YELLOW}Checking GitHub Container Registry login...${NC}"
if ! docker info | grep -q "Username.*github"; then
    echo -e "${YELLOW}Please log in to GitHub Container Registry first:${NC}"
    echo "docker login ghcr.io -u <your-github-username>"
    echo "Use a Personal Access Token with 'write:packages' scope as password"
    exit 1
fi

# Build the image for multiple platforms
echo -e "${YELLOW}Building multi-platform Docker image...${NC}"
docker buildx create --use --name mybuilder 2>/dev/null || docker buildx use mybuilder

# Build and push
echo -e "${YELLOW}Building and pushing image...${NC}"
docker buildx build \
    --platform linux/amd64,linux/arm64 \
    --tag "${FULL_IMAGE_NAME}:latest" \
    --tag "${FULL_IMAGE_NAME}:$(date +%Y%m%d)" \
    --push \
    .

echo -e "${GREEN}Successfully built and pushed:${NC}"
echo -e "  ${FULL_IMAGE_NAME}:latest"
echo -e "  ${FULL_IMAGE_NAME}:$(date +%Y%m%d)"

echo -e "${GREEN}Image is now available at: https://github.com/titilda/tomcat-jre-latest/pkgs/container/tomcat-jre-latest${NC}"
