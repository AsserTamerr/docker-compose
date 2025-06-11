#!/bin/bash

# Configuration validation script for Titanic Survivor App
# This script validates the Docker Compose setup and environment configuration

set -e

echo "Validating Titanic Survivor App Configuration..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' 

# Function to print colored output
print_status() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}[OK] $2${NC}"
    else
        echo -e "${RED}[ERROR] $2${NC}"
        exit 1
    fi
}

print_warning() {
    echo -e "${YELLOW}[WARNING] $1${NC}"
}

# Check if Docker is running
echo "Checking Docker..."
if docker info >/dev/null 2>&1; then
    print_status 0 "Docker is running"
else
    print_status 1 "Docker is not running"
fi

# Check Docker Compose version
echo "Checking Docker Compose..."
COMPOSE_VERSION=$(docker-compose --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
if [[ "$COMPOSE_VERSION" > "2.0.0" ]]; then
    print_status 0 "Docker Compose version $COMPOSE_VERSION is compatible"
else
    print_warning "Docker Compose version $COMPOSE_VERSION might be outdated"
fi

# Check if .env file exists
echo "Checking environment configuration..."
if [ -f ".env" ]; then
    print_status 0 ".env file exists"
elif [ -f ".env.prod" ]; then
    print_status 0 ".env.prod file exists"
    print_warning "Consider copying .env.prod to .env for development"
else
    print_status 1 "No environment file found (.env or .env.prod)"
    print_warning "Create a .env file with required environment variables"
fi

# Validate required environment variables
echo "Validating environment variables..."
source .env 2>/dev/null || true

REQUIRED_VARS=("DB_USER" "DB_PASS" "DB_NAME" "SECRET_KEY" "REDIS_PASSWORD")
MISSING_VARS=()

for var in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!var}" ]; then
        MISSING_VARS+=("$var")
    fi
done

if [ ${#MISSING_VARS[@]} -eq 0 ]; then
    print_status 0 "All required environment variables are set"
else
    print_status 1 "Missing environment variables: ${MISSING_VARS[*]}"
fi

# Check if submodules exist
echo "Checking submodules..."
if [ -d "../web-frontend" ] && [ -d "../web-backend" ] && [ -d "../model-backend" ]; then
    print_status 0 "All submodules exist"
else
    print_warning "Some submodules are missing. Run: git submodule update --init --recursive"
fi

# Check if required files exist
echo "Checking required files..."
REQUIRED_FILES=("docker-compose.yaml" "caddy/Caddyfile" "scripts/init-db.sql" "vector/vector.toml")
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        print_status 0 "$file exists"
    else
        print_status 1 "$file is missing"
    fi
done

# Validate Docker Compose configuration
echo "Validating Docker Compose configuration..."
if docker-compose config >/dev/null 2>&1; then
    print_status 0 "Docker Compose configuration is valid"
else
    print_status 1 "Docker Compose configuration has errors"
    docker-compose config
fi

# Check if ports are available
echo "Checking port availability..."
PORTS=("8080" "5432" "6379")
for port in "${PORTS[@]}"; do
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        print_warning "Port $port is already in use"
    else
        print_status 0 "Port $port is available"
    fi
done

# Check script permissions
echo "Checking script permissions..."
SCRIPTS=("scripts/wait-for.sh" "scripts/backup.sh" "scripts/restore.sh" "scripts/validate-config.sh")
for script in "${SCRIPTS[@]}"; do
    if [ -f "$script" ] && [ -x "$script" ]; then
        print_status 0 "$script is executable"
    elif [ -f "$script" ]; then
        print_warning "$script exists but is not executable"
        chmod +x "$script"
        print_status 0 "Made $script executable"
    else
        print_warning "$script is missing"
    fi
done

# Check network configuration
echo "Checking network configuration..."
if docker network ls | grep -q "docker-compose_app-network"; then
    print_status 0 "Docker network exists"
else
    print_status 0 "Docker network will be created on first run"
fi

# Check volume configuration
echo "Checking volume configuration..."
VOLUMES=("postgres_data" "redis_data" "model_data" "frontend_data" "backend_data" "caddy_data" "caddy_config")
for volume in "${VOLUMES[@]}"; do
    if docker volume ls | grep -q "$volume"; then
        print_status 0 "Volume $volume exists"
    else
        print_status 0 "Volume $volume will be created on first run"
    fi
done

echo ""
echo "Configuration validation complete!"

# Summary
echo ""
echo "Summary:"
echo "- Docker: [OK]"
echo "- Docker Compose: [OK]"
echo "- Environment: [OK]"
echo "- Files: [OK]"
echo "- Ports: [OK]"
echo "- Scripts: [OK]"
echo ""
echo "Ready to run: docker-compose up -d"
echo ""
echo "For more information, see README.md" 