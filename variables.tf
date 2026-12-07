variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
}

variable "vnet_name" {
  description = "Virtual Network Name"
  type        = string
}

variable "vnet_address_space" {
  description = "Vnet Address Space"
  type        = list(string)
}

variable "subnet_name" {
  description = "Subnet Name"
  type        = string
}

variable "subnet_address_prefixes" {
  description = "subnet address prefixes"
  type        = list(string)
}

variable "nsg_name" {
  description = "Network Security Group Name"
  type        = string
}

variable "nsg_rules" {
  description = "Network Security Group Rules"
  type = map(object({
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
  }))
}

variable "public_ip_name" {
  description = "public IP name"
  type        = string
}

variable "public_ip_allocation_method" {
  description = "Static or Dynamic"
  type        = string
}

variable "public_ip_sku" {
  description = "Basic or Standard"
  type        = string
}

variable "nic_name" {
  description = "NIC Name"
  type        = string
}

variable "nic_ip_configuration_name" {
  description = "NIC ip configuration name"
}

variable "private_ip_allocation" {
  description = "Dynamic or Static"
  type        = string
}

variable "virtual_machine_name" {
  description = "Virtual Machine Name"
  type        = string
}

variable "vm_size" {
  description = "Size of VM"
  type        = string
}

variable "admin_username" {
  description = "Admin Username on VM"
  type        = string
}

variable "ssh_public_key_path" {
  description = "path of the ssh_public_key"
  type        = string
}

variable "disable_password_authentication" {
  description = "Disable password login"
  type        = string
}

variable "identity_type" {
  description = "Managed Identity Type : SystemAssigned, UserAssigned, or both"
  type        = string
}

variable "os_disk_caching" {
  description = "OS Disk Caching : None, ReadOnly, ReadWrite"
  type        = string
}

variable "os_storage_account_type" {
  description = "Standard_LRS, StandardSSD_LRS, Premium_LRS"
  type        = string
}

variable "vm_image" {
  description = "marketplace image for the VM"
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
}
variable "random_suffix_length" {
  description = "Length of the random suffix used for globally unique name"
  type        = number
  default     = 6
}

variable "storage_account_name_prefix" {
  description = "prefix for the storage account name(random suffix is added). Lower letter and digits only"
  type        = string
}

variable "storage_account_tier" {
  description = "Standard or Premium"
  type        = string
}

variable "storage_replication_type" {
  description = "LRS,ZRS,GRS,GZRS"
  type        = string
}

variable "minimum_tls_version" {
  description = "Minimum TLS version"
  type        = string
}

variable "blob_container_name" {
  description = "Name of blob container"
  type        = string
}

variable "blob_container_access_type" {
  description = "private, blob, container"
  type        = string
}

variable "file_share_name" {
  description = "Name of file share"
  type        = string
}

variable "file_share_quota_gb" {
  description = "File share size in GB"
  type        = number
}

variable "vm_storage_role_name" {
  description = "Role granted to the VM on the storage account"
  type        = string
}

variable "key_vault_name_prefix" {
  description = "prefix for the key vault name (random suffix is added)"
  type        = string
}

variable "key_vault_sku" {
  description = "Standard or Premium"
  type        = string
}

variable "key_vault_rbac_enabled" {
  description = "Use rbac instead of access policy"
  type        = bool
}

variable "key_vault_soft_delete_retention_days" {
  description = "soft delete retention days 7 to 90"
  type        = number
}

variable "key_vault_purge_protection_enabled" {
  description = "Prevent permenant delete during retention period"
  type        = bool
}

variable "key_vault_purge_on_destroy" {
  description = "purge the vault on terraform destroy"
  type        = bool
}

variable "admin_kv_role_name" {
  description = "role for the person running terraform on the key vault"
  type        = string
}

variable "vm_kv_role_name" {
  description = "role for the vm identity on the key vault"
  type        = string
}

variable "secret_name" {
  description = "Name of demo secret"
  type        = string
}

variable "secret_value" {
  description = "value of demo secret"
  type        = string
  sensitive   = true
}