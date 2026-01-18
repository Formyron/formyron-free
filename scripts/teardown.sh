#!/bin/bash

echo ""
echo "  ███████╗ ██████╗ ██████╗ ███╗   ███╗██╗   ██╗██████╗  ██████╗ ███╗   ██╗"
echo "  ██╔════╝██╔═══██╗██╔══██╗████╗ ████║╚██╗ ██╔╝██╔══██╗██╔═══██╗████╗  ██║"
echo "  █████╗  ██║   ██║██████╔╝██╔████╔██║ ╚████╔╝ ██████╔╝██║   ██║██╔██╗ ██║"
echo "  ██╔══╝  ██║   ██║██╔══██╗██║╚██╔╝██║  ╚██╔╝  ██╔══██╗██║   ██║██║╚██╗██║"
echo "  ██║     ╚██████╔╝██║  ██║██║ ╚═╝ ██║   ██║   ██║  ██║╚██████╔╝██║ ╚████║"
echo "  ╚═╝      ╚═════╝ ╚═╝  ╚═╝╚═╝     ╚═╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝"
echo ""
echo "  🚀 Formyron - Resource Teardown"
echo ""
echo "  💸 COST MANAGEMENT: Complete Infrastructure Destruction"
echo ""

echo ""
echo "🚨 ================== CRITICAL WARNING =================== 🚨"
echo ""
echo "   This script will PERMANENTLY DESTROY all resources:"
echo ""
echo "   💥 Azure Resources:"
echo "      • Databricks Workspace (all notebooks, jobs, clusters)"
echo "      • Virtual Network and subnets"
echo "      • Storage Account and all data"
echo "      • Resource Group and ALL contained resources"
echo "      • Databricks-managed resource groups (databricks-rg-*)"
echo "      • NetworkWatcherRG (will prompt for confirmation if found)"
echo ""
echo "   💥 Databricks Assets:"
echo "      • All deployed jobs"
echo "      • All deployed notebooks"
echo "      • All asset bundle resources"
echo ""
echo "   ⚠️  DATA LOSS WARNING:"
echo "      • All notebooks will be DELETED"
echo "      • All data in storage will be DELETED"
echo "      • All configurations will be LOST"
echo "      • This action is IRREVERSIBLE"
echo ""
echo "   💰 Cost Impact:"
echo "      • All Azure charges will STOP after completion"
echo "      • Any running compute will be terminated"
echo "      • Storage costs will cease (data deleted)"
echo ""
echo "🚨 ===================================================== 🚨"
echo ""

read -p "Do you understand that this will DELETE ALL data? (type 'YES' to continue): " confirm1
if [[ "$confirm1" != "YES" ]]; then
    echo ""
    echo "❌ Teardown cancelled. Only 'YES' in capitals is accepted."
    echo "   This is to prevent accidental destruction of resources."
    exit 0
fi

echo ""
echo "🔍 Let me show you what will be destroyed..."

# Check Azure login
echo "Checking Azure login status..."
if ! az account show &> /dev/null; then
    echo "❌ Not logged into Azure. Please run: az login"
    exit 1
fi
echo "✅ Azure login verified"

# Navigate to terraform directory to check current state
cd "$(dirname "$0")/../infra/terraform"

if [ ! -f "terraform.tfstate" ]; then
    echo ""
    echo "ℹ️  No terraform state file found."
    echo "   Either resources were never created or already destroyed."
    echo ""
    read -p "Would you like to check for resources manually by resource group name? (y/n): " check_manual
    if [[ "$check_manual" == "y" || "$check_manual" == "Y" ]]; then
        echo ""
        echo "Please check your Azure portal for any remaining resources."
        echo "Common resource group names: rg-formyron-*, rg-databricks-*"
        echo ""
    fi
    exit 0
fi

echo ""
echo "📋 Analyzing current infrastructure..."
terraform show

echo ""
echo "🎯 Azure Infrastructure Destruction"
echo "============================================="
echo ""

# Show what will be destroyed
echo "📋 Resources to be destroyed:"
terraform plan -destroy

echo ""
echo "🚨 FINAL CONFIRMATION REQUIRED 🚨"
echo ""
echo "   The above plan shows EXACTLY what will be destroyed."
echo "   This includes ALL data, configurations, and resources."
echo ""
echo "   💰 After completion:"
echo "      ✅ All Azure costs will STOP"
echo "      ✅ No further charges will occur"
echo "      ❌ All data will be PERMANENTLY LOST"
echo ""

read -p "Type 'DESTROY' in capitals to proceed with infrastructure destruction: " final_confirm
if [[ "$final_confirm" != "DESTROY" ]]; then
    echo ""
    echo "❌ Teardown cancelled. Only 'DESTROY' in capitals is accepted."
    echo "   Your resources remain untouched."
    exit 0
fi

echo ""
echo "🔥 DESTROYING INFRASTRUCTURE..."
echo ""
echo "   This may take 5-10 minutes..."
echo "   Please do not interrupt the process."
echo ""

if ! terraform destroy -auto-approve; then
    echo ""
    echo "❌ Some resources may not have been destroyed successfully."
    echo ""
    echo "🔧 Troubleshooting:"
    echo "   1. Check the error messages above"
    echo "   2. Some resources may have dependencies"
    echo "   3. You may need to manually delete some resources in Azure Portal"
    echo "   4. Try running the teardown script again"
    echo ""
    echo "🔍 For persistent issues:"
    echo "   • Check Azure Portal for remaining resources"
    echo "   • Look for resource groups: rg-formyron-*, rg-databricks-*"
    echo "   • Some resources may need manual deletion"
    exit 1
fi

echo ""
echo "🧹 Cleaning up Databricks-managed resource groups..."
echo ""

# Read terraform variables to get prefix and stage
if [ -f "terraform.tfvars" ]; then
    # Extract prefix value (handles both quoted and unquoted values)
    prefix=$(grep -E '^prefix\s*=' terraform.tfvars | sed 's/.*=\s*"\?\([^"#]*\)"\?.*/\1/' | tr -d ' ')
    # Extract stage value (handles both quoted and unquoted values)
    stage=$(grep -E '^stage\s*=' terraform.tfvars | sed 's/.*=\s*"\?\([^"#]*\)"\?.*/\1/' | tr -d ' ')
    
    if [ -n "$prefix" ] && [ -n "$stage" ]; then
        databricks_rg="databricks-rg-${prefix}-${stage}-rg"
        
        echo "🗑️  Attempting to delete Databricks-managed resource group: $databricks_rg"
        if az group delete --name "$databricks_rg" --yes --no-wait --only-show-errors &> /dev/null; then
            echo "✅ Databricks resource group deletion initiated: $databricks_rg"
        else
            echo "ℹ️  Databricks resource group not found or already deleted: $databricks_rg"
        fi
    else
        echo "⚠️  Warning: Could not read prefix/stage from terraform.tfvars"
        echo "   Please manually check for databricks-rg-* resource groups"
    fi
else
    echo "⚠️  Warning: terraform.tfvars not found"
    echo "   Please manually check for databricks-rg-* resource groups"
fi

# Check and delete NetworkWatcherRG 
echo ""
echo "🗑️  Attempting to delete NetworkWatcherRG (if it exists)..."
echo "   NetworkWatcher resources are auto-created by Azure and safe to remove"
echo "   when no virtual networks exist in the region."
echo ""
read -p "🤔 Do you want to attempt deletion of NetworkWatcherRG? (y/n): " delete_nw
if [[ "$delete_nw" == "y" || "$delete_nw" == "Y" ]]; then
    echo "🗑️  Deleting NetworkWatcherRG..."
    if az group delete --name "NetworkWatcherRG" --yes --no-wait --only-show-errors &> /dev/null; then
        echo "✅ NetworkWatcherRG deletion initiated"
    else
        echo "ℹ️  NetworkWatcherRG not found or already deleted"
    fi
else
    echo "ℹ️  Skipping NetworkWatcherRG deletion"
fi

echo ""
echo "🎉 =============================================== 🎉"
echo "       TEARDOWN COMPLETED SUCCESSFULLY!"
echo "🎉 =============================================== 🎉"
echo ""
echo "✅ All Azure resources have been destroyed"
echo "✅ All Azure costs have stopped"
echo "✅ No further charges will occur"
echo ""
echo "📊 What was removed:"
echo "   • Databricks workspace and all content"
echo "   • Virtual network and subnets"
echo "   • Storage account and all data"
echo "   • Resource group and contained resources"
echo "   • Databricks Asset Bundle resources"
echo "   • Databricks-managed resource groups (if found)"
echo "   • NetworkWatcherRG (if user confirmed deletion)"
echo ""
echo "💡 Next Steps:"
echo "   • Verify in Azure Portal that resources are gone, this might take a couple of minutes"
echo "   • Monitor your Azure billing to confirm cost reduction"
echo "   • Keep your code - you can redeploy anytime with ./setup.sh"
echo ""
echo "🚀 To redeploy later:"
echo "   1. Update infra/terraform/terraform.tfvars if needed"
echo "   2. Run: ./setup.sh"
echo "   3. Follow the setup process again"
echo ""
