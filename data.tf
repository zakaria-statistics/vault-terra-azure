#####################################
# Vault reads (KV v2)
#####################################


# App/runtime secret (OK to read at plan/apply if you accept it in tfstate)
data "vault_kv_secret_v2" "openwebui" {
  mount = "kv"
  name  = "openwebui/admin"
}

locals {

  # OpenWebUI
  owui_email = try(data.vault_kv_secret_v2.openwebui.data["email"], null)
  owui_pass  = try(data.vault_kv_secret_v2.openwebui.data["password"], null)
}
