locals {
  servers = {
    for name, cfg in var.servers :
    name => merge({
      folder                        = var.folder
      vsphere_datastore_override     = null
      vsphere_resource_pool_override = null
      vsphere_networks               = var.vsphere_networks
      template_name                 = var.template_name
      num_cpus                      = var.num_cpus
      memory                        = var.memory
      disk_gb                       = var.disk_gb
      thin_provisioned              = var.thin_provisioned
      extra_disks                   = var.extra_disks
      enable_guest_customization    = var.enable_guest_customization
      domain                        = var.domain
      dns_servers                   = var.dns_servers
      ipv4_address                  = null
      ipv4_netmask                  = null
      ipv4_gateway                  = null
      host_name                     = null
      wait_for_guest_ip_timeout     = var.wait_for_guest_ip_timeout
      wait_for_guest_net_timeout    = var.wait_for_guest_net_timeout
    }, cfg)
  }
}

module "vm" {
  for_each = local.servers
  source   = "../../../modules"

  vsphere_datacenter    = var.vsphere_datacenter
  vsphere_cluster       = var.vsphere_cluster
  vsphere_datastore     = coalesce(each.value.vsphere_datastore_override, var.vsphere_datastore)
  vsphere_resource_pool = coalesce(each.value.vsphere_resource_pool_override, var.vsphere_resource_pool)
  vsphere_network       = var.vsphere_network
  vsphere_networks      = each.value.vsphere_networks != null ? each.value.vsphere_networks : coalesce(var.vsphere_networks, [{ name = var.vsphere_network }])

  template_name = coalesce(each.value.template_name, var.template_name)
  vm_name       = each.value.vm_name
  folder        = each.value.folder

  num_cpus        = each.value.num_cpus
  memory          = each.value.memory
  disk_gb          = each.value.disk_gb
  thin_provisioned = each.value.thin_provisioned
  extra_disks      = each.value.extra_disks

  wait_for_guest_ip_timeout  = each.value.wait_for_guest_ip_timeout
  wait_for_guest_net_timeout = each.value.wait_for_guest_net_timeout

  guest_customization = each.value.enable_guest_customization ? {
    host_name    = coalesce(each.value.host_name, each.value.vm_name)
    domain       = each.value.domain
    ipv4_address = each.value.ipv4_address
    ipv4_gateway = each.value.ipv4_gateway
    ipv4_netmask = each.value.ipv4_netmask
    dns_servers  = each.value.dns_servers
  } : null
}
