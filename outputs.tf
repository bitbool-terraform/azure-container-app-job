output "id" {
  value = resource.azurerm_container_app_job.container_app_job.id
}

output "secrets_selected" {
  value = local.secrets_selected
}

output "secrets_all" {
  value = local.secrets_all
}
