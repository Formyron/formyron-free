/**
* Terraform Outputs Configuration
* 
* This file defines the outputs that will be displayed after
* successful Terraform deployment. These outputs include:
* - Databricks workspace URL for accessing the workspace
* - Storage account name for reference
* 
* These outputs are useful for:
* - Configuring client applications
* - Setting up CI/CD pipelines
* - Documentation purposes
*/

output "databricks_workspace_url" {
  value       = azurerm_databricks_workspace.main.workspace_url
  description = "URL of the Databricks workspace"
}

output "databricks_workspace_name" {
  value       = azurerm_databricks_workspace.main.name
  description = "Name of the Databricks workspace"
}

output "storage_account_name" {
  value       = azurerm_storage_account.main.name
  description = "Name of the Azure Storage Account"
}

output "storage_container_name" {
  value       = azurerm_storage_container.db_input.name
  description = "Name of the storage container"
}

output "storage_account_url" {
  value       = azurerm_storage_account.main.primary_blob_endpoint
  description = "Primary blob endpoint URL of the storage account"
}

output "input_data_blob_url" {
  value       = azurerm_storage_blob.input_data.url
  description = "URL of the uploaded input data file"
}

output "resource_group_name" {
  value       = azurerm_resource_group.main.name
  description = "Name of the Azure Resource Group"
}

output "prefix" {
  value       = var.prefix
  description = "Prefix used for resource naming"
}

output "stage" {
  value       = var.stage
  description = "Stage/environment name"
}

output "sql_serverless_warehouse_id" {
  value       = databricks_sql_endpoint.serverless_sql_wh.id
  description = "ID of the Databricks SQL Serverless Warehouse"
}

output "storage_credential_name" {
  description = "Name of the Unity Catalog storage credential"
  value       = databricks_storage_credential.main.name
}

output "external_location_name" {
  description = "Name of the Unity Catalog external location"
  value       = databricks_external_location.main.name
}

