#!/bin/bash

echo ""
echo "  ███████╗ ██████╗ ██████╗ ███╗   ███╗██╗   ██╗██████╗  ██████╗ ███╗   ██╗"
echo "  ██╔════╝██╔═══██╗██╔══██╗████╗ ████║╚██╗ ██╔╝██╔══██╗██╔═══██╗████╗  ██║"
echo "  █████╗  ██║   ██║██████╔╝██╔████╔██║ ╚████╔╝ ██████╔╝██║   ██║██╔██╗ ██║"
echo "  ██╔══╝  ██║   ██║██╔══██╗██║╚██╔╝██║  ╚██╔╝  ██╔══██╗██║   ██║██║╚██╗██║"
echo "  ██║     ╚██████╔╝██║  ██║██║ ╚═╝ ██║   ██║   ██║  ██║╚██████╔╝██║ ╚████║"
echo "  ╚═╝      ╚═════╝ ╚═╝  ╚═╝╚═╝     ╚═╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝"
echo ""
echo "  🚀 Formyron - Turnkey Databricks Infrastructure"
echo ""
echo "  What you'll get:"
echo "  ✅ Secure Databricks workspace with VNet injection"
echo "  ✅ Azure Storage integration for your data"
echo "  ✅ Premium Databricks features included"
echo "  ✅ Infrastructure as Code (Terraform)"
echo ""
echo "  🚀 Setup time: ~15 minutes"
echo ""
sleep 2

echo "🔍 Checking prerequisites..."
echo ""

# Check Azure CLI
echo "Checking Azure CLI..."
if ! command -v az &> /dev/null; then
    echo "❌ Azure CLI not found. Please install from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    echo "   After installation, run: az login"
    exit 1
fi
echo "✅ Azure CLI found"

# Check Terraform
echo "Checking Terraform..."
if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform not found. Please install from: https://www.terraform.io/downloads"
    exit 1
fi
echo "✅ Terraform found"

# Check Python 3.10 - CRITICAL REQUIREMENT
echo ""
echo "⚠️  IMPORTANT: Databricks Asset Bundles requires Python 3.10 specifically"
echo "Checking Python 3.10..."

# Check both python3 and python commands for 3.10
PYTHON_CMD=""
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version 2>/dev/null | grep -o "3\.10")
    if [ ! -z "$PYTHON_VERSION" ]; then
        PYTHON_CMD="python3"
    fi
fi

if [ -z "$PYTHON_CMD" ] && command -v python &> /dev/null; then
    PYTHON_VERSION=$(python --version 2>/dev/null | grep -o "3\.10")
    if [ ! -z "$PYTHON_VERSION" ]; then
        PYTHON_CMD="python"
    fi
fi

if [ -z "$PYTHON_CMD" ]; then
    echo ""
    echo "❌ CRITICAL: Python 3.10 not found!"
    echo ""
    echo "   Databricks Asset Bundles (DAB) requires Python 3.10 specifically."
    echo "   Other Python versions (3.9, 3.11, 3.12) will NOT work."
    echo ""
    echo "   📥 Install Python 3.10 from: https://www.python.org/downloads/"
    echo "   💡 Make sure 'python3' or 'python' command points to Python 3.10"
    echo "   🔧 You may need to use pyenv or update-alternatives on Linux/Mac"
    echo ""
    exit 1
fi
echo "✅ Python 3.10 found and verified ($PYTHON_CMD)"
echo "✅ Python 3.10 found"

# Check/Install Databricks CLI
echo "Checking Databricks CLI..."
if ! command -v databricks &> /dev/null; then
    echo "⚠️  Databricks CLI not found"
    echo ""
    read -p "Install Databricks CLI automatically? (y/n): " install_db
    if [[ $install_db == "y" || $install_db == "Y" ]]; then
        echo "📦 Installing Databricks CLI..."
        curl -fsSL https://raw.githubusercontent.com/databricks/setup-cli/main/install.sh | sh
        if [ $? -ne 0 ]; then
            echo "❌ Failed to install Databricks CLI"
            echo "Please manually install following the instructions in README.md"
            exit 1
        fi
        
        # Add to PATH for this session
        export PATH="$HOME/.databricks/bin:$PATH"
        
        # Add to shell profile
        SHELL_PROFILE=""
        if [ -f "$HOME/.zshrc" ]; then
            SHELL_PROFILE="$HOME/.zshrc"
        elif [ -f "$HOME/.bashrc" ]; then
            SHELL_PROFILE="$HOME/.bashrc"
        elif [ -f "$HOME/.bash_profile" ]; then
            SHELL_PROFILE="$HOME/.bash_profile"
        fi
        
        if [ ! -z "$SHELL_PROFILE" ]; then
            if ! grep -q 'export PATH="$HOME/.databricks/bin:$PATH"' "$SHELL_PROFILE"; then
                echo 'export PATH="$HOME/.databricks/bin:$PATH"' >> "$SHELL_PROFILE"
                echo "✅ Added Databricks CLI to $SHELL_PROFILE"
            fi
        fi
        
        echo "✅ Databricks CLI installed"
    else
        echo "Please manually install Databricks CLI:"
        echo "Run: curl -fsSL https://raw.githubusercontent.com/databricks/setup-cli/main/install.sh | sh"
        echo "Then add to your PATH: export PATH=\"\$HOME/.databricks/bin:\$PATH\""
        echo "Reload your shell and run this script again"
        exit 1
    fi
else
    echo "✅ Databricks CLI found"
fi

# Verify Databricks CLI version
DB_VERSION=$(databricks version 2>/dev/null || echo "Unable to get version")
echo "   Version: $DB_VERSION"

# Check/Create Python virtual environment with Python 3.10 validation
echo ""
echo "🐍 Setting up Python virtual environment..."
if [ ! -d ".venv" ]; then
    echo "⚠️  Virtual environment not found. Creating .venv with Python 3.10... (this can take a minute)"
    echo ""
    echo "   📋 Note: DAB requires Python 3.10 in the virtual environment"
    $PYTHON_CMD -m venv .venv
    if [ $? -ne 0 ]; then
        echo "❌ Failed to create virtual environment"
        echo ""
        echo "Troubleshooting:"
        echo "- Ensure Python 3.10 is properly installed"
        echo "- Try: python3.10 -m venv .venv (if available)"
        echo "- Check your Python installation and virtual environment support"
        exit 1
    fi
    echo "✅ Virtual environment created at .venv"
    
    # Verify the virtual environment is using Python 3.10
    echo "🔍 Verifying virtual environment Python version..."
    source .venv/bin/activate
    VENV_PYTHON_VERSION=$(python --version 2>/dev/null | grep -o "3\.10")
    if [ -z "$VENV_PYTHON_VERSION" ]; then
        echo ""
        echo "❌ CRITICAL: Virtual environment is not using Python 3.10!"
        echo ""
        echo "   The .venv was created but doesn't use Python 3.10."
        echo "   This will cause DAB deployment failures."
        echo ""
        echo "🔧 To fix this:"
        echo "   1. Delete the .venv folder: rm -rf .venv"
        echo "   2. Ensure Python 3.10 is your default or try: python3.10 -m venv .venv"
        echo "   3. Run this script again"
        deactivate
        exit 1
    fi
    echo "✅ Virtual environment verified: Python 3.10"
    deactivate
else
    echo "✅ Virtual environment found at .venv"
    
    # Verify existing virtual environment is using Python 3.10
    echo "🔍 Verifying existing virtual environment Python version..."
    source .venv/bin/activate
    VENV_PYTHON_VERSION=$(python --version 2>/dev/null | grep -o "3\.10")
    if [ -z "$VENV_PYTHON_VERSION" ]; then
        echo ""
        echo "❌ WARNING: Existing virtual environment is not using Python 3.10!"
        echo ""
        echo "   Your .venv exists but uses a different Python version."
        echo "   This will cause DAB deployment failures."
        echo ""
        read -p "Recreate .venv with Python 3.10? (y/n): " recreate
        if [[ $recreate == "y" || $recreate == "Y" ]]; then
            deactivate
            echo "Removing old virtual environment..."
            rm -rf .venv
            echo "Creating new virtual environment with Python 3.10..."
            $PYTHON_CMD -m venv .venv
            if [ $? -ne 0 ]; then
                echo "❌ Failed to recreate virtual environment"
                exit 1
            fi
            source .venv/bin/activate
            VENV_PYTHON_VERSION=$(python --version 2>/dev/null | grep -o "3\.10")
            if [ -z "$VENV_PYTHON_VERSION" ]; then
                echo "❌ Still not using Python 3.10 after recreation"
                echo "Please ensure your Python 3.10 installation is correct"
                deactivate
                exit 1
            fi
            echo "✅ Virtual environment recreated with Python 3.10"
            deactivate
        else
            echo ""
            echo "⚠️  Continuing with existing .venv, but DAB may fail"
            echo "You can manually recreate later by deleting .venv folder and running this script again"
            deactivate
        fi
    else
        echo "✅ Existing virtual environment verified: Python 3.10"
        deactivate
    fi
fi

# Install DAB requirements if they exist
if [ -f "databricks/bundles/requirements.txt" ]; then
    echo "Installing DAB Python requirements..."
    source .venv/bin/activate
    python -m pip install --upgrade pip
    python -m pip install -r databricks/bundles/requirements.txt
    if [ $? -ne 0 ]; then
        echo "⚠️  Warning: Failed to install some requirements, but continuing..."
    else
        echo "✅ DAB requirements installed in virtual environment"
    fi
    deactivate
fi

# Check for terraform.tfvars configuration
echo ""
echo "Checking configuration files..."
if [ ! -f "infra/terraform/terraform.tfvars.example" ]; then
    echo "❌ Error: terraform.tfvars.example not found in infra/terraform/"
    echo "Please ensure the terraform.tfvars.example file is in the infra/terraform/ directory"
    exit 1
fi

if [ ! -f "infra/terraform/terraform.tfvars" ]; then
    echo "❌ Configuration required!"
    echo ""
    echo "Please configure your settings:"
    echo "1. cd infra/terraform"
    echo "2. cp terraform.tfvars.example terraform.tfvars"
    echo "3. Edit terraform.tfvars with your Azure and Databricks details"
    echo "4. cd ../.. && ./setup.sh"
    echo ""
    read -p "Would you like me to copy the example file for you? (y/n): " copy_file
    if [[ $copy_file == "y" || $copy_file == "Y" ]]; then
        cp infra/terraform/terraform.tfvars.example infra/terraform/terraform.tfvars
        echo "✅ Copied terraform.tfvars.example to terraform.tfvars"
        echo ""
        echo "⚠️  Please edit infra/terraform/terraform.tfvars with your configuration before continuing"
        echo "   Required: Azure subscription details and Databricks workspace info"
        echo ""
        read -p "Press Enter after you've configured terraform.tfvars..."
    else
        echo "Please complete the configuration steps above and run this script again"
        exit 1
    fi
fi

echo "✅ Configuration files found"

echo ""
echo "✅ All prerequisites satisfied!"
echo ""

read -p "Ready to start infrastructure deployment? (y/n): " start
if [[ $start != "y" && $start != "Y" ]]; then
    echo "Setup cancelled. Run ./setup.sh anytime to start!"
    exit 0
fi

echo ""
echo "🔧 Starting automated setup..."
chmod +x scripts/deploy.sh scripts/teardown.sh scripts/update_notebook.sh
./scripts/deploy.sh
if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Setup failed during deployment!"
    echo "Please check the error messages above and try again."
    exit 1
fi

echo ""
echo "🎉 Setup complete! Your Databricks environment is ready."
echo ""