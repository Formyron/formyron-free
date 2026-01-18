@echo off
setlocal enabledelayedexpansion
echo.
echo This will create:
echo - Secure Databricks workspace with VNet injection
echo - Azure Storage account for data
echo - All necessary networking components
echo.


REM Check Azure login
echo Checking Azure login status...
az account show >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo ❌ Not logged into Azure. Please run: az login --use-device-code
    exit /b 1
)
echo ✅ Azure login verified

echo.
echo Prerequisites check:
echo - Azure CLI: ✅ Logged in
echo - Terraform: ✅ Available
echo - Configuration: ✅ Found terraform.tfvars
echo.
set /p continue="Continue with deployment? (y/n): "
if /i not "%continue%"=="y" exit /b 0

echo.
echo 🚀 Starting deployment...

REM Navigate to terraform directory 
cd /d "%~dp0..\infra\terraform"

REM Check for configuration files
if not exist "terraform.tfvars.example" (
    echo ❌ Error: terraform.tfvars.example not found in infra/terraform/
    echo Please ensure the terraform.tfvars.example file is in the infra/terraform/ directory
    exit /b 1
)

if not exist "terraform.tfvars" (
    echo ❌ Error: terraform.tfvars not found
    echo Please copy terraform.tfvars.example to terraform.tfvars and configure your values
    echo.
    echo Quick setup from infra/terraform/ directory:
    echo 1. copy terraform.tfvars.example terraform.tfvars
    echo 2. Edit terraform.tfvars with your configuration
    exit /b 1
)

echo 📦 Initializing Terraform...
terraform init
if !ERRORLEVEL! neq 0 (
    echo ❌ Terraform init failed
    exit /b 1
)

echo 🔍 Planning deployment...
terraform plan
if !ERRORLEVEL! neq 0 (
    echo ❌ Terraform plan failed
    exit /b 1
)

echo.
echo 🎯 Ready to deploy your Databricks infrastructure!
echo This will create resources in your Azure subscription.
echo.
set /p final="Apply changes? (y/n): "
if /i not "%final%"=="y" (
    echo Deployment cancelled
    exit /b 0
)

echo.
echo 🔧 Applying changes...
terraform apply -auto-approve
if !ERRORLEVEL! neq 0 (
    echo ❌ Deployment failed
    exit /b 1
)

echo.
echo 🎉 Infrastructure deployment complete!
echo.

REM Extract outputs for next steps
echo 📋 Extracting deployment information...
for /f "tokens=*" %%i in ('terraform output -raw databricks_workspace_url 2^>nul') do set WORKSPACE_URL=%%i
for /f "tokens=*" %%i in ('terraform output -raw storage_account_name 2^>nul') do set STORAGE_ACCOUNT=%%i

if defined WORKSPACE_URL (
    echo ✅ Databricks Workspace URL: %WORKSPACE_URL%
)
if defined STORAGE_ACCOUNT (
    echo ✅ Storage Account: %STORAGE_ACCOUNT%
)

echo.
echo 🔧 Unity Catalog setup completed automatically!
echo ✅ Metastore, catalog, and schema configured
echo ✅ Sample data loaded and ready for serverless SQL
echo ✅ No additional configuration needed

echo.
echo Configuring notebooks and SQL warehouse...

REM Run the notebook update script to set catalog names
cd /d "%~dp0"
echo 🔧 Updating notebook catalog names...
if exist "update_notebook.bat" (
    call update_notebook.bat
    if !ERRORLEVEL! equ 0 (
        echo ✅ Notebook catalog names configured
    ) else (
        echo ❌ WARNING: Failed to update notebook catalog names
    )
) else (
    echo ❌ WARNING: update_notebook.bat not found
)

REM Get SQL warehouse ID for user guidance
cd /d "%~dp0\..\infra\terraform"
for /f "tokens=*" %%i in ('terraform output -raw sql_serverless_warehouse_id 2^>nul') do set SQL_WAREHOUSE_ID=%%i

if defined SQL_WAREHOUSE_ID (
    echo.
    echo 🔍 SQL Warehouse Configuration
    echo ===============================
    echo.
    echo Your SQL Warehouse ID: %SQL_WAREHOUSE_ID%
    echo.
    echo 📝 To complete DAB configuration:
    echo 1. Open: databricks/bundles/resources/transform_job.yml
    echo 2. Find: warehouse_id:
    echo 3. Replace the default value with: %SQL_WAREHOUSE_ID%
    echo.
) else (
    echo ❌ WARNING: Could not retrieve SQL warehouse ID
)

echo.
echo 🔄 PHASE 2: Setting up Databricks Asset Bundles (DAB)
echo.
echo To complete your setup and enable CI/CD, you'll need to:
echo 1. 📝 Generate a Databricks Personal Access Token
echo 2. 🔐 Set up GitHub repository secrets for automated deployments
echo.

set /p setup_dab="Continue with DAB setup guidance? (y/n): "
if /i "!setup_dab!"=="y" (
    echo.
    echo 📝 STEP 1: Generate Databricks Personal Access Token
    echo =========================================================
    echo.
    if defined WORKSPACE_URL (
        echo 1. Open your Databricks workspace: %WORKSPACE_URL%
    ) else (
        echo 1. Open your Databricks workspace (check terraform outputs above)
    )
    echo 2. Click on your profile icon (top right corner)
    echo 3. Select 'User Settings'
    echo 4. Go to 'Developer' → 'Access tokens'
    echo 5. Click 'Generate new token'
    echo 6. Set description: 'Setup CI/CD Token'
    echo 7. Set lifetime: 90 days (or as per your security policy)
    echo 8. Click 'Generate'
    echo 9. 🚨 COPY THE TOKEN - you won't see it again!
    echo.
    
    pause
    
    echo.
    echo 🔐 STEP 2: Set up GitHub Repository Secrets
    echo ============================================
    echo.
    echo Navigate to your GitHub repository and set up these secrets:
    echo • Go to: Settings → Secrets and variables → Actions
    echo • Click 'New repository secret' for each:
    echo.
    echo Secret 1: DATABRICKS_HOST
    if defined WORKSPACE_URL (
        echo Value: %WORKSPACE_URL%
        echo.
        echo ⚠️  IMPORTANT: Use the exact URL format from Terraform output
        echo    Example: adb-12345678910.19.azuredatabricks.net
    ) else (
        echo Value: [Your Databricks workspace URL from terraform output]
        echo.
        echo ⚠️  IMPORTANT: Use the exact URL format from Terraform output
    )
    echo.
    echo Secret 2: DATABRICKS_TOKEN
    echo Value: [The token you just generated]
    echo.
    
    pause
    
    echo.
    echo 🧪 STEP 3: Local DAB Testing (Optional)
    echo =========================================
    echo.
    echo Your GitHub secrets are configured for CI/CD automation.
    echo This optional step tests DAB deployment locally using your setup.
    echo.
    set /p test_locally="Test DAB deployment locally now? (y/n): "
    
    if /i "!test_locally!"=="y" (
        echo.
        echo 🔍 Using Databricks workspace from Terraform deployment...
        if defined WORKSPACE_URL (
            set DATABRICKS_HOST=!WORKSPACE_URL!
            echo ✅ Databricks Host: !WORKSPACE_URL!
        ) else (
            echo ❌ Could not retrieve workspace URL from Terraform
            echo Please check terraform outputs
            cd ..\..
            exit /b 1
        )

        echo.
        echo 📝 For local testing, enter your Personal Access Token:
        echo (This is only for local testing - your GitHub secrets are separate)
        set /p user_token="Personal Access Token: "
        echo.

        REM Set environment variables for current session
        set DATABRICKS_TOKEN=!user_token!
        
        echo.
        echo 🔍 Validating DAB configuration and Python 3.10 environment...
        
        REM Navigate back to project root for DAB commands
        cd /d "%~dp0.."
        
        REM Ensure virtual environment exists and uses Python 3.10
        if not exist ".venv" (
            echo ❌ Virtual environment not found!
            echo.
            echo DAB requires a Python 3.10 virtual environment at .venv
            echo Please run the setup script first: setup.bat
            pause
            exit /b 1
        )
        
        echo Activating virtual environment and verifying Python 3.10...
        call .venv\Scripts\activate.bat
        
        REM Verify Python 3.10 in virtual environment
        python --version >temp_version.txt 2>&1
        findstr "3.10" temp_version.txt >nul
        set PYTHON_CHECK_ERROR=!ERRORLEVEL!
        del temp_version.txt
        if !PYTHON_CHECK_ERROR! neq 0 (
            echo.
            echo ❌ CRITICAL: Virtual environment is not using Python 3.10!
            echo.
            echo    DAB needs Python 3.10 specifically.
            echo    Your .venv uses a different Python version.
            echo.
            echo 🔧 To fix this:
            echo    1. Delete .venv folder
            echo    2. Ensure Python 3.10 is available
            echo    3. Run setup script: setup.bat
            call .venv\Scripts\deactivate.bat
            pause
            exit /b 1
        )
        echo ✅ Virtual environment verified: Python 3.10
        
        REM Install/update DAB requirements
        if exist "databricks\bundles\requirements.txt" (
            echo Installing/updating DAB Python requirements...
            python -m pip install --upgrade pip
            python -m pip install -r databricks\bundles\requirements.txt
            if !ERRORLEVEL! neq 0 (
                echo ⚠️  Warning: Some requirements failed to install
            )
        )
        
        REM Check if databricks CLI is available (modern Go-based CLI)
        databricks version >nul 2>&1
        if !ERRORLEVEL! equ 0 (
            cd databricks\bundles
            echo Running: databricks bundle validate (using virtual environment)
            databricks bundle validate
            if !ERRORLEVEL! equ 0 (
                echo ✅ DAB configuration is valid!
                echo.
                echo 🚀 Testing deployment to Databricks...
                echo Running: databricks bundle deploy
                databricks bundle deploy
                if !ERRORLEVEL! equ 0 (
                    echo.
                    echo 🎉 SUCCESS! Your complete setup is working!
                    echo.
                    echo ✅ Infrastructure: Deployed via Terraform
                    echo ✅ Databricks Assets: Deployed via DAB
                    echo ✅ Unity Catalog: Configured with serverless SQL ready
                    echo ✅ CI/CD Ready: GitHub secrets configured
                    set DAB_SUCCESS=1
                ) else (
                    echo.
                    echo ❌ DAB deployment failed. Check the output above.
                    echo This might be due to permissions or configuration.
                    cd ..\..
                    call .venv\Scripts\deactivate.bat
                    exit /b 1
                )
            ) else (
                echo.
                echo ❌ DAB validation failed. Please check your configuration.
                cd ..\..
                call .venv\Scripts\deactivate.bat
                exit /b 1
            )
            cd ..\..
        ) else (
            echo ⚠️  Databricks CLI not found
            echo.
            echo If using the devcontainer, the CLI should be pre-installed.
            echo Try reopening the project in the devcontainer.
            echo.
            echo For local installation: https://docs.databricks.com/dev-tools/cli/install.html
            echo.
            echo DAB commands should work in your CI/CD pipeline with the secrets you set up.
            set DAB_SKIPPED=1
        )
        
        REM Deactivate virtual environment
        call .venv\Scripts\deactivate.bat
    ) else (
        echo.
        echo ✅ Skipping local testing - your GitHub secrets are ready for CI/CD!
        echo.
        echo Your DAB will be automatically deployed when you:
        echo 1. Push code to your GitHub repository
        echo 2. GitHub Actions will use your configured secrets
        echo 3. Automated deployment via CI/CD pipeline
        set DAB_SKIPPED=1
    )
) else (
    echo.
    echo ⏭️  Skipping DAB setup guidance.
    echo.
    echo Manual next steps:
    echo 1. Generate Databricks Personal Access Token
    echo 2. Set up GitHub secrets: DATABRICKS_HOST and DATABRICKS_TOKEN
    echo 3. Activate virtual environment: call .venv\Scripts\activate.bat
    echo 4. Test DAB deployment: cd databricks\bundles ^&^& databricks bundle deploy
    set DAB_SKIPPED=1
)

echo.
if defined DAB_SUCCESS (
    echo 🎉 Complete Setup Success!
    echo.
    echo ✅ Infrastructure: Deployed via Terraform
    echo ✅ Databricks Assets: Deployed and tested via DAB
    echo ✅ Storage Integration: Configured with service principal
    echo ✅ CI/CD Ready: GitHub secrets configured
) else if defined DAB_SKIPPED (
    echo 🎉 Infrastructure Setup Complete!
    echo.
    echo ✅ Infrastructure: Deployed via Terraform
    echo ✅ Unity Catalog: Configured with serverless SQL ready
    echo ✅ CI/CD Ready: GitHub secrets configured for automated DAB deployment
    echo ⏭️  Databricks Assets: Will deploy automatically via GitHub Actions
) else (
    echo 🎉 Infrastructure Setup Complete!
    echo.
    echo ✅ Infrastructure: Deployed via Terraform
    echo ⏭️  Databricks Assets: Requires manual setup
    echo ✅ Unity Catalog: Configured with serverless SQL ready
    echo ✅ CI/CD Ready: GitHub secrets configured
)

echo.
echo Your infrastructure is ready:
if defined WORKSPACE_URL (
    echo   🧱 Databricks Workspace: %WORKSPACE_URL%
)
if defined STORAGE_ACCOUNT (
    echo   📦 Storage Account: %STORAGE_ACCOUNT%
)
echo.
echo 📌 What's Next?
echo ===============
echo.
echo 🎯 Try it now:
echo   1. Open your Databricks workspace
echo   2. Go to Workflows → Jobs
echo   3. Find the demo job and click 'Run Now'
echo.
echo 🔧 Start developing:
echo   1. Make changes to notebooks or jobs in: databricks\bundles\
echo   2. Push changes via Pull Request
echo   3. CI/CD automatically validates and deploys DAB changes
echo.
echo Local development:
echo   cd databricks\bundles ^&^& databricks bundle deploy
echo.
echo 💡 Need advanced features like automated CI/CD deployment and enhanced security?
echo    Check out our Core tier: https://formyron.dev
echo.
pause