output "resource_group_name" {
  value = module.resource_group.name
}

output "aks_cluster_name" {
  value = module.aks.cluster_name
}

output "storage_account_name" {
  value = module.storage.storage_account_name
}

output "vnet_id" {
  value = module.networking.vnet_id
}
