# Changelog

All notable changes to Formyron Free will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-01-18

### Added
- Complete Terraform infrastructure for Azure Databricks deployment
  - VNet injection with private/public subnets
  - Managed identity authentication (zero stored credentials)
  - Network Security Groups with enterprise security rules
  - Unity Catalog with external storage configuration
- Databricks Asset Bundles (DAB) for data pipeline deployment
  - SQL notebook for data transformations
  - Serverless SQL warehouse job configuration
  - Automated CI/CD deployment via GitHub Actions
- Development environment
  - Pre-configured Dev Container with all tools installed
  - GitHub Codespaces support
  - Cross-platform deployment scripts (Bash and Windows Batch)
- Comprehensive documentation
  - Step-by-step setup guide
  - Troubleshooting section
  - Contributing guidelines
- Sample data and working examples
  - CSV data automatically loaded to Unity Catalog
  - SQL transformations creating analytics tables

### Security
- VNet injection isolates Databricks compute in your network
- Managed identity eliminates credential storage
- TLS 1.2+ enforced on all storage communication
- Network Security Groups with least-privilege access rules

