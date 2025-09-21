#!/bin/bash
set -e

echo "🚀 Setting up local AI platform environment..."

# Create Python virtual environment
python3 -m venv ai-platform-env
source ai-platform-env/bin/activate

# Upgrade pip
pip install --upgrade pip

# Install dependencies (add your requirements here)
pip install -r requirements.txt || true

echo "✅ Environment setup complete. Run:"
echo "source ai-platform-env/bin/activate"
