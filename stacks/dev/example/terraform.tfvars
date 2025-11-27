# vCenter connection
vsphere_server       = "vcenter.example.com"
vsphere_user         = "administrator@vsphere.local"
vsphere_password     = "REDACTED"
allow_unverified_ssl = true

# Global placement defaults
vsphere_datacenter    = "DC1"
vsphere_cluster       = "Compute"
vsphere_datastore     = "vsanDatastore"   # default datastore
vsphere_resource_pool = "Production/General"
vsphere_network       = "VM Network"      # used if vsphere_networks not provided
vsphere_networks = [                       # optional default NIC set
  {
    name         = "VM Network"
    adapter_type = null
    ipv4_address = null
    ipv4_netmask = null
    ipv4_gateway = null
  }
]
folder = "Prod/Example"    # default folder

# Global defaults for sizing/customization
template_name                = "ubuntu-22.04-template"  # can be overridden per server
num_cpus                     = 2
memory                      = 4096
disk_gb                      = 40
thin_provisioned             = true
extra_disks = []  # optional default extra disks applied to all servers
enable_guest_customization   = false
domain                       = "example.local"
dns_servers                  = []
wait_for_guest_ip_timeout    = 600
wait_for_guest_net_timeout   = 600

# Per-VM definitions
servers = {
  app01 = {
    vm_name        = "example-app01"
    template_name  = "ubuntu-22.04-template"
    folder         = "Prod/App"
    vsphere_datastore_override    = "vsanAppDatastore"
    vsphere_networks = [
      {
        name         = "VM Network"
        ipv4_address = "10.0.10.21"
        ipv4_netmask = 24
        ipv4_gateway = "10.0.10.1"
      },
      {
        name         = "Backend-Net"
        ipv4_address = "192.168.50.21"
        ipv4_netmask = 24
      }
    ]
    num_cpus      = 2
    memory        = 4096
    disk_gb       = 40
    extra_disks = [
      { label = "data1", size = 100 },
      { label = "logs1", size = 50, thin_provisioned = false }
    ]
    enable_guest_customization = true
    dns_servers   = ["10.0.0.10", "10.0.0.11"]
  }
  db01 = {
    vm_name        = "example-db01"
    template_name  = "ubuntu-22.04-template"
    folder         = "Prod/DB"
    vsphere_datastore_override = "vsanDbDatastore"
    vsphere_networks = [
      {
        name         = "VM Network"
        ipv4_address = "10.0.10.22"
        ipv4_netmask = 24
        ipv4_gateway = "10.0.10.1"
      }
    ]
    num_cpus      = 4
    memory        = 8192
    disk_gb       = 100
    extra_disks = [
      { label = "db-data", size = 200, thin_provisioned = false },
      { label = "db-logs", size = 100 }
    ]
    enable_guest_customization = true
    dns_servers   = ["10.0.0.10", "10.0.0.11"]
  }
}
