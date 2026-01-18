#!/bin/bash

# Post-create script for devcontainer
# This script runs after the container is created to set up the development environment

set -e

echo "🚀 Setting up Formyron development environment..."

# Create Python virtual environment
echo "📦 Creating Python 3.10 virtual environment..."
python3.10 -m venv .venv

# Activate virtual environment
source .venv/bin/activate

# Upgrade pip
echo "⬆️  Upgrading pip..."
pip install --upgrade pip

# Install Python dependencies for Databricks Asset Bundles
if [ -f "databricks/bundles/requirements.txt" ]; then
    echo "📚 Installing Databricks Asset Bundle requirements..."
    pip install -r databricks/bundles/requirements.txt
fi

echo "✅ Development environment setup complete!"
echo ""
echo "🎉 Welcome to Formyron Free!"
echo ""
echo "Next steps:"
echo "1. Log in to Azure: az login --use-device-code"
echo "2. Copy and configure: cp infra/terraform/terraform.tfvars.example infra/terraform/terraform.tfvars"
echo "3. Run setup: ./setup.sh"
echo ""
echo "For detailed instructions, see SETUP_GUIDE.md"
