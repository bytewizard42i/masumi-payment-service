#!/bin/bash
# Quick PostgreSQL setup with Docker for Masumi Payment Service

echo "=================================================="
echo "🐘 Setting up PostgreSQL for Masumi Payment Service"
echo "=================================================="
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first:"
    echo "   sudo apt update && sudo apt install docker.io"
    exit 1
fi

# Check if Docker daemon is running
if ! docker ps &> /dev/null; then
    echo "⚠️  Docker daemon is not running. Starting Docker..."
    sudo systemctl start docker
    sleep 2
    
    if ! docker ps &> /dev/null; then
        echo "❌ Failed to start Docker. Please start it manually:"
        echo "   sudo systemctl start docker"
        exit 1
    fi
fi

echo "✅ Docker is running"
echo ""

# Check if container already exists
if docker ps -a | grep -q masumi-postgres; then
    echo "⚠️  Container 'masumi-postgres' already exists"
    read -p "   Remove and recreate? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "   Removing existing container..."
        docker stop masumi-postgres 2>/dev/null
        docker rm masumi-postgres 2>/dev/null
    else
        echo "   Keeping existing container. Starting it..."
        docker start masumi-postgres
        echo "✅ PostgreSQL container is running"
        exit 0
    fi
fi

# Run PostgreSQL container
echo "🚀 Creating PostgreSQL container..."
docker run -d \
  --name masumi-postgres \
  -e POSTGRES_PASSWORD=masumi_secure_pass \
  -e POSTGRES_USER=masumi \
  -e POSTGRES_DB=masumi_payment \
  -p 5432:5432 \
  --restart unless-stopped \
  postgres:15

# Wait for PostgreSQL to be ready
echo "⏳ Waiting for PostgreSQL to be ready..."
sleep 5

# Test connection
if docker exec masumi-postgres pg_isready -U masumi &> /dev/null; then
    echo ""
    echo "=================================================="
    echo "✅ PostgreSQL is ready!"
    echo "=================================================="
    echo ""
    echo "📝 Connection details:"
    echo "   Host: localhost"
    echo "   Port: 5432"
    echo "   Database: masumi_payment"
    echo "   User: masumi"
    echo "   Password: masumi_secure_pass"
    echo ""
    echo "🔗 DATABASE_URL:"
    echo "   postgresql://masumi:masumi_secure_pass@localhost:5432/masumi_payment?schema=public"
    echo ""
    echo "📋 Next steps:"
    echo "   1. Edit .env file and update DATABASE_URL"
    echo "   2. Run: npm install"
    echo "   3. Run: npm run prisma:migrate"
    echo "   4. Run: npm run prisma:seed"
    echo ""
else
    echo "❌ Failed to start PostgreSQL. Check Docker logs:"
    echo "   docker logs masumi-postgres"
    exit 1
fi
