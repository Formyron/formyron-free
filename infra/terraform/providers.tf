/**
* Provider Configuration
* 
* This file configures the necessary providers:
* - Azure RM provider for Azure resource management
* - Databricks provider for managing Databricks workspace resources
* 
* Authentication is handled through:
* - Azure CLI credentials for Azure RM
* - Azure CLI authentication for Databricks provider
* 
*/

provider "azurerm" {
  features {}
}

provider "databricks" {
  # Use Azure CLI authentication with workspace host
  host = azurerm_databricks_workspace.main.workspace_url

  # Alternative configuration for account-level operations
  azure_workspace_resource_id = azurerm_databricks_workspace.main.id
}
