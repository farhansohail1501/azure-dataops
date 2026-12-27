terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    databricks = {
      source  = "databricks/databricks"
      version = "~> 1.0"
    }
  }
}

provider "azurerm" {
  features {}
}

provider "databricks" {
  host      = var.deploy_data ? "https://${module.data[0].workspace_url}" : null
  auth_type = "azure-cli"
}

locals {
  tags = {
    owner      = "dataops"
    env        = var.env
    managed_by = "terraform"
  }
}

data "azurerm_resource_group" "rg" {
  name = var.resource_group_name
}

module "network" {
  source = "./modules/network"

  env                 = var.env
  resource_group_name = data.azurerm_resource_group.rg.name
  location            = data.azurerm_resource_group.rg.location
  address_space       = var.address_space
  subnet_prefixes     = var.subnet_prefixes
  tags                = local.tags
}

module "data" {
  count               = var.deploy_data ? 1 : 0
  source              = "./modules/data"
  env                 = var.env
  resource_group_name = data.azurerm_resource_group.rg.name
  location            = data.azurerm_resource_group.rg.location
  suffix              = var.suffix
  tags                = local.tags
}