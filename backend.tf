terraform {
  backend "azurerm" {
    storage_account_name = "sttfstatewalid6580"
    container_name       = "tfstate"
    key                  = "azure-secure-baseline.tfstate"
    use_azuread_auth     = true
  }
}
