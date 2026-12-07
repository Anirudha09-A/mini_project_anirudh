resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  location            = var.location
  address_space       = var.vnet_address_space
  resource_group_name = var.resource_group_name
  depends_on          = [azurerm_resource_group.rg]
}

resource "azurerm_subnet" "subnet" {
  name                 = var.subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.vnet_name
  address_prefixes     = var.subnet_address_prefixes
  depends_on           = [azurerm_virtual_network.vnet]
}

resource "azurerm_network_security_group" "nsg" {
  name                = var.nsg_name
  resource_group_name = var.resource_group_name
  location            = var.location

  dynamic "security_rule" {
    for_each = var.nsg_rules
    content {
      name                       = security_rule.key
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }
  depends_on = [azurerm_resource_group.rg]
}

resource "azurerm_subnet_network_security_group_association" "subnet_nsg" {
  subnet_id                 = azurerm_subnet.subnet.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}


resource "azurerm_public_ip" "pip" {
  name                = var.public_ip_name
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = var.public_ip_allocation_method
  sku                 = var.public_ip_sku

  depends_on = [azurerm_resource_group.rg]

}

resource "azurerm_network_interface" "nic" {
  name                = var.nic_name
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = var.nic_ip_configuration_name
    private_ip_address_allocation = var.private_ip_allocation
    subnet_id                     = azurerm_subnet.subnet.id
    public_ip_address_id          = azurerm_public_ip.pip.id
  }

  depends_on = [azurerm_resource_group.rg]
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                = var.virtual_machine_name
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size
  admin_username      = var.admin_username

  network_interface_ids           = [azurerm_network_interface.nic.id]
  disable_password_authentication = var.disable_password_authentication

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  identity {
    type = var.identity_type
  }

  os_disk {
    caching              = var.os_disk_caching
    storage_account_type = var.os_storage_account_type
  }

  source_image_reference {
    publisher = var.vm_image.publisher
    offer     = var.vm_image.offer
    sku       = var.vm_image.sku
    version   = var.vm_image.version
  }

  depends_on = [azurerm_resource_group.rg]

}
data "azurerm_client_config" "current" {}
resource "random_string" "suffix" {
  length  = var.random_suffix_length
  upper   = false
  special = false
}

resource "azurerm_storage_account" "sa" {
  name                     = "${var.storage_account_name_prefix}${random_string.suffix.result}"
  location                 = var.location
  resource_group_name      = var.resource_group_name
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_replication_type
  min_tls_version          = var.minimum_tls_version

  depends_on = [azurerm_resource_group.rg]

}

resource "azurerm_storage_container" "blob" {
  name                  = var.blob_container_name
  container_access_type = var.blob_container_access_type
  storage_account_id    = azurerm_storage_account.sa.id
}

resource "azurerm_storage_share" "files" {
  name               = var.file_share_name
  quota              = var.file_share_quota_gb
  storage_account_id = azurerm_storage_account.sa.id
}

resource "azurerm_role_assignment" "vm_storage" {
  scope                = azurerm_storage_account.sa.id
  role_definition_name = var.vm_storage_role_name
  principal_id         = azurerm_linux_virtual_machine.vm.identity[0].principal_id
}

resource "azurerm_key_vault" "kv" {
  name                       = "${var.key_vault_name_prefix}-${random_string.suffix.result}"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = var.key_vault_sku
  rbac_authorization_enabled = var.key_vault_rbac_enabled
  soft_delete_retention_days = var.key_vault_soft_delete_retention_days
  purge_protection_enabled   = var.key_vault_purge_protection_enabled

  depends_on = [azurerm_resource_group.rg]
}

resource "azurerm_role_assignment" "admin_kv" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = var.admin_kv_role_name
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "vm_kv" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = var.vm_kv_role_name
  principal_id         = azurerm_linux_virtual_machine.vm.identity[0].principal_id
}

resource "azurerm_key_vault_secret" "demo" {
  name         = var.secret_name
  value        = var.secret_value
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [azurerm_role_assignment.admin_kv]
}









