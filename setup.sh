#!/bin/bash

# ============================================================
#  UKHONA REACT — SETUP & DEPLOY SCRIPT
#  Run this from anywhere. It does everything.
# ============================================================

set -e  # stop on any error

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m' # No Color

echo ""
echo -e "${CYAN}${BOLD}================================================${NC}"
echo -e "${CYAN}${BOLD}   UKHONA REACT — SETUP & DEPLOY             ${NC}"
echo -e "${CYAN}${BOLD}================================================${NC}"
echo ""

# ─── MODE SELECTION ──────────────────────────────────────────
echo -e "${BOLD}What do you want to do?${NC}"
echo "  1) First-time setup (clone repo + install + build + deploy)"
echo "  2) Deploy only (already set up, just push changes)"
echo "  3) New React app from scratch (create + setup + deploy)"
echo ""
read -p "Enter 1, 2, or 3: " MODE
echo ""

# ─── COLLECT CREDENTIALS ─────────────────────────────────────
collect_credentials() {
  echo -e "${YELLOW}─── GitHub Credentials ───────────────────────────${NC}"
  read -p "GitHub username (e.g. pairs-jh): " GH_USER
  read -p "GitHub token (ghp_...): " GH_TOKEN
  read -p "Repo name (e.g. repos-00): " GH_REPO
  read -p "Branch name for GitHub Pages (e.g. ukhona or main): " GH_BRANCH
  echo ""

  REPO_URL="https://${GH_TOKEN}@github.com/${GH_USER}/${GH_REPO}.git"
  PAGES_URL="https://${GH_USER}.github.io/${GH_REPO}/"
}

# ─── MODE 1: FIRST-TIME SETUP ────────────────────────────────
if [ "$MODE" = "1" ]; then
  collect_credentials

  read -p "Where to clone to? (full path, e.g. /Users/hades/Documents): " PARENT_DIR
  cd "$PARENT_DIR"

  echo -e "${CYAN}► Cloning repo...${NC}"
  git clone "$REPO_URL"
  cd "$GH_REPO"

  if [ ! -d "my-app" ]; then
    echo -e "${RED}✗ No my-app/ folder found in repo. Run option 3 for a fresh setup.${NC}"
    exit 1
  fi

  echo -e "${CYAN}► Installing dependencies...${NC}"
  cd my-app
  npm install

  echo -e "${CYAN}► Building app...${NC}"
  npm run build

  echo -e "${CYAN}► Copying build to repo root...${NC}"
  cp -r dist/. ../
  cd ..

  echo -e "${CYAN}► Committing and pushing...${NC}"
  git add -A
  git commit -m "deploy: $(date '+%Y-%m-%d %H:%M')"
  git push origin "$GH_BRANCH"

  echo ""
  echo -e "${GREEN}${BOLD}✓ Done! App should be live at:${NC}"
  echo -e "${GREEN}  ${PAGES_URL}${NC}"
  echo ""

# ─── MODE 2: DEPLOY ONLY ─────────────────────────────────────
elif [ "$MODE" = "2" ]; then
  collect_credentials

  read -p "Full path to your repo folder (e.g. /Users/hades/Documents/repos-00): " REPO_DIR
  cd "$REPO_DIR"

  # make sure remote has token
  git remote set-url origin "$REPO_URL"

  if [ ! -d "my-app" ]; then
    echo -e "${RED}✗ No my-app/ folder found. Are you in the right directory?${NC}"
    exit 1
  fi

  echo -e "${CYAN}► Building app...${NC}"
  cd my-app
  npm run build

  echo -e "${CYAN}► Copying build to repo root...${NC}"
  cp -r dist/. ../
  cd ..

  # make sure ukhona static files are in public/ for next build
  echo -e "${CYAN}► Staging all changes...${NC}"
  git add -A
  git status

  echo ""
  read -p "Commit message (or press Enter for default): " MSG
  MSG="${MSG:-deploy: $(date '+%Y-%m-%d %H:%M')}"

  git commit -m "$MSG"
  git push origin "$GH_BRANCH"

  echo ""
  echo -e "${GREEN}${BOLD}✓ Deployed! Live at:${NC}"
  echo -e "${GREEN}  ${PAGES_URL}${NC}"
  echo ""

# ─── MODE 3: FRESH REACT APP FROM SCRATCH ────────────────────
elif [ "$MODE" = "3" ]; then
  collect_credentials

  read -p "Where to create the project? (full path, e.g. /Users/hades/Documents): " PARENT_DIR
  read -p "App folder name (e.g. my-app): " APP_NAME
  cd "$PARENT_DIR"

  # ── Clone or init repo
  if [ -d "$GH_REPO" ]; then
    echo -e "${YELLOW}► Repo folder already exists, using it.${NC}"
    cd "$GH_REPO"
  else
    echo -e "${CYAN}► Cloning repo...${NC}"
    git clone "$REPO_URL"
    cd "$GH_REPO"
  fi

  # ── Create Vite React app
  echo -e "${CYAN}► Creating React app with Vite...${NC}"
  npm create vite@latest "$APP_NAME" -- --template react
  cd "$APP_NAME"

  echo -e "${CYAN}► Installing dependencies...${NC}"
  npm install

  # ── Write vite.config.js with correct base path
  cat > vite.config.js << EOF
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  base: '/${GH_REPO}/',
})
EOF

  echo -e "${CYAN}► Building app...${NC}"
  npm run build

  echo -e "${CYAN}► Copying build to repo root...${NC}"
  cp -r dist/. ../
  cd ..

  # ── Write .gitignore
  cat > .gitignore << EOF
node_modules/
.DS_Store
*.log
EOF

  echo -e "${CYAN}► Committing and pushing...${NC}"
  git add -A
  git commit -m "init: fresh React app $(date '+%Y-%m-%d')"
  git push origin "$GH_BRANCH"

  echo ""
  echo -e "${GREEN}${BOLD}✓ Fresh app deployed! Live at:${NC}"
  echo -e "${GREEN}  ${PAGES_URL}${NC}"
  echo ""
  echo -e "${YELLOW}Next steps:${NC}"
  echo "  • Edit files in ${PARENT_DIR}/${GH_REPO}/${APP_NAME}/src/"
  echo "  • Run this script again with option 2 to deploy changes"
  echo ""

else
  echo -e "${RED}Invalid option. Run the script again and enter 1, 2, or 3.${NC}"
  exit 1
fi