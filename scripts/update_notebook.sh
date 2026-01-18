#!/bin/bash

# Unity Catalog notebook configuration
# This script updates notebook catalog names based on Terraform workspace name
# This script should be run after Terraform deployment

echo "🔧 Configuring Unity Catalog notebook settings..."

# Get infrastructure details from Terraform outputs
cd "$(dirname "$0")/../infra/terraform"

echo "📋 Retrieving workspace information..."
PREFIX=$(terraform output -raw prefix 2>/dev/null)
STAGE=$(terraform output -raw stage 2>/dev/null)
STORAGE_ACCOUNT_NAME=$(terraform output -raw storage_account_name 2>/dev/null)
CONTAINER_NAME=$(terraform output -raw storage_container_name 2>/dev/null)

if [ -z "$PREFIX" ] || [ -z "$STAGE" ]; then
    echo "❌ ERROR: Failed to get prefix/stage from Terraform outputs"
    echo "   Make sure Terraform has been applied successfully"
    exit 1
fi

# Construct the names based on terraform naming conventions
CATALOG_NAME="${PREFIX}_${STAGE}_dbw"
CONTAINER_NAME="${PREFIX}-${STAGE}-container"
STORAGE_ACCOUNT_NAME=$(echo "${PREFIX}${STAGE}storage" | tr '[:upper:]' '[:lower:]' | tr -d '-')

echo "✅ Prefix: $PREFIX"
echo "✅ Stage: $STAGE"
echo "✅ Catalog Name: $CATALOG_NAME"
echo "✅ Container Name: $CONTAINER_NAME"
echo "✅ Storage Account: $STORAGE_ACCOUNT_NAME"
echo ""

# Update the notebook file with correct names
SQL_JOB_FILE="../../databricks/bundles/notebooks/unity_catalog_sql_job.sql"

echo "📝 Updating SQL notebook with correct names..."

# Replace the old hardcoded values with the new dynamic values
# Replace catalog name (mycompany_dev_dbw -> {prefix}_{stage}_dbw)
sed -i "s/mycompany_dev_dbw/${CATALOG_NAME}/g" "$SQL_JOB_FILE"

# Replace container name (mycompany-dev-container -> {prefix}-{stage}-container)
sed -i "s/mycompany-dev-container/${CONTAINER_NAME}/g" "$SQL_JOB_FILE"

# Replace storage account name (mycompanydevstorage -> {prefix}{stage}storage)
sed -i "s/mycompanydevstorage/${STORAGE_ACCOUNT_NAME}/g" "$SQL_JOB_FILE"

echo "✅ SQL notebook updated with:"
echo "   - Catalog: $CATALOG_NAME"
echo "   - Container: $CONTAINER_NAME"
echo "   - Storage Account: $STORAGE_ACCOUNT_NAME"
echo ""
echo "✅ Unity Catalog configuration complete!"
echo ""
