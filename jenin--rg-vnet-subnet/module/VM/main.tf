data "azurerm_resource_group" "resource_group" {
  for_each = var.vm

  name = each.value.resource_group_name
}

data "azurerm_subnet" "subnet" {
  for_each = var.vm

  name                 = each.value.subnet_name
  virtual_network_name = each.value.virtual_network_name
  resource_group_name  = each.value.resource_group_name
}

resource "azurerm_public_ip" "public_ip" {
  for_each = var.vm

  name                = each.value.public_ip_name
  location            = data.azurerm_resource_group.resource_group[each.key].location
  resource_group_name = data.azurerm_resource_group.resource_group[each.key].name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "nsg" {
  for_each = var.vm

  name                = each.value.network_security_group_name
  location            = data.azurerm_resource_group.resource_group[each.key].location
  resource_group_name = data.azurerm_resource_group.resource_group[each.key].name
}

resource "azurerm_network_security_rule" "allow_ssh" {
  for_each = var.vm

  name                        = "allow-ssh"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  source_address_prefix       = each.value.admin_ssh_source_cidr
  destination_port_range      = "22"
  destination_address_prefix  = "*"
  resource_group_name         = data.azurerm_resource_group.resource_group[each.key].name
  network_security_group_name = azurerm_network_security_group.nsg[each.key].name
}

resource "azurerm_network_interface" "nic" {
  for_each = var.vm

  name                = each.value.network_interface_name
  location            = data.azurerm_resource_group.resource_group[each.key].location
  resource_group_name = data.azurerm_resource_group.resource_group[each.key].name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.subnet[each.key].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.public_ip[each.key].id
  }
}

resource "azurerm_network_interface_security_group_association" "nsg" {
  for_each = var.vm

  network_interface_id      = azurerm_network_interface.nic[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each = var.vm

  name                            = each.value.name
  resource_group_name             = data.azurerm_resource_group.resource_group[each.key].name
  location                        = data.azurerm_resource_group.resource_group[each.key].location
  size                            = each.value.size
  admin_username                  = each.value.admin_username
  admin_password                  = var.admin_password[each.key]
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.nic[each.key].id]

  depends_on = [azurerm_network_interface_security_group_association.nsg]

  os_disk {
    name                 = each.value.os_disk_name
    caching              = "ReadWrite"
    storage_account_type = each.value.os_disk_storage_account_type
  }

  source_image_reference {
    publisher = each.value.source_image_publisher
    offer     = each.value.source_image_offer
    sku       = each.value.source_image_sku
    version   = each.value.source_image_version
  }
}