output "vm_id" {
  description = "Managed object reference ID."
  value       = vsphere_virtual_machine.vm.id
}

output "vm_moid" {
  description = "vCenter MOID for the VM."
  value       = vsphere_virtual_machine.vm.moid
}

output "vm_name" {
  description = "Deployed VM name."
  value       = vsphere_virtual_machine.vm.name
}

output "default_ip" {
  description = "First detected guest IP (requires VMware tools)."
  value       = vsphere_virtual_machine.vm.default_ip_address
}
