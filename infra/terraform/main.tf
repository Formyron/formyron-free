/**
* Main Terraform Configuration File
* 
* This file contains the core Terraform configuration including:
* - Required provider configurations for Azure RM and Databricks
* - Backend configuration for state management
* - Resource group creation which will contain all resources
*
* The configuration uses local backend for simplicity, but in production
* you should consider using remote backends like Azure Storage Account
* for better state management and team collaboration.
*/

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    databricks = {
      source  = "databricks/databricks"
      version = ">= 1.0"
    }
  }
  backend "local" {
    path = "terraform.tfstate"
  }
}

resource "azurerm_resource_group" "main" {
  name     = "${var.prefix}-${var.stage}-rg"
  location = var.location

  tags = {
    Environment = var.stage
  }
}




