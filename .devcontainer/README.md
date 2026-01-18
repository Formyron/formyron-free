# Devcontainer Configuration for Formyron Free

This devcontainer provides a complete, pre-configured development environment for Formyron Free with all required tools and dependencies.

## What's Included

### Tools & Versions
- **Python 3.10** - Required for Databricks Asset Bundles (DAB)
- **Azure CLI** - Latest version for Azure authentication
- **Terraform 1.9.8** - Infrastructure as Code
- **Databricks CLI 0.230.0** - For DAB deployment and validation
- **Git** - Version control
- **Additional utilities**: curl, wget, unzip, vim, jq

### VS Code Extensions
The following extensions are automatically installed:
- **Python** (`ms-python.python`) - Python language support
- **Pylance** (`ms-python.vscode-pylance`) - Python language server
- **Terraform** (`hashicorp.terraform`) - Terraform language support
- **Databricks** (`databricks.databricks`) - Databricks integration
- **GitHub Pull Requests** (`GitHub.vscode-pull-request-github`) - GitHub integration

### Python Environment
- Virtual environment automatically created at `.venv`
- Python dependencies from `databricks/bundles/requirements.txt` pre-installed
- Python interpreter configured in VS Code settings

## Using the Devcontainer

### First Time Setup

1. **Install Prerequisites:**
   - [VS Code](https://code.visualstudio.com/)
   - [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
   - [Docker Desktop](https://www.docker.com/products/docker-desktop) (for local development)

2. **Open the project:**
   ```bash
   git clone https://github.com/formyron/formyron-free.git
   cd formyron-free
   code .
   ```

3. **Reopen in Container:**
   - When prompted, click "Reopen in Container"
   - OR use Command Palette: "Dev Containers: Reopen in Container"
   - First build takes ~5-10 minutes (downloads images and installs tools)

4. **After container opens:**
   - The post-create script automatically sets up your Python environment
   - All tools are ready to use
   - Terminal opens in the correct directory

### Using GitHub Codespaces

You can also use this devcontainer in GitHub Codespaces without any local setup:

1. Go to the repository on GitHub
2. Click "Code" → "Codespaces" → "Create codespace on main"
3. Wait for the environment to build (~5-10 minutes)
4. Start developing in your browser!

## Azure CLI Credentials

The devcontainer is configured to mount your local Azure CLI credentials directory:

- **Local credentials path**: `~/.azure`
- **Container path**: `/home/vscode/.azure`

This means you can:
- Log in once with `az login --use-device-code`
- Credentials persist between container rebuilds
- No need to re-authenticate every time

## Files in This Directory

- **`devcontainer.json`** - Main devcontainer configuration
- **`Dockerfile`** - Container image definition with all tools
- **`post-create.sh`** - Script that runs after container creation
- **`README.md`** - This documentation file

## Troubleshooting

### Container fails to build

**Issue**: Build errors or timeout
**Solution**:
- Check Docker Desktop is running
- Try rebuilding: Command Palette → "Dev Containers: Rebuild Container"
- Check your internet connection (downloads ~2GB on first build)

### Python virtual environment issues

**Issue**: `.venv` not found or outdated packages
**Solution**:
```bash
# Recreate virtual environment
rm -rf .venv
python3.10 -m venv .venv
source .venv/bin/activate
pip install -r databricks/bundles/requirements.txt
```

### Azure CLI not authenticated

**Issue**: `az` commands fail with authentication errors
**Solution**:
```bash
# Log in with device code (works behind corporate firewalls)
az login --use-device-code

# OR use standard login
az login
```

### Terraform or Databricks CLI not found

**Issue**: Commands not in PATH
**Solution**:
```bash
# Verify installations
python --version    # Should be Python 3.10.x
az version          # Should show Azure CLI version
terraform version   # Should be 1.9.8
databricks --version # Should be 0.230.0

# If missing, rebuild container:
# Command Palette → "Dev Containers: Rebuild Container"
```

## Customization

### Adding VS Code Extensions

Edit `devcontainer.json` and add extension IDs to the `extensions` array:

```json
"extensions": [
  "ms-python.python",
  "your-extension-id-here"
]
```

### Changing Tool Versions

Edit `Dockerfile` and update the version variables:

```dockerfile
ENV TERRAFORM_VERSION=1.9.8
ENV DATABRICKS_CLI_VERSION=0.230.0
```

Then rebuild the container.

### Adding System Packages

Edit `Dockerfile` and add packages to the `apt-get install` command:

```dockerfile
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    your-package-here \
    && rm -rf /var/lib/apt/lists/*
```

## Support

For issues specific to the devcontainer setup:
1. Check this README first
2. Review the [main SETUP_GUIDE.md](../SETUP_GUIDE.md)
3. [Create an issue](https://github.com/formyron/formyron-free/issues) on GitHub

For general Formyron Free questions, see the [main README](../README.md).
