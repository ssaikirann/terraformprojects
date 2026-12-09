terraform {
  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.3.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.8.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-myapp-dev-0qfdjp"
    storage_account_name = "st0qfdjp"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }
}

provider "azapi" {}

provider "azurerm" {
  features {}
}