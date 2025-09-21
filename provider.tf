terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm   = { source = "hashicorp/azurerm", version = ">= 3.100.0" }
    vault     = { source = "hashicorp/vault", version = ">= 3.25.0" }
    cloudinit = { source = "hashicorp/cloudinit", version = "~> 2.0" }
  }
}

# Azure creds MUST come from env (ARM_*). Provider init happens before data sources.
provider "azurerm" {
  features {}
}

/* Vault provider (Option A: token). Uses VAULT_ADDR / VAULT_TOKEN (or vars below).
provider "vault" {
  address          = var.vault_addr != "" ? var.vault_addr : null
  token            = var.vault_token != "" ? var.vault_token : null
  skip_child_token = true
}
*/

# Option B (CI): AppRole — comment the block above and uncomment this
provider "vault" {
  address = var.vault_addr != "" ? var.vault_addr : null
  auth_login {
    path = "auth/approle/login"
    parameters = {
      role_id   = var.vault_role_id
      secret_id = var.vault_secret_id
    }
  }
  skip_child_token = true
}

