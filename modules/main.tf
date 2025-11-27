data "vsphere_datacenter" "dc" {
  name = var.vsphere_datacenter
}

data "vsphere_datastore" "datastore" {
  name          = var.vsphere_datastore
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_compute_cluster" "cluster" {
  name          = var.vsphere_cluster
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_resource_pool" "pool" {
  count         = var.vsphere_resource_pool == "" ? 0 : 1
  name          = var.vsphere_resource_pool
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_network" "network" {
  for_each      = { for idx, net in local.networks : idx => net }
  name          = each.value.name
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_virtual_machine" "template" {
  name          = var.template_name
  datacenter_id = data.vsphere_datacenter.dc.id
}

locals {
  resource_pool_id = var.vsphere_resource_pool == "" ? data.vsphere_compute_cluster.cluster.resource_pool_id : data.vsphere_resource_pool.pool[0].id
  networks = var.vsphere_networks != null ? var.vsphere_networks : [
    {
      name         = var.vsphere_network
      adapter_type = null
      ipv4_address = null
      ipv4_netmask = null
      ipv4_gateway = null
    }
  ]
  customize_networks = [
    for net in local.networks : net
    if net.ipv4_address != null && net.ipv4_netmask != null
  ]
}

resource "vsphere_virtual_machine" "vm" {
  name             = var.vm_name
  folder           = var.folder
  resource_pool_id = local.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id

  num_cpus             = var.num_cpus
  memory               = var.memory
  guest_id             = data.vsphere_virtual_machine.template.guest_id
  scsi_type            = data.vsphere_virtual_machine.template.scsi_type
  wait_for_guest_ip_timeout  = var.wait_for_guest_ip_timeout
  wait_for_guest_net_timeout = var.wait_for_guest_net_timeout

  dynamic "network_interface" {
    for_each = local.networks
    content {
      network_id   = data.vsphere_network.network[network_interface.key].id
      adapter_type = coalesce(network_interface.value.adapter_type, data.vsphere_virtual_machine.template.network_interface_types[0])
    }
  }

  disk {
    label            = "disk0"
    size             = var.disk_gb
    thin_provisioned = var.thin_provisioned
  }

  dynamic "disk" {
    for_each = var.extra_disks
    content {
      label            = coalesce(disk.value.label, "disk${1 + disk.key}")
      size             = disk.value.size
      thin_provisioned = coalesce(disk.value.thin_provisioned, var.thin_provisioned)
      eagerly_scrub    = coalesce(disk.value.eagerly_scrub, false)
      unit_number      = coalesce(disk.value.unit_number, disk.key + 1)
    }
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id

    dynamic "customize" {
      for_each = var.guest_customization == null ? [] : [var.guest_customization]
      content {
        linux_options {
          host_name = lookup(customize.value, "host_name", var.vm_name)
          domain    = lookup(customize.value, "domain", var.domain)
        }

        dynamic "network_interface" {
          for_each = local.customize_networks
          content {
            ipv4_address = network_interface.value.ipv4_address
            ipv4_netmask = network_interface.value.ipv4_netmask
            ipv4_gateway = lookup(network_interface.value, "ipv4_gateway", null)
          }
        }

        dns_server_list = lookup(customize.value, "dns_servers", null)
        ipv4_gateway    = lookup(customize.value, "ipv4_gateway", null)
      }
    }
  }
}
