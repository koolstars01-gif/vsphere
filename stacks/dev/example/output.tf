output "vms" {
  description = "Map of deployed VMs keyed by server name."
  value = {
    for name, mod in module.vm :
    name => {
      id         = mod.vm_id
      moid       = mod.vm_moid
      name       = mod.vm_name
      default_ip = mod.default_ip
    }
  }
}
