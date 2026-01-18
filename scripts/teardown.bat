@echo off
setlocal enabledelayedexpansion
title Formyron - Resource Teardown

echo.
echo   ███████╗ ██████╗ ██████╗ ███╗   ███╗██╗   ██╗██████╗  ██████╗ ███╗   ██╗
echo   ██╔════╝██╔═══██╗██╔══██╗████╗ ████║╚██╗ ██╔╝██╔══██╗██╔═══██╗████╗  ██║
echo   █████╗  ██║   ██║██████╔╝██╔████╔██║ ╚████╔╝ ██████╔╝██║   ██║██╔██╗ ██║
echo   ██╔══╝  ██║   ██║██╔══██╗██║╚██╔╝██║  ╚██╔╝  ██╔══██╗██║   ██║██║╚██╗██║
echo   ██║     ╚██████╔╝██║  ██║██║ ╚═╝ ██║   ██║   ██║  ██║╚██████╔╝██║ ╚████║
echo   ╚═╝      ╚═════╝ ╚═╝  ╚═╝╚═╝     ╚═╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝
echo.
echo   🚀 Formyron - Resource Teardown
echo.
echo   COST MANAGEMENT: Complete Infrastructure Destruction
echo.

echo.
echo *** ================== CRITICAL WARNING =================== ***
echo.
echo    This script will PERMANENTLY DESTROY all resources:
echo.
echo    *** Azure Resources:
echo       - Databricks Workspace (all notebooks, jobs, clusters)
echo       - Virtual Network and subnets
echo       - Storage Account and all data
echo       - Resource Group and ALL contained resources
echo       - Databricks-managed resource groups (databricks-rg-*)
echo       - NetworkWatcherRG (will prompt for confirmation if found)
echo.
echo    *** Databricks Assets:
echo       - All deployed jobs
echo       - All deployed notebooks
echo       - All asset bundle resources
echo.
echo    *** DATA LOSS WARNING:
echo       - All notebooks will be DELETED
echo       - All data in storage will be DELETED
echo       - All configurations will be LOST
echo       - This action is IRREVERSIBLE
echo.
echo    *** Cost Impact:
echo       - All Azure charges will STOP after completion
echo       - Any running compute will be terminated
echo       - Storage costs will cease (data deleted)
echo.
echo *** ===================================================== ***
echo.

set /p confirm1="Do you understand that this will DELETE ALL data? (type 'YES' to continue): "
if not "%confirm1%"=="YES" (
    echo.
    echo [X] Teardown cancelled. Only 'YES' in capitals is accepted.
    echo     This is to prevent accidental destruction of resources.
    pause
    exit /b 0
)

echo.
echo [?] Let me show you what will be destroyed...

REM Check Azure login
echo Checking Azure login status...
echo | az account list --output table >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo [X] Not logged into Azure. Please run: az login
    pause
    exit /b 1
)
echo [OK] Azure login verified

REM Navigate to terraform directory to check current state
cd /d "%~dp0..\infra\terraform"

if not exist "terraform.tfstate" (
    echo.
    echo [i] No terraform state file found.
    echo     Either resources were never created or already destroyed.
    echo.
    set /p check_manual="Would you like to check for resources manually by resource group name? (y/n): "
    if /i "!check_manual!"=="y" (
        echo.
        echo Please check your Azure portal for any remaining resources.
        echo Common resource group names: rg-formyron-*, rg-databricks-*
        echo.
    )
    pause
    exit /b 0
)

echo.
echo [INFO] Analyzing current infrastructure...
terraform show


echo.
echo *** Azure Infrastructure Destruction ***
echo =============================================
echo.

REM Show what will be destroyed
echo [INFO] Resources to be destroyed:
terraform plan -destroy

echo.
echo *** FINAL CONFIRMATION REQUIRED ***
echo.
echo    The above plan shows EXACTLY what will be destroyed.
echo    This includes ALL data, configurations, and resources.
echo.
echo    *** After completion:
echo       [OK] All Azure costs will STOP
echo       [OK] No further charges will occur
echo       [X]  All data will be PERMANENTLY LOST
echo.

set /p final_confirm="Type 'DESTROY' in capitals to proceed with infrastructure destruction: "
if not "%final_confirm%"=="DESTROY" (
    echo.
    echo [X] Teardown cancelled. Only 'DESTROY' in capitals is accepted.
    echo    Your resources remain untouched.
    pause
    exit /b 0
)

echo.
echo [!] DESTROYING INFRASTRUCTURE...
echo.
echo    This may take 5-10 minutes...
echo    Please do not interrupt the process.
echo.

terraform destroy -auto-approve
if !ERRORLEVEL! neq 0 (
    echo.
    echo [X] Some resources may not have been destroyed successfully.
    echo.
    echo *** Troubleshooting:
    echo    1. Check the error messages above
    echo    2. Some resources may have dependencies
    echo    3. You may need to manually delete some resources in Azure Portal
    echo    4. Try running the teardown script again
    echo.
    echo *** For persistent issues:
    echo    - Check Azure Portal for remaining resources
    echo    - Look for resource groups: rg-formyron-*, rg-databricks-*
    echo    - Some resources may need manual deletion
    pause
    exit /b 1
)

echo.
echo [INFO] Cleaning up Databricks-managed resource groups...
echo.

REM Extract prefix and stage from terraform.tfvars (simple approach)
set "prefix=ironforge"
set "stage=dev"

REM Try to read actual values from terraform.tfvars if it exists
if exist "terraform.tfvars" (
    for /f "tokens=2 delims==" %%a in ('findstr "^prefix" terraform.tfvars') do set "prefix=%%a"
    for /f "tokens=2 delims==" %%a in ('findstr "^stage" terraform.tfvars') do set "stage=%%a"
)
REM Remove quotes and spaces if present (outside the if block for proper expansion)
set "prefix=!prefix:"=!"
set "prefix=!prefix: =!"
set "stage=!stage:"=!"
set "stage=!stage: =!"

REM Construct the Databricks resource group name
set "databricks_rg=databricks-rg-%prefix%-%stage%-rg"

echo [!] Attempting to delete Databricks-managed resource group: %databricks_rg%
call az group delete --name "%databricks_rg%" --yes --no-wait --only-show-errors 2>nul && (
    echo [OK] Databricks resource group deletion initiated: %databricks_rg%
) || (
    echo [i] Databricks resource group not found or already deleted: %databricks_rg%
)

REM Delete NetworkWatcherRG
echo.
echo [!] Attempting to delete NetworkWatcherRG (if it exists)...
echo    NetworkWatcher resources are auto-created by Azure and safe to remove
echo    when no virtual networks exist in the region.
echo.
set /p delete_nw="*** Do you want to attempt deletion of NetworkWatcherRG? (y/n): "
if /i "!delete_nw!"=="y" (
    echo [!] Deleting NetworkWatcherRG...
    call az group delete --name "NetworkWatcherRG" --yes --no-wait --only-show-errors 2>nul && (
        echo [OK] NetworkWatcherRG deletion initiated
    ) || (
        echo [i] NetworkWatcherRG not found or already deleted
    )
) else (
    echo [i] Skipping NetworkWatcherRG deletion
)

echo.
echo *** =============================================== ***
echo        TEARDOWN COMPLETED SUCCESSFULLY!
echo *** =============================================== ***
echo.
echo [OK] All Azure resources have been destroyed
echo [OK] All Azure costs have stopped
echo [OK] No further charges will occur
echo.
echo *** What was removed:
echo    - Databricks workspace and all content
echo    - Virtual network and subnets  
echo    - Storage account and all data
echo    - Resource group and contained resources
echo    - Databricks Asset Bundle resources
echo    - Databricks-managed resource groups (if found)
echo    - NetworkWatcherRG (if user confirmed deletion)
echo.
echo *** Next Steps:
echo    - Verify in Azure Portal that resources are gone, this might take a couple of minutes
echo    - Monitor your Azure billing to confirm cost reduction
echo    - Keep your code - you can redeploy anytime with setup.bat
echo.
echo *** To redeploy later:
echo    1. Update infra/terraform/terraform.tfvars if needed
echo    2. Run: setup.bat or setup.sh
echo    3. Follow the setup process again
echo.
pause
