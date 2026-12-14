terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

provider "azurerm" {
  features {}
}

module "resource_group" {
  source = "../../module/resource_group"

  rg = {
    dev = {
      name     = "rg-nextops-dev"
      location = var.location
    }
  }
}

module "vnet" {
  source = "../../module/vnet"

  vnet = {
    dev = {
      name                = "vnet-nextops-dev"
      location            = var.location
      resource_group_name = "rg-nextops-dev"
    }
  }

  depends_on = [module.resource_group]
}

module "subnet" {
  source = "../../module/subnet"

  subnet = {
    dev = {
      name                 = "snet-nextops-dev"
      resource_group_name  = "rg-nextops-dev"
      virtual_network_name = "vnet-nextops-dev"
      address_prefixes     = ["10.0.1.0/24"]
    }
  }

  depends_on = [module.vnet]
}

module "vm" {
  source = "../../module/VM"

  vm = {
    dev = {
      name                         = "vm-nextops-dev-01"
      resource_group_name          = "rg-nextops-dev"
      subnet_name                  = "snet-nextops-dev"
      virtual_network_name         = "vnet-nextops-dev"
      network_interface_name       = "nic-nextops-dev-01"
      network_security_group_name  = "nsg-nextops-dev-01"
      public_ip_name               = "pip-nextops-dev-01"
      admin_ssh_source_cidr        = var.admin_ssh_source_cidr
      size                         = "Standard_B1s"
      admin_username               = var.admin_username
      os_disk_name                 = "osdisk-nextops-dev-01"
      os_disk_storage_account_type = "Standard_LRS"
      source_image_publisher       = "Canonical"
      source_image_offer           = "0001-com-ubuntu-server-jammy"
      source_image_sku             = "22_04-lts-gen2"
      source_image_version         = "latest"
    }
  }

  admin_password = {
    dev = var.admin_password
  }

  depends_on = [module.resource_group, module.subnet]
}
