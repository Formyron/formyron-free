/**
* Variable Definitions
* 
* This file defines all variables used across the Terraform configuration:
* - prefix: Used for naming resources consistently
* - stage: Deployment environment (dev, prod, etc.)
* - location: Azure region for resource deployment
* 
* All variables have default values for easy deployment.
*/

variable "prefix" {
  description = "Prefix for all resources"
  type        = string
  default     = "Formyron"
}

variable "stage" {
  description = "List of deployment stages"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region"
  type        = string
}