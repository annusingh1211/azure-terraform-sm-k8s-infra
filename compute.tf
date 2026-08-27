locals {
  ssh_public_key = file(pathexpand(var.ssh_public_key_path))
}

# =========================================================
# CONTROLLER PUBLIC IP
# =========================================================

resource "azurerm_public_ip" "controller" {
  name                = "${var.controller_name}-pip"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  allocation_method = "Static"
  sku               = "Standard"

  tags = var.tags
}

# =========================================================
# WORKER 1 PUBLIC IP
# =========================================================

resource "azurerm_public_ip" "worker1" {
  name                = "${var.worker1_name}-pip"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  allocation_method = "Static"
  sku               = "Standard"

  tags = var.tags
}

# =========================================================
# CONTROLLER NIC
# =========================================================

resource "azurerm_network_interface" "controller" {
  name                = "${var.controller_name}-nic"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  tags = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.this.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.controller.id
  }
}

# =========================================================
# WORKER 1 NIC
# =========================================================

resource "azurerm_network_interface" "worker1" {
  name                = "${var.worker1_name}-nic"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  tags = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.this.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.worker1.id
  }
}

# =========================================================
# CONTROLLER NSG ASSOCIATION
# =========================================================

resource "azurerm_network_interface_security_group_association" "controller" {
  network_interface_id      = azurerm_network_interface.controller.id
  network_security_group_id = azurerm_network_security_group.controller.id
}

# =========================================================
# WORKER 1 NSG ASSOCIATION
# =========================================================

resource "azurerm_network_interface_security_group_association" "worker1" {
  network_interface_id      = azurerm_network_interface.worker1.id
  network_security_group_id = azurerm_network_security_group.worker.id
}

# =========================================================
# CONTROLLER VM
# =========================================================
#
# Standard_D2als_v7
# 2 vCPU
# 4 GiB RAM
#
# No vCPU customization.
# Azure will use the full VM size.
# =========================================================

resource "azurerm_linux_virtual_machine" "controller" {
  name                = var.controller_name
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location

  size = var.vm_size

  admin_username = var.admin_username

  network_interface_ids = [
    azurerm_network_interface.controller.id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = local.ssh_public_key
  }

  os_disk {
    name                 = "${var.controller_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = var.tags

  depends_on = [
    azurerm_network_interface_security_group_association.controller
  ]
}

# =========================================================
# WORKER 1 VM
# =========================================================
#
# Standard_D2als_v7
# 2 vCPU
# 4 GiB RAM
#
# No vCPU customization.
# Azure will use the full VM size.
# =========================================================

resource "azurerm_linux_virtual_machine" "worker1" {
  name                = var.worker1_name
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location

  size = var.vm_size

  admin_username = var.admin_username

  network_interface_ids = [
    azurerm_network_interface.worker1.id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = local.ssh_public_key
  }

  os_disk {
    name                 = "${var.worker1_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = var.tags

  depends_on = [
    azurerm_linux_virtual_machine.controller,
    azurerm_network_interface_security_group_association.worker1
  ]
}