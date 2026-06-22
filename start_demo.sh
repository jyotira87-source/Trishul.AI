#!/bin/bash
# =============================================================================
# Trishul.AI - RAKSHAK Intelligence Grid Demo Launcher
# ET Hackathon 2.0 - Team Equinox
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$SCRIPT_DIR/backend"
FRONTEND_DIR="$SCRIPT_DIR/frontend"

echo -e "${BLUE}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                                                              ║"
echo "║   ████████╗██████╗ ██╗███████╗██╗  ██╗██╗   ██╗██╗           ║"
echo "║   ╚══██╔══╝██╔══██╗██║██╔════╝██║  ██║██║   ██║██║           ║"
echo "║      ██║   ██████╔╝██║███████╗███████║██║   ██║██║           ║"
echo "║      ██║   ██╔══██╗██║╚════██║██╔══██║██║   ██║██║           ║"
echo "║      ██║   ██║  ██║██║███████║██║  ██║╚██████╔╝██████╗       ║"
echo "║      ╚═╝   ╚═╝  ╚═╝╚═╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚═════╝       ║"
echo "║                                                              ║"
echo "║   █████╗ ██╗                                                 ║"
echo "║  ██╔══██╗██║      RAKSHAK Intelligence Grid                  ║"
echo "║  ███████║██║      National Digital Public Safety Platform    ║"
echo "║  ██╔══██║██║                                                 ║"
echo "║  ██║  ██║██       ET Hackathon 2.0 -                         ║"
echo "║  ╚═╝  ╚═╝╚═                                                  ║"
echo "║                                                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo ""
echo -e "${YELLOW}[INIT] Starting Trishul.AI Deployment...${NC}"
echo ""

# ---------------------------------------------------------------------------
# Check prerequisites
# ---------------------------------------------------------------------------
echo -e "${CYAN}[1/5] Checking prerequisites...${NC}"

check_command() {
    if ! command -v "$1" &> /dev/null; then
        echo -e "${RED}  ✖ $1 is not installed. Please install it first.${NC}"
        exit 1
    fi
    echo -e "${GREEN}  ✓ $1 found${NC}"
}

check_command python3
check_command pip3
check_command node
check_command npm

echo ""

# ---------------------------------------------------------------------------
# Install backend dependencies
# ---------------------------------------------------------------------------
echo -e "${CYAN}[2/5] Installing backend dependencies...${NC}"

cd "$BACKEND_DIR"
if [ ! -d "venv" ]; then
    echo "  Creating Python virtual environment..."
    python3 -m venv venv
fi
source venv/bin/activate

echo "  Installing Python packages..."
pip3 install -q --upgrade pip
pip3 install -q -r requirements.txt

echo -e "${GREEN}  ✓ Backend dependencies installed${NC}"
echo ""

# ---------------------------------------------------------------------------
# Install frontend dependencies
# ---------------------------------------------------------------------------
echo -e "${CYAN}[3/5] Installing frontend dependencies...${NC}"

cd "$FRONTEND_DIR"
if [ ! -d "node_modules" ]; then
    echo "  Installing npm packages..."
    npm install --silent 2>&1 | tail -1
fi

echo -e "${GREEN}  ✓ Frontend dependencies installed${NC}"
echo ""

# ---------------------------------------------------------------------------
# Create .env.local for frontend
# ---------------------------------------------------------------------------
echo -e "${CYAN}[4/5] Configuring environment...${NC}"

cd "$FRONTEND_DIR"
if [ ! -f ".env.local" ]; then
    echo "NEXT_PUBLIC_API_URL=http://localhost:8000" > .env.local
    echo "  ✓ Created .env.local"
else
    echo "  ✓ .env.local already exists"
fi

echo -e "${GREEN}  ✓ Environment configured${NC}"
echo ""

# ---------------------------------------------------------------------------
# Launch services
# ---------------------------------------------------------------------------
echo -e "${CYAN}[5/5] Launching Trishul.AI services...${NC}"
echo ""

# Kill any existing processes on ports 8000 and 3000
lsof -ti:8000 2>/dev/null | xargs kill -9 2>/dev/null || true
lsof -ti:3000 2>/dev/null | xargs kill -9 2>/dev/null || true

# Start backend
cd "$BACKEND_DIR"
source venv/bin/activate
echo -e "${PURPLE}  Starting Backend API server on http://localhost:8000${NC}"
echo -e "${PURPLE}  API Docs at http://localhost:8000/docs${NC}"
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload --log-level info &
BACKEND_PID=$!
echo -e "${GREEN}  ✓ Backend started (PID: $BACKEND_PID)${NC}"

# Wait for backend to be ready
echo -e "${YELLOW}  Waiting for backend to initialize and seed data...${NC}"
sleep 3

# Start frontend
cd "$FRONTEND_DIR"
echo -e "${PURPLE}  Starting Frontend on http://localhost:3000${NC}"
npm run dev &
FRONTEND_PID=$!
echo -e "${GREEN}  ✓ Frontend started (PID: $FRONTEND_PID)${NC}"

sleep 2

echo ""
echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║${NC}                                                               ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  ${GREEN}Trishul.AI is now running!${NC}                                     ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}                                                               ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  ${CYAN}Frontend:${NC}  http://localhost:3000                           ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  ${CYAN}Backend API:${NC} http://localhost:8000                           ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  ${CYAN}API Docs:${NC}   http://localhost:8000/docs                       ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}                                                               ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  ${YELLOW}Modules:${NC}                                                       ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  • Digital Arrest Interceptor (WebSocket streaming)            ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  • Counterfeit Currency Sentinel                              ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  • Fraud Graph Intelligence & Mule Network Detection           ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  • Geospatial Hotspot Mapping & Patrol Optimization            ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}                                                               ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  ${RED}Press Ctrl+C to stop all services${NC}                              ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}                                                               ${BLUE}║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Trap SIGINT/SIGTERM to clean up
cleanup() {
    echo ""
    echo -e "${YELLOW}[SHUTDOWN] Stopping services...${NC}"
    kill $BACKEND_PID 2>/dev/null
    kill $FRONTEND_PID 2>/dev/null
    echo -e "${GREEN}  ✓ Services stopped${NC}"
    exit 0
}

trap cleanup SIGINT SIGTERM

# Wait for both processes
wait $BACKEND_PID $FRONTEND_PID