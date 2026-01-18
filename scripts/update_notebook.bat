@echo off
REM Unity Catalog notebook configuration
REM This script updates notebook catalog names based on Terraform workspace name
REM This script should be run after Terraform deployment

echo 🔧 Configuring Unity Catalog notebook settings...

REM Get infrastructure details from Terraform outputs
cd /d "%~dp0..\infra\terraform"

echo 📋 Retrieving workspace information...
for /f "tokens=*" %%i in ('terraform output -raw prefix 2^>nul') do set PREFIX=%%i
for /f "tokens=*" %%i in ('terraform output -raw stage 2^>nul') do set STAGE=%%i

if "%PREFIX%"=="" (
    echo ❌ ERROR: Failed to get prefix from Terraform outputs
    echo    Make sure Terraform has been applied successfully
    exit /b 1
)

if "%STAGE%"=="" (
    echo ❌ ERROR: Failed to get stage from Terraform outputs
    echo    Make sure Terraform has been applied successfully
    exit /b 1
)

REM Construct the names based on terraform naming conventions
set CATALOG_NAME=%PREFIX%_%STAGE%_dbw
set CONTAINER_NAME=%PREFIX%-%STAGE%-container
REM Storage account name: lowercase, no dashes
for /f "delims=" %%a in ('powershell -Command "('%PREFIX%%STAGE%storage').ToLower() -replace '-', ''"') do set STORAGE_ACCOUNT_NAME=%%a

echo ✅ Prefix: %PREFIX%
echo ✅ Stage: %STAGE%
echo ✅ Catalog Name: %CATALOG_NAME%
echo ✅ Container Name: %CONTAINER_NAME%
echo ✅ Storage Account: %STORAGE_ACCOUNT_NAME%
echo.

REM Update the notebook file with correct names
set SQL_JOB_FILE=..\..\databricks\bundles\notebooks\unity_catalog_sql_job.sql

echo 📝 Updating SQL notebook with correct names...

REM Replace the old hardcoded values with the new dynamic values
REM Replace catalog name (mycompany_dev_dbw -> {prefix}_{stage}_dbw)
powershell -Command "(Get-Content '%SQL_JOB_FILE%') -replace 'mycompany_dev_dbw', '%CATALOG_NAME%' | Set-Content '%SQL_JOB_FILE%'"

REM Replace container name (mycompany-dev-container -> {prefix}-{stage}-container)
powershell -Command "(Get-Content '%SQL_JOB_FILE%') -replace 'mycompany-dev-container', '%CONTAINER_NAME%' | Set-Content '%SQL_JOB_FILE%'"

REM Replace storage account name (mycompanydevstorage -> {prefix}{stage}storage)
powershell -Command "(Get-Content '%SQL_JOB_FILE%') -replace 'mycompanydevstorage', '%STORAGE_ACCOUNT_NAME%' | Set-Content '%SQL_JOB_FILE%'"

echo ✅ SQL notebook updated with:
echo    - Catalog: %CATALOG_NAME%
echo    - Container: %CONTAINER_NAME%
echo    - Storage Account: %STORAGE_ACCOUNT_NAME%
echo.
echo ✅ Unity Catalog configuration complete!
echo.
