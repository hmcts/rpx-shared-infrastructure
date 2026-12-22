module "key_vault" {
  source                               = "git@github.com:hmcts/cnp-module-key-vault?ref=master"
  grant_preview_jenkins_access         = var.env == "aat"
  name                                 = "${var.product}-${var.env}"
  product                              = var.product
  env                                  = var.env
  tenant_id                            = var.tenant_id
  object_id                            = var.jenkins_AAD_objectId
  jenkins_object_id                    = data.azurerm_user_assigned_identity.jenkins.principal_id
  resource_group_name                  = azurerm_resource_group.rg.name
  product_group_object_id              = "7a7c6518-2381-408b-940c-7b9bd0256d9a" # dcd_group_expertui_v2
  common_tags                          = local.tags
  create_managed_identity              = true
  additional_managed_identities_access = var.additional_managed_identities_access
}

data "azurerm_user_assigned_identity" "jenkins" {
  name                = "jenkins-${var.env}-mi"
  resource_group_name = "managed-identities-${var.env}-rg"
}

output "vaultName" {
  value = module.key_vault.key_vault_name
}

# DTSPO-37406: EXUI Demo checks run on Preview workers (jenkins-preview-mi) and need to read named secrets
resource "azurerm_key_vault_access_policy" "jenkins_preview_mi_demo" {
  count        = var.env == "demo" ? 1 : 0
  key_vault_id = module.key_vault.key_vault_id
  object_id    = "a289f989-29fd-46c0-a590-d4bb2be50d39" # jenkins-preview-mi
  tenant_id    = var.tenant_id

  secret_permissions = ["Get"]
}
