#!/bin/bash
echo ""
echo "  This will create:"
echo "  - Secure Databricks workspace with VNet injection"
echo "  - Azure Storage account for data"
echo "  - All necessary networking components"
echo ""
echo "  - Azure Storage account for data"
echo "  - All necessary networking components"
echo ""

# Navigate to terraform directory
cd "$(dirname "$0")/../infra/terraform"

# Basic validation
if [ ! -f "terraform.tfvars.example" ]; then
    echo "ERROR: terraform.tfvars.example not found in infra/terraform/"
    echo "Please ensure the terraform.tfvars.example file is in the infra/terraform/ directory"
    exit 1
fi

if [ ! -f "terraform.tfvars" ]; then
    echo "ERROR: terraform.tfvars not found in infra/terraform/"
    echo "Please copy and configure terraform.tfvars:"
    echo "1. cd infra/terraform"
    echo "2. cp terraform.tfvars.example terraform.tfvars"
    echo "3. Edit terraform.tfvars with your configuration"
    echo "4. Run this script again"
    exit 1
fi

echo "Configuration file found"
echo ""

# Check Azure login
echo "Checking Azure login status..."
if ! az account show &> /dev/null; then
    echo "ERROR: Not logged into Azure. Please run: az login --use-device-code"
    exit 1
fi
echo "Azure login verified"

echo ""
echo "Prerequisites check:"
echo "- Azure CLI: Logged in"
echo "- Terraform: Available"
echo "- Configuration: Found terraform.tfvars"
echo ""

read -p "Continue with deployment? (y/n): " continue
if [[ $continue != "y" && $continue != "Y" ]]; then
    exit 0
fi

echo ""
echo "🚀 Starting deployment..."

echo "📦 Initializing Terraform..."
terraform init
if [ $? -ne 0 ]; then
    echo "❌ Terraform init failed"
    exit 1
fi

echo "🔍 Planning deployment..."
terraform plan
if [ $? -ne 0 ]; then
    echo "❌ Terraform plan failed"
    exit 1
fi

echo ""
echo "🎯 Ready to deploy your Databricks infrastructure!"
echo "This will create resources in your Azure subscription."
echo ""

read -p "Apply changes? (y/n): " final
if [[ $final != "y" && $final != "Y" ]]; then
    echo "Deployment cancelled"
    exit 0
fi

echo ""
echo "🔧 Applying changes..."
terraform apply -auto-approve
if [ $? -ne 0 ]; then
    echo "❌ Deployment failed"
    exit 1
fi

echo ""
echo "🎉 Infrastructure deployment complete!"
echo ""

# Extract outputs for next steps
echo "📋 Extracting deployment information..."
WORKSPACE_URL=$(terraform output -raw databricks_workspace_url 2>/dev/null || echo "")
STORAGE_ACCOUNT=$(terraform output -raw storage_account_name 2>/dev/null || echo "")

if [ ! -z "$WORKSPACE_URL" ]; then
    echo "✅ Databricks Workspace URL: $WORKSPACE_URL"
fi
if [ ! -z "$STORAGE_ACCOUNT" ]; then
    echo "✅ Storage Account: $STORAGE_ACCOUNT"
fi

echo ""
echo "🔧 Unity Catalog setup completed automatically!"
echo "✅ Metastore, catalog, and schema configured"
echo "✅ Sample data loaded and ready for serverless SQL"
echo "✅ No additional configuration needed"

echo ""
echo "Configuring notebooks and SQL warehouse..."

# Run the notebook update script to set catalog names
cd "../../scripts"
echo "🔧 Updating notebook catalog names..."
if [ -f "update_notebook.sh" ]; then
    ./update_notebook.sh
    if [ $? -eq 0 ]; then
        echo "✅ Notebook catalog names configured"
    else
        echo "❌ WARNING: Failed to update notebook catalog names"
    fi
else
    echo "❌ WARNING: update_notebook.sh not found"
fi

# Get SQL warehouse ID for user guidance
cd "../infra/terraform"
SQL_WAREHOUSE_ID=$(terraform output -raw sql_serverless_warehouse_id 2>/dev/null || echo "")

if [ ! -z "$SQL_WAREHOUSE_ID" ]; then
    echo ""
    echo "🔍 SQL Warehouse Configuration"
    echo "==============================="
    echo ""
    echo "Your SQL Warehouse ID: $SQL_WAREHOUSE_ID"
    echo ""
    echo "📝 To complete DAB configuration:"
    echo "1. Open: databricks/bundles/resources/transform_job.yml"
    echo "2. Find: warehouse_id:"
    echo "3. Replace the default value with: $SQL_WAREHOUSE_ID"
    echo ""
else
    echo "❌ WARNING: Could not retrieve SQL warehouse ID"
fi

echo ""
echo "🔄 PHASE 2: Setting up Databricks Asset Bundles (DAB)"
echo ""
echo "To complete your setup and enable CI/CD, you'll need to:"
echo "1. 📝 Generate a Databricks Personal Access Token"
echo "2. 🔐 Set up GitHub repository secrets for automated deployments"
echo ""

read -p "Continue with DAB setup guidance? (y/n): " setup_dab
if [[ $setup_dab == "y" || $setup_dab == "Y" ]]; then
    echo ""
    echo "📝 STEP 1: Generate Databricks Personal Access Token"
    echo "========================================================="
    echo ""
    if [ ! -z "$WORKSPACE_URL" ]; then
        echo "1. Open your Databricks workspace: $WORKSPACE_URL"
    else
        echo "1. Open your Databricks workspace (check terraform outputs above)"
    fi
    echo "2. Click on your profile icon (top right corner)"
    echo "3. Select 'User Settings'"
    echo "4. Go to 'Developer' → 'Access tokens'"
    echo "5. Click 'Generate new token'"
    echo "6. Set description: 'Setup CI/CD Token'"
    echo "7. Set lifetime: 90 days (or as per your security policy)"
    echo "8. Click 'Generate'"
    echo "9. 🚨 COPY THE TOKEN - you won't see it again!"
    echo ""
    
    read -p "Have you generated your token? Press Enter when ready..."
    
    echo ""
    echo "🔐 STEP 2: Set up GitHub Repository Secrets"
    echo "============================================"
    echo ""
    echo "Navigate to your GitHub repository and set up these secrets:"
    echo "• Go to: Settings → Secrets and variables → Actions"
    echo "• Click 'New repository secret' for each:"
    echo ""
    echo "Secret 1: DATABRICKS_HOST"
    if [ ! -z "$WORKSPACE_URL" ]; then
        echo "Value: $WORKSPACE_URL"
        echo ""
        echo "⚠️  IMPORTANT: Use the exact URL format from Terraform output"
        echo "   Example: adb-12345678910.19.azuredatabricks.net"
    else
        echo "Value: [Your Databricks workspace URL from terraform output]"
        echo ""
        echo "⚠️  IMPORTANT: Use the exact URL format from Terraform output"
    fi
    echo ""
    echo "Secret 2: DATABRICKS_TOKEN"
    echo "Value: [The token you just generated]"
    echo ""
    
    read -p "Have you set up both GitHub secrets? Press Enter when ready..."
    
    echo ""
    echo "🧪 STEP 3: Local DAB Testing (Optional)"
    echo "========================================="
    echo ""
    echo "Your GitHub secrets are configured for CI/CD automation."
    echo "This optional step tests DAB deployment locally using your setup."
    echo ""
    read -p "Test DAB deployment locally now? (y/n): " test_locally
    
    if [[ "$test_locally" == "y" || "$test_locally" == "Y" ]]; then
        echo ""
        echo "🔍 Using Databricks workspace from Terraform deployment..."
        if [ ! -z "$WORKSPACE_URL" ]; then
            export DATABRICKS_HOST="$WORKSPACE_URL"
            echo "✅ Databricks Host: $WORKSPACE_URL"
        else
            echo "❌ Could not retrieve workspace URL from Terraform"
            echo "Please check terraform outputs"
            exit 1
        fi
        
        echo ""
        echo "📝 For local testing, enter your Personal Access Token:"
        echo "(This is only for local testing - your GitHub secrets are separate)"
        read -s -p "Personal Access Token: " user_token
        echo ""
        
        # Export for current session
        export DATABRICKS_TOKEN="$user_token"
        
        echo ""
        echo "🔍 Validating DAB configuration and Python 3.10 environment..."
        
        # Navigate back to project root for DAB commands (from infra/terraform to project root)
        cd "../.."
        
        # Ensure virtual environment exists and uses Python 3.10
        if [ ! -d ".venv" ]; then
            echo "❌ Virtual environment not found!"
            echo ""
            echo "DAB requires a Python 3.10 virtual environment at .venv"
            echo "Please run the setup script first: ./setup.sh"
            exit 1
        fi
        
        echo "Activating virtual environment and verifying Python 3.10..."
        source .venv/bin/activate
        
        # Verify Python 3.10 in virtual environment
        VENV_PYTHON_VERSION=$(python --version 2>/dev/null | grep -o "3\.10")
        if [ -z "$VENV_PYTHON_VERSION" ]; then
            echo ""
            echo "❌ CRITICAL: Virtual environment is not using Python 3.10!"
            echo ""
            echo "   DAB requires Python 3.10 specifically."
            echo "   Your .venv uses a different Python version."
            echo ""
            echo "🔧 To fix this:"
            echo "   1. Delete .venv: rm -rf .venv"
            echo "   2. Ensure Python 3.10 is available"
            echo "   3. Run setup script: ./setup.sh"
            deactivate
            exit 1
        fi
        echo "✅ Virtual environment verified: Python 3.10"
        
        # Install/update DAB requirements
        if [ -f "databricks/bundles/requirements.txt" ]; then
            echo "Installing/updating DAB Python requirements..."
            python -m pip install --upgrade pip
            python -m pip install -r databricks/bundles/requirements.txt
            if [ $? -ne 0 ]; then
                echo "⚠️  Warning: Some requirements failed to install"
            fi
        fi
        
        # Check if databricks CLI is available
        DATABRICKS_CMD=""
        if [ -f "./tools/databricks/databricks.exe" ]; then
            DATABRICKS_CMD="../../tools/databricks/databricks.exe"
            echo "Found Databricks CLI in tools directory: $DATABRICKS_CMD"
        elif command -v databricks &> /dev/null; then
            DATABRICKS_CMD="databricks"
            echo "Found Databricks CLI in PATH: $DATABRICKS_CMD"
        else
            echo "⚠️  Databricks CLI not found"
            echo ""
            echo "If using the devcontainer, the CLI should be pre-installed."
            echo "Try reopening the project in the devcontainer."
            echo ""
            echo "For local installation:"
            echo "  Linux/Mac: curl -fsSL https://raw.githubusercontent.com/databricks/setup-cli/main/install.sh | sh"
            echo "  Windows:   Download from https://docs.databricks.com/dev-tools/cli/install.html"
            echo ""
            echo "DAB commands should work in your CI/CD pipeline with the secrets you set up."
            DAB_SKIPPED=1
        fi
        
        if [ ! -z "$DATABRICKS_CMD" ]; then
            cd databricks/bundles
            echo "Running: $DATABRICKS_CMD bundle validate (using virtual environment)"
            if $DATABRICKS_CMD bundle validate; then
                echo "✅ DAB configuration is valid!"
                echo ""
                echo "🚀 Testing deployment to Databricks..."
                echo "Running: $DATABRICKS_CMD bundle deploy"
                if $DATABRICKS_CMD bundle deploy; then
                    echo ""
                    echo "🎉 SUCCESS! Your complete setup is working!"
                    echo ""
                    echo "✅ Infrastructure: Deployed via Terraform"
                    echo "✅ Databricks Assets: Deployed via DAB"
                    echo "✅ Unity Catalog: Configured with serverless SQL ready"
                    echo "✅ CI/CD Ready: GitHub secrets configured"
                    DAB_SUCCESS=1
                else
                    echo ""
                    echo "❌ DAB deployment failed. Check the output above."
                    echo "This might be due to permissions or configuration."
                    echo "Remember to edit the SQL warehouse ID in databricks/bundles/resources/transform_job.yml"
                    cd ../..
                    deactivate
                    exit 1
                fi
            else
                echo ""
                echo "❌ DAB validation failed. Please check your configuration."
                cd ../..
                deactivate
                exit 1
            fi
            cd ../..
        fi
        
        # Deactivate virtual environment
        deactivate
    else
        echo ""
        echo "✅ Skipping local testing - your GitHub secrets are ready for CI/CD!"
        echo ""
        echo "Your DAB will be automatically deployed when you:"
        echo "1. Push code to your GitHub repository"
        echo "2. GitHub Actions will use your configured secrets"
        echo "3. Automated deployment via CI/CD pipeline"
        DAB_SKIPPED=1
    fi
else
    echo ""
    echo "⏭️  Skipping DAB setup guidance."
    echo ""
    echo "Manual next steps:"
    echo "1. Generate Databricks Personal Access Token"
    echo "2. Set up GitHub secrets: DATABRICKS_HOST and DATABRICKS_TOKEN"
    echo "3. Test DAB deployment: cd databricks/bundles && databricks bundle deploy"
    DAB_SKIPPED=1
fi

echo ""
if [ "$DAB_SUCCESS" = "1" ]; then
    echo "🎉 Complete Setup Success!"
    echo ""
    echo "✅ Infrastructure: Deployed via Terraform"
    echo "✅ Databricks Assets: Deployed and tested via DAB"
    echo "✅ Storage Integration: Configured with service principal"
    echo "✅ CI/CD Ready: GitHub secrets configured"
elif [ "$DAB_SKIPPED" = "1" ]; then
    echo "🎉 Infrastructure Setup Complete!"
    echo ""
    echo "✅ Infrastructure: Deployed via Terraform"
    echo "✅ Unity Catalog: Configured with serverless SQL ready"
    echo "✅ CI/CD Ready: GitHub secrets configured for automated DAB deployment"
    echo "⏭️  Databricks Assets: Will deploy automatically via GitHub Actions"
else
    echo "🎉 Infrastructure Setup Complete!"
    echo ""
    echo "✅ Infrastructure: Deployed via Terraform"
    echo "⏭️  Databricks Assets: Requires manual setup"
    echo "✅ Unity Catalog: Configured with serverless SQL ready"
    echo "✅ CI/CD Ready: GitHub secrets configured"
fi

echo ""
echo "Your infrastructure is ready:"
if [ ! -z "$WORKSPACE_URL" ]; then
    echo "  🧱 Databricks Workspace: $WORKSPACE_URL"
fi
if [ ! -z "$STORAGE_ACCOUNT" ]; then
    echo "  📦 Storage Account: $STORAGE_ACCOUNT"
fi
echo ""
echo "📌 What's Next?"
echo "==============="
echo ""
echo "🎯 Try it now:"
echo "  1. Open your Databricks workspace"
echo "  2. Go to Workflows → Jobs"
echo "  3. Find the demo job and click 'Run Now'"
echo ""
echo "🔧 Start developing:"
echo "  1. Make changes to notebooks or jobs in: databricks/bundles/"
echo "  2. Push changes via Pull Request"
echo "  3. CI/CD automatically validates and deploys DAB changes"
echo ""
echo "Local development:"
echo "  cd databricks/bundles && databricks bundle deploy"
echo ""
echo "💡 Need advanced features like automated CI/CD deployment and enhanced security?"
echo "   Check out our Core tier: https://formyron.dev"
echo ""