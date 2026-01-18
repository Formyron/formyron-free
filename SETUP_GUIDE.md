# Formyron Free - Complete Setup Guide

This guide walks you through the complete setup process for your Databricks infrastructure and CI/CD pipeline.

## Recommended: Devcontainer Setup (Easiest!)

**Skip all manual tool installation with a devcontainer!** This is the fastest and most reliable way to get started.

> **Why devcontainer?**
> - ✅ No Python version conflicts
> - ✅ No manual tool installation
> - ✅ Consistent environment for everyone
> - ✅ Works on Windows, Mac, Linux
> - ✅ Pre-configured VS Code extensions (Python, Terraform, Databricks)
> - ✅ Azure CLI credentials persist between sessions

### Requirements
- [VS Code](https://code.visualstudio.com/) with [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
- OR [GitHub Codespaces](https://github.com/features/codespaces) (cloud-based, no local setup needed)
- Docker Desktop (for local devcontainers)

### Setup Steps

1. **Clone the repository:**
   ```bash
   git clone https://github.com/formyron/formyron-free.git
   cd formyron-free
   ```

2. **Open in VS Code:**
   ```bash
   code .
   ```

3. **Open in devcontainer:**
   - VS Code will prompt: "Folder contains a Dev Container configuration. Reopen folder to develop in a container?"
   - Click **"Reopen in Container"**
   - OR use Command Palette (`Ctrl+Shift+P` / `Cmd+Shift+P`): "Dev Containers: Reopen in Container"

4. **Wait for container to build:**
   - First time: ~5-10 minutes (installs Python 3.10, Azure CLI, Terraform, Databricks CLI)
   - Subsequent opens: ~30 seconds (uses cached image)
   - Virtual environment automatically created at `.venv`
   - All Python dependencies pre-installed

5. **You're ready!** The container includes:
   - ✅ Python 3.10 (exact version required)
   - ✅ Azure CLI
   - ✅ Terraform >= 1.4
   - ✅ Databricks CLI
   - ✅ All Python dependencies
   - ✅ Proper virtual environment (`.venv`)

### Next Steps After Devcontainer Opens

1. **Log in to Azure:**
   ```bash
   az login --use-device-code
   ```

2. **Configure Terraform:**
   ```bash
   cp infra/terraform/terraform.tfvars.example infra/terraform/terraform.tfvars
   # Edit terraform.tfvars with your values (prefix, stage, location)
   ```

3. **Complete the Databricks Account Admin setup** (see section below) if you haven't already

---

<details>
<summary><strong>⚠️ CRITICAL PREREQUISITE: Databricks Account Admin Setup</strong></summary>

> **IMPORTANT: Databricks Account Admin Assignment**
>
> Before running any deployment, you must manually create a dummy Databricks workspace in your Azure subscription using an organizational email, not a personal email (see step by step guide below). This ensures your organizational user is assigned the Azure Databricks account admin role, which is required for managing all Databricks resources. The dummy workspace can be deleted after creation. Skipping this step may result in Azure assigning an internal, unchangeable admin role.

> **Note**: Required only once per Azure Subscription. This requires setting up a new user with an organizational email account (not personal accounts like Gmail, Yahoo, etc.) as Databricks blocks admin assignment to non-organization accounts.
>
1. Go to: [https://portal.azure.com](https://portal.azure.com/)
2. Create a free Microsoft Entra ID **tenant**
3. Add a **new user** (e.g. `admin@my-databricks.onmicrosoft.com`)
4. Display name: "Admin"
5. Copy the password from here to login later
6. Go in the Azure Portal to "subscriptions", choose your subscription and then go to IAM Access Control and on top add a new role assignment
7. Search in the submenu "Privileged administrator roles" for "Contributor" and "User Access Administrator" (Allow user to assign all roles - highly privileged) and assign it to the just created Entra ID user. This creates a new Microsoft Azure user, that you can use as Azure Databricks Account Admin.
8. **Log in as this new user**, be aware that the "Contributor" and "User Access Administrator" rights sometimes take a couple minutes to propagate.
9. Deploy Databricks manually from the portal (Search Databricks in the ressource search) → The new entra ID user becomes Databricks Account Admin
    - Use "Create New" Ressource group and name it something like "rg-dbx-boostrap-temp"
    - Choose **Premium tier**
    - Use the correct region and subscription
    - Select **hybrid** workspace
    - Set "Managed Resource Group name" to something like "rg-dbx-managed-temp"
10. Wait for provisioning to complete - takes about 5-10 minutes
11. Open the Databricks workspace via Azure Portal and log in

✅ Logging in here makes your created entra ID user the **Databricks Account Admin**

To verify:

- Go to or just click the following link: [https://accounts.azuredatabricks.net](https://accounts.azuredatabricks.net/)
- ✅ When you can see the tabs on the left like "Metastores", "Catalogs", etc. you are the Azure Databricks account admin.

</details>

---

4. **Run the setup script:**
   ```bash
   bash ./setup.sh
   ```

---

## Alternative: Manual Setup

If you prefer manual setup or can't use devcontainers, continue with the sections below.

## Overview

> **CRITICAL REQUIREMENT**: Python 3.10 is essential for Databricks Asset Bundles. Other versions (3.9, 3.11, 3.12+) will cause failures. See Readme for download link.

The setup process consists of two main phases:

1. **Phase 1**: Deploy Azure infrastructure (Terraform)
2. **Phase 2**: Configure Databricks Asset Bundles (DAB) and CI/CD

## Phase 1: Infrastructure Deployment

### Prerequisites
- **Python 3.10** - **CRITICAL** for Databricks Asset Bundles
- Azure CLI installed and logged in (`az login --use-device-code`)
- Terraform >= 1.4
- Databricks CLI >= 2.0

> **Python Version Warning**: The setup scripts will automatically verify Python 3.10 and create the virtual environment. If you have multiple Python versions, ensure Python 3.10 is accessible via the `python` command.

### Quick Start

**Windows:**
```batch
setup.bat
```

**Linux/Mac:**
```bash
./setup.sh
```

> **Script Permissions**: On Linux/Mac, if you encounter permission issues, make scripts executable first:
> ```bash
> chmod +x setup.sh scripts/deploy.sh scripts/teardown.sh
> ```

The setup script will:
1. Check all prerequisites
2. Install Databricks CLI if needed
3. Create Python virtual environment (.venv) for DAB
4. Deploy Azure infrastructure via Terraform
5. Extract deployment information for next steps

### What Gets Created

After Phase 1, you'll have:
- **Azure Resource Group** with all resources
- **Databricks Workspace** with VNet injection and Unity Catalog
- **Virtual Network** with proper subnet delegation
- **Storage Account** with HNS enabled for Unity Catalog
- **Unity Catalog Metastore** with external location and storage credentials
- **Pre-configured Catalog and Schema** (`ironforge.stormwind`)
- **Automated SQL Job** that creates tables and runs analysis
- **Interactive Notebooks** for both Python and SQL development
- **Premium Databricks SKU** with enterprise features

## Phase 2: DAB Setup and CI/CD

### Step 1: Generate Databricks Personal Access Token

1. Open your Databricks workspace (URL provided after Phase 1)
2. Click your profile icon (top right)
3. Select "User Settings"
4. Go to "Developer" → "Access tokens"
5. Click "Generate new token"
6. Set description: "Formyron CI/CD Token"
7. Set lifetime: 90 days (or per your security policy)
8. Click "Generate"
9. **COPY THE TOKEN** - you won't see it again!

### Step 2: Configure GitHub Secrets

Navigate to your GitHub repository:
1. Go to **Settings** → **Secrets and variables** → **Actions**
2. Click **"New repository secret"**
3. Create these two secrets:

| Secret Name | Value |
|-------------|-------|
| `DATABRICKS_HOST` | Your workspace URL (e.g., `adb-xxx.10.azuredatabricks.net`) |
| `DATABRICKS_TOKEN` | The personal access token you generated |

### Step 3: Unity Catalog Access (Automatic)

The setup configures Unity Catalog with a secure, modern approach to data access:

1. **Automatic Unity Catalog Setup**: The infrastructure automatically creates:
   - Unity Catalog Metastore backed by Azure Storage with HNS enabled
   - Storage credential using workspace managed identity (no secrets needed)
   - External location for Delta table storage
   - Catalog (`ironforge`) and schema (`stormwind`) structure
   - Test table (`arthas`) with sample data from `data/input.csv`

2. **Serverless SQL Ready**: Your setup enables:
   - ✅ **Serverless SQL compute** for cost-effective analytics
   - ✅ **Automated SQL job** that creates and populates tables
   - ✅ **Unity Catalog integration** for enterprise-grade governance
   - ✅ **Managed identity authentication** (no secrets to manage)

3. **Immediate Data Access**: Once deployed, the SQL job will:
   - Create the `arthas` table and populate it with sample data
   - Run analysis transformations automatically  
   - Create the `lichking` results table with comprehensive analytics
   
   You can then query the data using serverless SQL:
   ```sql
   -- Query sample data
   SELECT * FROM ironforge.stormwind.arthas LIMIT 10;
   
   -- View analysis results
   SELECT * FROM ironforge.stormwind.lichking;
   ```

4. **Interactive Notebooks**: Both Python and SQL notebooks are deployed for:
   - **SQL Notebook**: Ready for serverless SQL warehouse execution (also runs as automated job)
   - **Python Notebook**: Available for serverless Python compute (interactive use only)

> **🔐 Modern Authentication**: This setup uses Unity Catalog with managed identity which provides:
> - ✅ **Compatible with serverless compute and all compute types**
> - ✅ **No secrets or credentials to manage**
> - ✅ **Enterprise-grade security and governance**
> - ✅ **Automatic permission management**
> - ✅ **Built-in data lineage and discovery**

### Step 4: Test Your Setup

The setup script will guide you through testing:
1. Unity Catalog components are automatically configured
2. Validate DAB configuration  
3. Test deployment to Databricks
4. Verify CI/CD pipeline readiness
5. Query sample data using serverless SQL

### Step 5: Delete initial manual Databricks workspace
As you have now a fully running automatic setup, you can now manually delete the Azure ressource group in the Azure Portal you created in the beginning to claim Azure Databricks admin access. Two ressource groups were created in that process. You have to delete the "temporary" first and wait till deletion, before you can also delete the "managed" ressource group.

## 🔧 Manual DAB Commands

If you prefer manual setup:

```bash
# Navigate to project root
cd /path/to/formyron-free

# Activate virtual environment (MUST use Python 3.10 - created by setup script)
source .venv/bin/activate

# Verify Python 3.10 in virtual environment
python --version  # Should show Python 3.10.x

# Set environment variables
export DATABRICKS_HOST="adb-your-workspace-url.10.azuredatabricks.net"
export DATABRICKS_TOKEN="your-token"

# Navigate to DAB directory and deploy
cd databricks/bundles
databricks bundle validate
databricks bundle deploy

# Deactivate when done
deactivate
```

**Windows:**

> ⚠️ **Recommended**: Use **Devcontainer** instead of manual setup on Windows. It provides a consistent Linux environment and avoids Windows-specific issues.

If you must set up manually on Windows:
```batch
# Ensure Python 3.10 is installed and available
python --version

# Activate virtual environment
call .venv\Scripts\activate.bat

# Verify Python 3.10
python --version

# Install Databricks CLI
pip install databricks-cli

# Set environment variables
set DATABRICKS_HOST=adb-your-workspace-url.10.azuredatabricks.net
set DATABRICKS_TOKEN=your-token

# Navigate to DAB directory and deploy
cd databricks\bundles
databricks bundle validate
databricks bundle deploy

# Deactivate when done
call .venv\Scripts\deactivate.bat
```

## 🔄 CI/CD Pipeline

Once GitHub secrets are configured, the CI/CD pipeline will:

### On Pull Requests:
- ✅ Validate Terraform configuration
- ✅ Check Terraform formatting
- ✅ Validate DAB configuration

### On Main Branch Push:
- ✅ All validation checks
- 🚀 Deploy Databricks assets automatically
- 📦 Update jobs, notebooks, and resources

## 🗂️ Project Structure

```
formyron-free/
├── scripts/
│   ├── deploy.bat          # Windows deployment
│   ├── deploy.sh           # Linux/Mac deployment
│   ├── teardown.bat        # Windows teardown
│   └── teardown.sh         # Linux/Mac teardown
├── infra/terraform/        # Infrastructure as Code
│   ├── main.tf
│   ├── networking.tf
│   ├── workspace.tf
│   ├── storage.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── providers.tf
│   └── terraform.tfvars    # Your configuration
├── databricks/bundles/     # Databricks Asset Bundle
│   ├── databricks.yml     # DAB configuration
│   ├── hello.py           # Sample Python file
│   ├── notebooks/         # Notebooks
│   └── resources/         # Job definitions (YAML)
│       └── transform_job.yml  # Sample transform job definition
├── .github/workflows/      # CI/CD pipeline
│   └── ci.yml
└── setup.bat               # Main entry point
```

## 🆘 Troubleshooting

### Common Issues

**Azure Databricks Account Admin**
- If your personal account was added as Azure Databricks Admin (your entra ID account cannot see the tabs like metastore, data, etc. on the right within [https://accounts.azuredatabricks.net](https://accounts.azuredatabricks.net/)) there is a way to fix this. Cause can be that you deployed your first workspace with your personal account manually or through Terraform before deploying it manually with the entra ID user:
    - Login to the Azure portal as your personal account
    - Go to Azure Entra ID and open on the left the “Manage” tab
    - Click on “Roles and Administrators” and search for Global Administrator, click on the three dots on the right of this role to open “Description”
    - On the left side of the newly opened page you find the tab “Assignments”
    - Assign the Global Administrator Role to your entra ID account
    - Now you can login to [https://accounts.azuredatabricks.net](https://accounts.azuredatabricks.net/) with your entra ID account after propagation and can assign the Azure Databricks Account admin role to your entra ID account.
    - You can manage the Azure Databricks Account now


**Terraform Init Failed**
- Check Azure CLI login: `az account show`
- Verify terraform.tfvars is configured properly

**DAB Validation Failed**
- Check DATABRICKS_HOST and DATABRICKS_TOKEN environment variables
- Verify your personal access token is valid
- Ensure Python 3.10 is being used

**CI/CD Pipeline Fails**
- Verify GitHub secrets are set correctly
- Check that your Databricks token hasn't expired
- Review workflow logs for specific error messages

### Getting Help

1. Check the script output for specific error messages
2. Review the [Databricks Asset Bundles documentation](https://docs.databricks.com/dev-tools/bundles/index.html)
3. Verify your Azure permissions for resource creation

## 🚀 Next Steps

After successful setup:

1. **Explore your workspace** - Start building notebooks and jobs
2. **Upload data** - Use the created storage account
3. **Customize CI/CD** - Modify the workflow for your needs
4. **Scale up** - Consider our Core tier for advanced features

## 🔄 Working with Your Environment

### Recommended Development Workflow

**For Databricks Development:**
1. **Work in Databricks workspace** - Build and test notebooks interactively
2. **Export finished notebooks** - Download as `.py` files when ready
3. **Commit to repository** - Add to `databricks/bundles/notebooks/`
4. **Push to GitHub** - Triggers automatic DAB deployment via CI/CD

**For Infrastructure Changes:**
1. **Modify Terraform files** - Update `.tf` files in `infra/terraform/`
2. **Test locally** - Run `terraform plan` to validate changes
3. **Deploy manually** - Use `./scripts/deploy.sh` or `deploy.bat`

**Key Principles:**
- ✅ **Use CI/CD for DAB** - Let GitHub Actions handle Databricks deployments
- ✅ **Develop in Databricks** - Use the workspace for interactive development
- ✅ **Version control results** - Commit finished notebooks and jobs
- ✅ **Manual infrastructure** - Deploy Terraform changes when needed

### Typical Development Cycle

```bash
# 1. Develop notebook in Databricks workspace
# 2. Export notebook as .py file
# 3. Add to repository
git add databricks/bundles/notebooks/my_new_notebook.py
git add databricks/bundles/resources/my_new_job.yml  # DAB job definition

# 4. Commit and push
git commit -m "Add new data processing notebook and job"
git push origin main

# 5. GitHub Actions automatically deploys to Databricks
# 6. Check deployment status in Actions tab
```

### Avoiding Common Pitfalls

- 🚫 **Don't run DAB commands manually** - Use CI/CD for consistency
- 🚫 **Don't edit notebooks in repository** - Develop in Databricks, then export
- 🚫 **Don't commit credentials** - Always use placeholders in notebooks
- ✅ **Do use feature branches** - For complex changes requiring review

## 💡 Upgrade to Core Tier

Need more advanced features?

- 🔄 **Automated CI/CD** Deploy Terraform and DABs using GitHub Actions with Workload Identity Federation (OIDC)
- 🛡️ **Advanced Security** (Private Endpoints, NSGs, Key Vault)
- 🏗️ **Infrastructure Templates** (Multiple modules)


[Learn more about Core Tier](https://formyron.dev)

## 💸 Cost Management & Complete Teardown

**⚠️ IMPORTANT**: To avoid ongoing Azure charges, you can completely destroy all resources:

**Windows:**
```batch
scripts\teardown.bat
```

**Linux/Mac:**
```bash
./scripts/teardown.sh
```

### What Gets Destroyed:
- 🧱 **Databricks workspace** and all content (notebooks, jobs, clusters)
- 📦 **Storage account** and all data
- 🌐 **Virtual network** and subnets
- 🏗️ **Resource group** and all contained resources
- 📋 **Databricks Asset Bundle** resources
- 🔧 **Databricks-managed resource groups** (databricks-rg-*)
- ❓ **NetworkWatcherRG** (optional - script will ask for confirmation)

### Safety Features:
- 🛡️ **Multiple confirmations** required
- 📋 **Shows exact resources** to be destroyed
- ⚠️ **Clear warnings** about data loss
- 🔍 **State validation** before proceeding

### Cost Impact:
- ✅ **All Azure costs stop** immediately
- ✅ **No further charges** will occur
- 🔄 **Can redeploy** anytime with setup scripts

**💡 Tip**: Run teardown when not actively using the environment to minimize costs. You can redeploy quickly whenever needed!

---

**🎉 Happy building with Formyron Free!**
