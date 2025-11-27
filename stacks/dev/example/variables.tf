variable "vsphere_server" {
  description = "vCenter hostname or IP."
  type        = string
}

variable "vsphere_user" {
  description = "vCenter username."
  type        = string
}

variable "vsphere_password" {
  description = "vCenter password."
  type        = string
  sensitive   = true
}

variable "allow_unverified_ssl" {
  description = "Allow self-signed vCenter certificates."
  type        = bool
  default     = true
}

variable "vsphere_datacenter" {
  description = "Target datacenter name."
  type        = string
}

variable "vsphere_cluster" {
  description = "Compute cluster hosting the workload."
  type        = string
}

variable "vsphere_datastore" {
  description = "Datastore for VM disks."
  type        = string
}

variable "vsphere_resource_pool" {
  description = "Optional resource pool."
  type        = string
  default     = ""
}

variable "vsphere_network" {
  description = "Network (port group) for primary NIC."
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
  description = "Default template to clone (can be overridden per server)."
  type        = string
  default     = null
}

variable "folder" {
  description = "Default VM folder."
  type        = string
  default     = null
}

variable "num_cpus" {
  description = "Default vCPU count."
  type        = number
  default     = 2
}

variable "memory" {
  description = "Default memory in MB."
  type        = number
  default     = 4096
}

variable "disk_gb" {
  description = "Default disk size in GB."
  type        = number
  default     = 40
}

variable "thin_provisioned" {
  description = "Default disk provisioning mode."
  type        = bool
  default     = true
}

variable "extra_disks" {
  description = "Default additional disks to attach."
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
  description = "Default seconds to wait for guest IP."
  type        = number
  default     = 600
}

variable "wait_for_guest_net_timeout" {
  description = "Default seconds to wait for guest network readiness."
  type        = number
  default     = 600
}

variable "enable_guest_customization" {
  description = "Default flag for applying guest customization."
  type        = bool
  default     = false
}

variable "domain" {
  description = "Default DNS domain for guest customization."
  type        = string
  default     = "local"
}

variable "dns_servers" {
  description = "Default DNS servers."
  type        = list(string)
  default     = []
}

variable "servers" {
  description = "Map of server definitions to deploy."
  type = map(object({
    vm_name                        = string
    template_name                  = optional(string)
    folder                         = optional(string)
    vsphere_datastore_override     = optional(string)
    vsphere_resource_pool_override = optional(string)
    vsphere_networks               = optional(list(object({
      name         = string
      adapter_type = optional(string)
      ipv4_address = optional(string)
      ipv4_netmask = optional(number)
      ipv4_gateway = optional(string)
    })))
    num_cpus                       = optional(number)
    memory                         = optional(number)
    disk_gb                        = optional(number)
    thin_provisioned               = optional(bool)
    extra_disks                    = optional(list(object({
      label            = optional(string)
      size             = number
      thin_provisioned = optional(bool)
      eagerly_scrub    = optional(bool)
      unit_number      = optional(number)
    })))
    enable_guest_customization     = optional(bool)
    domain                         = optional(string)
    host_name                      = optional(string)
    ipv4_address                   = optional(string)
    ipv4_netmask                   = optional(number)
    ipv4_gateway                   = optional(string)
    dns_servers                    = optional(list(string))
    wait_for_guest_ip_timeout      = optional(number)
    wait_for_guest_net_timeout     = optional(number)
  }))
  default = {}
}
