# Vault auth inputs
variable "vault_addr" {
  type    = string
  default = ""
}
variable "vault_token" {
  type      = string
  default   = ""
  sensitive = true
}
variable "vault_role_id" {
  type      = string
  default   = ""
  sensitive = true
}
variable "vault_secret_id" {
  type      = string
  default   = ""
  sensitive = true
}

# Infra inputs
variable "resource_group_name" {
  type    = string
  default = "rg-terraform-lab"
}
variable "location" {
  type    = string
  default = "westeurope"
}
variable "admin_username" {
  type    = string
  default = "lab"
}
variable "admin_public_key" {
  type        = string
  description = "SSH public key contents"
  default     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIESaOlnSljbL97XekKae1afKuwU5bZcFTgs75uxZnc+w zakar@my-laptop"
}
variable "vm_size" {
  type    = string
  default = "Standard_B1s"
}
