/**
* Databricks Workspace Configuration
* 
* This file creates the Databricks workspace with:
* - Premium SKU for advanced features
* - VNet injection for network security
* - Custom naming based on prefix and stage
* - Access connector for Unity Catalog managed identity
* 
* The workspace is configured to use the previously created:
* - Virtual Network
* - Public Subnet (for driver nodes)
* - Private Subnet (for worker nodes)
* 
* This setup provides a secure and scalable environment for
* running Databricks workloads with network isolation.
*/

# Access Connector for Unity Catalog managed identity
resource "azurerm_databricks_access_connector" "main" {
  name                = "${var.prefix}-${var.stage}-access-connector"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = var.stage
  }

  depends_on = [
    azurerm_resource_group.main
  ]
}

# Grant access connector permissions to storage account
resource "azurerm_role_assignment" "connector_storage_blob_data_contributor" {
  scope                = azurerm_storage_account.main.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_databricks_access_connector.main.identity.0.principal_id

  depends_on = [
    azurerm_databricks_access_connector.main,
    azurerm_storage_account.main
  ]
}

resource "azurerm_databricks_workspace" "main" {
  name                      = "${var.prefix}-${var.stage}-dbw"
  resource_group_name       = azurerm_resource_group.main.name
  location                  = azurerm_resource_group.main.location
  sku                       = "premium"
  managed_resource_group_id = null

  custom_parameters {
    virtual_network_id                                   = azurerm_virtual_network.main.id
    public_subnet_name                                   = azurerm_subnet.public.name
    private_subnet_name                                  = azurerm_subnet.private.name
    public_subnet_network_security_group_association_id  = azurerm_subnet_network_security_group_association.public.id
    private_subnet_network_security_group_association_id = azurerm_subnet_network_security_group_association.private.id
  }

  tags = {
    Environment = var.stage
  }

  depends_on = [
    azurerm_virtual_network.main,
    azurerm_subnet.public,
    azurerm_subnet.private,
    azurerm_subnet_network_security_group_association.public,
    azurerm_subnet_network_security_group_association.private
  ]
}

# Storage credential using the access connector's managed identity
resource "databricks_storage_credential" "main" {
  name = "${var.prefix}-${var.stage}-storage-credential"

  azure_managed_identity {
    access_connector_id = azurerm_databricks_access_connector.main.id
  }

  comment = "Storage credential for ${var.prefix} ${var.stage} environment using access connector managed identity"

  depends_on = [
    azurerm_databricks_access_connector.main,
    azurerm_role_assignment.connector_storage_blob_data_contributor
  ]
}

# External location for the storage container
resource "databricks_external_location" "main" {
  name = "${var.prefix}-${var.stage}-external-location"
  url  = "abfss://${azurerm_storage_container.db_input.name}@${azurerm_storage_account.main.name}.dfs.core.windows.net/"

  credential_name = databricks_storage_credential.main.id
  comment         = "External location for ${var.prefix} ${var.stage} data storage"
  force_destroy   = true

  depends_on = [
    databricks_storage_credential.main,
    azurerm_storage_container.db_input
  ]
}