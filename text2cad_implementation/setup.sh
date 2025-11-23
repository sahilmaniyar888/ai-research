#!/bin/bash

# Text2CAD Setup Script
# Automated installation for Text2CAD demo

set -e  # Exit on error

echo "======================================"
echo "Text2CAD Setup Script"
echo "NeurIPS 2024 Spotlight Paper"
echo "======================================"
echo ""

# Check Python version
echo "[1/5] Checking Python version..."
python_version=$(python3 --version 2>&1 | awk '{print $2}')
echo "Found Python $python_version"

# Create virtual environment
echo ""
echo "[2/5] Creating virtual environment..."
if [ ! -d "venv" ]; then
    python3 -m venv venv
    echo "✓ Virtual environment created"
else
    echo "✓ Virtual environment already exists"
fi

# Activate virtual environment
echo ""
echo "[3/5] Activating virtual environment..."
source venv/bin/activate
echo "✓ Virtual environment activated"

# Upgrade pip
echo ""
echo "[4/5] Upgrading pip..."
pip install --upgrade pip > /dev/null
echo "✓ Pip upgraded"

# Install dependencies
echo ""
echo "[5/5] Installing dependencies..."
echo "This may take several minutes..."
pip install -r requirements.txt

echo ""
echo "======================================"
echo "✓ Setup complete!"
echo "======================================"
echo ""
echo "To run the demo:"
echo "  1. Activate environment: source venv/bin/activate"
echo "  2. Run demo: python simple_cad_demo.py"
echo ""
echo "For the full Text2CAD model:"
echo "  1. Download weights from HuggingFace"
echo "  2. See README.md for instructions"
echo ""
