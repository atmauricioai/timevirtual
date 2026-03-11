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

echo "Session start hook completed."
