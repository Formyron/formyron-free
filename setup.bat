@echo off
setlocal enabledelayedexpansion
title Formyron - Quick Setup

echo.
echo   ███████╗ ██████╗ ██████╗ ███╗   ███╗██╗   ██╗██████╗  ██████╗ ███╗   ██╗
echo   ██╔════╝██╔═══██╗██╔══██╗████╗ ████║╚██╗ ██╔╝██╔══██╗██╔═══██╗████╗  ██║
echo   █████╗  ██║   ██║██████╔╝██╔████╔██║ ╚████╔╝ ██████╔╝██║   ██║██╔██╗ ██║
echo   ██╔══╝  ██║   ██║██╔══██╗██║╚██╔╝██║  ╚██╔╝  ██╔══██╗██║   ██║██║╚██╗██║
echo   ██║     ╚██████╔╝██║  ██║██║ ╚═╝ ██║   ██║   ██║  ██║╚██████╔╝██║ ╚████║
echo   ╚═╝      ╚═════╝ ╚═╝  ╚═╝╚═╝     ╚═╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝
echo.
echo   🚀 Formyron - Turnkey Databricks Infrastructure
echo.
echo   What you'll get:
echo   ✅ Secure Databricks workspace with VNet injection
echo   ✅ Azure Storage integration for your data  
echo   ✅ Premium Databricks features included
echo   ✅ Infrastructure as Code with Terraform
echo   ✅ Ready for production workloads
echo.
echo   ⏱️  Setup time: ~10 minutes
echo.
timeout /t 2 /nobreak >nul

echo 🔍 Checking prerequisites...
echo.

REM Check Azure CLI
echo Checking Azure CLI...
where az >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo ❌ Azure CLI not found. Please install from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli
    echo    After installation, run: az login
    pause
    exit /b 1
)
echo ✅ Azure CLI found

REM Check if user is logged into Azure
echo Checking Azure authentication...
echo | az account list --output table >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo ❌ Not logged into Azure. Please run: az login
    echo    Then run this script again
    pause
    exit /b 1
)
echo ✅ Azure authentication verified

REM Check Terraform
echo Checking Terraform...
terraform version >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo ❌ Terraform not found. Please install from: https://www.terraform.io/downloads
    pause
    exit /b 1
)
echo ✅ Terraform found

REM Check Python 3.10 - CRITICAL REQUIREMENT
echo.
echo ⚠️  IMPORTANT: Databricks Asset Bundles requires Python 3.10 specifically
echo Checking Python 3.10...
python --version 2>nul | findstr "3.10" >nul
if !ERRORLEVEL! neq 0 (
    echo.
    echo ❌ CRITICAL: Python 3.10 not found!
    echo.
    echo    Databricks Asset Bundles ^(DAB^) requires Python 3.10 specifically.
    echo    Other Python versions ^(3.9, 3.11, 3.12^) will NOT work.
    echo.
    echo    📥 Install Python 3.10 from: https://www.python.org/downloads/
    echo    💡 Make sure 'python' command points to Python 3.10
    echo    🔧 You may need to adjust your PATH or use 'py -3.10' on Windows
    echo.
    pause
    exit /b 1
)
echo ✅ Python 3.10 found and verified

REM Note: Databricks CLI will be installed via pip in the virtual environment
echo Checking Databricks CLI...
echo ℹ️  Databricks CLI will be installed via pip in the Python virtual environment
echo    (This is the recommended approach for consistency and maintainability)

REM Check/Create Python virtual environment with Python 3.10 validation
echo.
echo 🐍 Setting up Python virtual environment...
if not exist ".venv" (
    echo ⚠️  Virtual environment not found. Creating .venv with Python 3.10...
    echo.
    echo    📋 Note: DAB requires Python 3.10 in the virtual environment
    python -m venv .venv
    if !ERRORLEVEL! neq 0 (
        echo ❌ Failed to create virtual environment
        echo.
        echo Troubleshooting:
        echo - Ensure Python 3.10 is properly installed
        echo - Try running: py -3.10 -m venv .venv on Windows
        echo - Check your Python installation and PATH
        pause
        exit /b 1
    )
    echo ✅ Virtual environment created at .venv
    
    REM Verify the virtual environment is using Python 3.10
    echo 🔍 Verifying virtual environment Python version...
    call .venv\Scripts\activate.bat
    python --version 2>nul | findstr "3.10" >nul
    if !ERRORLEVEL! neq 0 (
        echo.
        echo ❌ CRITICAL: Virtual environment is not using Python 3.10!
        echo.
        echo    The .venv was created but doesn't use Python 3.10.
        echo    This will cause DAB deployment failures.
        echo.
        echo 🔧 To fix this:
        echo    1. Delete the .venv folder
        echo    2. Ensure 'python' command points to Python 3.10
        echo    3. Run this script again
        echo.
        echo    Alternative: Try 'py -3.10 -m venv .venv' manually
        call .venv\Scripts\deactivate.bat
        pause
        exit /b 1
    )
    echo ✅ Virtual environment verified: Python 3.10
    call .venv\Scripts\deactivate.bat
) else (
    echo ✅ Virtual environment found at .venv
    
    REM Verify existing virtual environment is using Python 3.10
    echo 🔍 Verifying existing virtual environment Python version...
    call .venv\Scripts\activate.bat
    python --version 2>nul | findstr "3.10" >nul
    if !ERRORLEVEL! neq 0 (
        echo.
        echo ❌ WARNING: Existing virtual environment is not using Python 3.10!
        echo.
        echo    Your .venv exists but uses a different Python version.
        echo    This will cause DAB deployment failures.
        echo.
        set /p recreate="Recreate .venv with Python 3.10? (y/n): "
        if /i "!recreate!"=="y" (
            call .venv\Scripts\deactivate.bat
            echo Removing old virtual environment...
            rmdir /s /q .venv
            echo Creating new virtual environment with Python 3.10...
            python -m venv .venv
            if !ERRORLEVEL! neq 0 (
                echo ❌ Failed to recreate virtual environment
                pause
                exit /b 1
            )
            call .venv\Scripts\activate.bat
            python --version 2>nul | findstr "3.10" >nul
            if !ERRORLEVEL! neq 0 (
                echo ❌ Still not using Python 3.10 after recreation
                echo Please ensure your 'python' command points to Python 3.10
                call .venv\Scripts\deactivate.bat
                pause
                exit /b 1
            )
            echo ✅ Virtual environment recreated with Python 3.10
            call .venv\Scripts\deactivate.bat
        ) else (
            echo.
            echo ⚠️  Continuing with existing .venv, but DAB may fail
            echo You can manually recreate later by deleting .venv folder and running this script again
            call .venv\Scripts\deactivate.bat
        )
    ) else (
        echo ✅ Existing virtual environment verified: Python 3.10
        call .venv\Scripts\deactivate.bat
    )
)

REM Install DAB requirements if they exist
if exist "databricks\bundles\requirements.txt" (
    echo Installing DAB Python requirements...
    call .venv\Scripts\activate.bat
    python -m pip install --upgrade pip
    python -m pip install -r databricks\bundles\requirements.txt
    if !ERRORLEVEL! neq 0 (
        echo Warning: Failed to install some requirements, but continuing...
    ) else (
        echo ✅ DAB requirements installed in virtual environment
    )
    call .venv\Scripts\deactivate.bat
)

echo.
echo ✅ All prerequisites satisfied!
echo.

set /p start="Ready to start infrastructure deployment? (y/n): "
if /i not "%start%"=="y" (
    echo Setup cancelled. Run setup.bat anytime to start!
    pause
    exit /b 0
)

echo.
echo 🔧 Starting automated setup...
call scripts\deploy.bat
if !ERRORLEVEL! neq 0 (
    echo.
    echo ❌ Setup failed during deployment!
    echo Please check the error messages above and try again.
    pause
    exit /b 1
)

echo.
echo 🎉 Setup complete! Your Databricks environment is ready.
echo.
pause