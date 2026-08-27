resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "this" {
  name                = var.vnet_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "this" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = var.subnet_address_prefixes
}

resource "azurerm_network_security_rule" "controller_nodeports" {
  name      = "Allow-Kubernetes-NodePorts"
  priority  = 300
  direction = "Inbound"
  access    = "Allow"
  protocol  = "Tcp"

  resource_group_name         = azurerm_resource_group.this.name
  network_security_group_name = azurerm_network_security_group.controller.name

  source_address_prefix = var.admin_source_cidr
  source_port_range     = "*"

  destination_address_prefix = "*"
  destination_port_range     = "30000-32767"
}