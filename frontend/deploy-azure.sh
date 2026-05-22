#!/bin/bash
# ============================================================
# deploy-azure.sh
# Run this script ON your Azure VM to deploy the full stack
# Usage: ./deploy-azure.sh <your-dockerhub-username>
# ============================================================

set -e

DOCKER_USERNAME=${1:-""}

if [ -z "$DOCKER_USERNAME" ]; then
  echo "❌  Usage: ./deploy-azure.sh <dockerhub-username>"
  exit 1
fi

echo "================================================"
echo "  Zikola - Azure VM Deployment"
echo "================================================"

# ── 1. Install Docker if not already installed ────────────
if ! command -v docker &>/dev/null; then
  echo ""
  echo "📦  Installing Docker..."
  sudo apt-get update -y
  sudo apt-get install -y ca-certificates curl gnupg lsb-release
  sudo install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
    sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
    https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
  sudo apt-get update -y
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
  sudo usermod -aG docker $USER
  echo "✅  Docker installed"
else
  echo "✅  Docker already installed: $(docker --version)"
fi

# ── 2. Create project folder ──────────────────────────────
APP_DIR="/opt/zikola"
sudo mkdir -p $APP_DIR
sudo chown $USER:$USER $APP_DIR
cd $APP_DIR

# ── 3. Write docker-compose.yml ───────────────────────────
echo ""
echo "📝  Writing docker-compose.yml..."
export DOCKER_USERNAME=$DOCKER_USERNAME

cat > docker-compose.yml << COMPOSE
version: "3.8"

services:

  frontend:
    image: ${DOCKER_USERNAME}/zikola-frontend:latest
    ports:
      - "80:80"
    networks:
      - frontend-net
    depends_on:
      backend:
        condition: service_healthy
    restart: unless-stopped

  backend:
    image: ${DOCKER_USERNAME}/zikola-backend:latest
    ports:
      - "3001:3001"
    environment:
      - PORT=3001
      - DATABASE_URL=postgresql://app:secret@db:5432/myapp
    networks:
      - frontend-net
      - backend-net
    depends_on:
      db:
        condition: service_healthy
    healthcheck:
      test: ["CMD-SHELL", "wget -qO- http://localhost:3001/api/health || exit 1"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 20s
    restart: unless-stopped

  db:
    image: postgres:15-alpine
    environment:
      - POSTGRES_USER=app
      - POSTGRES_PASSWORD=secret
      - POSTGRES_DB=myapp
    volumes:
      - postgres-data:/var/lib/postgresql/data
    networks:
      - backend-net
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U app -d myapp"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s
    restart: unless-stopped

volumes:
  postgres-data:

networks:
  frontend-net:
  backend-net:
COMPOSE

# ── 4. Pull latest images ────────────────────────────────
echo ""
echo "⬇️   Pulling images from Docker Hub..."
docker pull ${DOCKER_USERNAME}/zikola-frontend:latest
docker pull ${DOCKER_USERNAME}/zikola-backend:latest
docker pull postgres:15-alpine

# ── 5. Stop old containers if any ────────────────────────
echo ""
echo "🛑  Stopping old containers (if any)..."
docker compose down --remove-orphans 2>/dev/null || true

# ── 6. Start the stack ────────────────────────────────────
echo ""
echo "🚀  Starting all containers..."
docker compose up -d

# ── 7. Wait and show status ───────────────────────────────
echo ""
echo "⏳  Waiting 20 seconds for services to start..."
sleep 20

echo ""
echo "📊  Container status:"
docker compose ps

echo ""
echo "================================================"
echo "✅  Deployment complete!"
echo ""
echo "   App is running at: http://$(curl -s ifconfig.me)"
echo ""
echo "   Make sure port 80 is open in your Azure NSG:"
echo "   Azure Portal → VM → Networking → Add inbound rule"
echo "   Port: 80 | Protocol: TCP | Action: Allow"
echo "================================================"
