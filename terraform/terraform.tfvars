# Azure Configuration
# IMPORTANT: Replace these placeholder values with your actual Azure details

# Get your subscription ID by running: az account show --query id -o tsv
subscription_id = "YOUR_AZURE_SUBSCRIPTION_ID_HERE"

# Resource Group Configuration
resource_group_name = "devops-rg"
location            = "eastus"

# Azure Container Registry (must be globally unique, lowercase alphanumeric only)
# Suggestion: Add your initials or random numbers to make it unique
acr_name = "devopsacr2025xyz"

# AKS Cluster Name
aks_cluster_name = "devops-aks-cluster"
