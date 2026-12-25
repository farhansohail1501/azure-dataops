terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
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
}

module "data" {
  count               = var.deploy_data ? 1 : 0
  source              = "./modules/data"
  env                 = var.env
  resource_group_name = data.azurerm_resource_group.rg.name
  location            = data.azurerm_resource_group.rg.location
  suffix              = var.suffix
}