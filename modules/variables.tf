variable "vsphere_datacenter" {
  description = "Target vSphere datacenter name."
  type        = string
}

variable "vsphere_cluster" {
  description = "Compute cluster hosting the VM."
  type        = string
}

variable "vsphere_datastore" {
  description = "Datastore where VM disks will reside."
  type        = string
}

variable "vsphere_resource_pool" {
  description = "Optional resource pool (falls back to cluster root when empty)."
  type        = string
  default     = ""
}

variable "vsphere_network" {
  description = "Network (port group) to attach the primary NIC."
  type        = string
}

variable "vsphere_networks" {
  description = "Optional list of NIC definitions; when unset, a single NIC using vsphere_network is created."
  type = list(object({
    name         = string
    adapter_type = optional(string)
    ipv4_address = optional(string)
    ipv4_netmask = optional(number)
    ipv4_gateway = optional(string)
  }))
  default = null
}

variable "template_name" {
  description = "Template name to clone."
  type        = string
}

variable "domain" {
  description = "Fallback DNS domain for guest customization."
  type        = string
  default     = "local"
}

variable "vm_name" {
  description = "Name of the VM to create."
  type        = string
}

variable "folder" {
  description = "Optional VM folder path."
  type        = string
  default     = null
}

variable "num_cpus" {
  description = "vCPU count."
  type        = number
  default     = 2
}

variable "memory" {
  description = "Memory in MB."
  type        = number
  default     = 4096
}

variable "disk_gb" {
  description = "Disk size in GB."
  type        = number
  default     = 40
}

variable "thin_provisioned" {
  description = "Use thin provisioning for the primary disk."
  type        = bool
  default     = true
}

variable "extra_disks" {
  description = "Optional list of additional disks to attach."
  type = list(object({
    label            = optional(string)
    size             = number
    thin_provisioned = optional(bool)
    eagerly_scrub    = optional(bool)
    unit_number      = optional(number)
  }))
  default = []
}

variable "wait_for_guest_ip_timeout" {
  description = "Seconds to wait for guest IP discovery."
  type        = number
  default     = 600
}

variable "wait_for_guest_net_timeout" {
  description = "Seconds to wait for guest network readiness."
  type        = number
  default     = 600
}

variable "guest_customization" {
  description = "Optional map for guest customization: host_name, domain, ipv4_address, ipv4_netmask, ipv4_gateway, dns_servers."
  type        = any
  default     = null
}
