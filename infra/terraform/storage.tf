/**
* Storage Configuration
* 
* This file sets up Azure Storage resources:
* - Storage Account with Standard LRS replication and HNS enabled
* - Storage Container for Databricks input data
* 
* Features:
* - TLS 1.2 enforcement for security
* - Private access containers for data protection
* - Standard performance tier for cost-effectiveness
* - Hierarchical namespace enabled for Unity Catalog compatibility
* 
* The storage account name is automatically generated based on the prefix
* and stage variables, with special characters removed to meet Azure naming
* requirements.
*/

# Generate random suffix for globally unique storage account name
resource "random_string" "storage_suffix" {
  length  = 6
  special = false
  lower   = true
}

resource "azurerm_storage_account" "main" {
  name                     = lower("${var.prefix}${var.stage}${random_string.storage_suffix.result}storage")
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"

  is_hns_enabled = true

  # Allow Azure services (for Terraform/CI-CD) while still securing the storage; Container is still private
  network_rules {
    default_action = "Allow"
    bypass         = ["AzureServices", "Logging", "Metrics"]

  }

  tags = {
    Environment = var.stage
  }

  depends_on = [
    azurerm_resource_group.main
  ]
}

resource "azurerm_storage_container" "db_input" {
  name                  = lower("${var.prefix}-${var.stage}-container")
  storage_account_name  = azurerm_storage_account.main.name
  container_access_type = "private"

  depends_on = [
    azurerm_storage_account.main
  ]
}

# Upload the sample data file to the storage container
resource "azurerm_storage_blob" "input_data" {
  name                   = "source/input.csv"
  storage_account_name   = azurerm_storage_account.main.name
  storage_container_name = azurerm_storage_container.db_input.name
  type                   = "Block"
  source                 = "${path.root}/../../data/input.csv"

  depends_on = [
    azurerm_storage_account.main,
    azurerm_storage_container.db_input
  ]
}