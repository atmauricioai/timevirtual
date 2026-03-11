#!/bin/bash
set -euo pipefail

# Only run in remote (Claude Code on the web) environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Install Node.js dependencies
if [ -f "package.json" ]; then
  echo "Installing Node.js dependencies..."
  npm install
fi

# Install Python dependencies
if [ -f "pyproject.toml" ]; then
  echo "Installing Python dependencies (pyproject.toml)..."
  pip install -e . --quiet
elif [ -f "requirements.txt" ]; then
  echo "Installing Python dependencies (requirements.txt)..."
  pip install -r requirements.txt --quiet
fi

# Install Ruby dependencies
if [ -f "Gemfile" ]; then
  echo "Installing Ruby dependencies..."
  bundle install
fi

# Install Go dependencies
if [ -f "go.mod" ]; then
  echo "Installing Go dependencies..."
  go mod download
fi

# Install and start paperclipai
echo "Installing paperclipai..."
npm install -g paperclipai 2>/dev/null

echo "Starting PostgreSQL..."
pg_ctlcluster 16 main start 2>/dev/null || true

echo "Starting Paperclip server..."
paperclipai run &>/tmp/paperclip-run.log &
sleep 10

if curl -s http://127.0.0.1:3100/ >/dev/null 2>&1; then
  echo "Paperclip server running at http://127.0.0.1:3100"
else
  echo "Warning: Paperclip server may not have started. Check /tmp/paperclip-run.log"
fi

echo "Session start hook completed."
