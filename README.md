# vSphere VM deployment with Terraform

Terraform configuration to deploy VMs from a vSphere template. The repository is split into reusable `modules` and per-environment stacks under `stacks/<env>/<workload>`.

## Layout
- `modules/` - reusable module for cloning a VM template.
- `stacks/dev/example/` - sample stack showing how to stand up one or more VMs (copy/rename as needed).

## Usage
1. Copy `stacks/dev/example` to create new environments or VM types (e.g. `stacks/prod/api`).
2. Populate `stacks/dev/example/terraform.tfvars` with your vCenter info and VM definitions. Example:
   ```hcl
   # vCenter connection
   vsphere_server       = "vcenter.example.com"
   vsphere_user         = "administrator@vsphere.local"
   vsphere_password     = "REDACTED"
   allow_unverified_ssl = true

   # Global placement defaults
   vsphere_datacenter    = "DC1"
   vsphere_cluster       = "Compute"
   vsphere_datastore     = "vsanDatastore"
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
   folder = "Prod/Example"

   # Global defaults for sizing/customization
   template_name              = "ubuntu-22.04-template"  # can be overridden per server
   num_cpus                   = 2
   memory                     = 4096
   disk_gb                    = 40
   thin_provisioned           = true
   extra_disks                = []
   enable_guest_customization = false
   domain                     = "example.local"
   dns_servers                = []
   wait_for_guest_ip_timeout  = 600
   wait_for_guest_net_timeout = 600

   # Per-VM definitions
   servers = {
     app01 = {
       vm_name                    = "example-app01"
       template_name              = "ubuntu-22.04-template"
       folder                     = "Prod/App"
       vsphere_datastore_override = "vsanAppDatastore"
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
       num_cpus                   = 2
       memory                     = 4096
       disk_gb                    = 40
       extra_disks                = [
         { label = "data1", size = 100 },
         { label = "logs1", size = 50, thin_provisioned = false }
       ]
       enable_guest_customization = true
       dns_servers                = ["10.0.0.10", "10.0.0.11"]
     }
     db01 = {
       vm_name                    = "example-db01"
       template_name              = "ubuntu-22.04-template"
       folder                     = "Prod/DB"
       vsphere_datastore_override = "vsanDbDatastore"
       vsphere_networks = [
         {
           name         = "VM Network"
           ipv4_address = "10.0.10.22"
           ipv4_netmask = 24
           ipv4_gateway = "10.0.10.1"
         }
       ]
       num_cpus                   = 4
       memory                     = 8192
       disk_gb                    = 100
       extra_disks                = [
         { label = "db-data", size = 200, thin_provisioned = false },
         { label = "db-logs", size = 100 }
       ]
       enable_guest_customization = true
       dns_servers                = ["10.0.0.10", "10.0.0.11"]
     }
   }
   ```
3. From the stack directory run:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

## Module inputs (modules/)
- Required: `vsphere_datacenter`, `vsphere_cluster`, `vsphere_datastore`, `template_name`, `vm_name`
- Optional: `vsphere_resource_pool`, `vsphere_network`, `vsphere_networks`, `folder`, `num_cpus`, `memory`, `disk_gb`, `thin_provisioned`, `extra_disks`, `wait_for_guest_ip_timeout`, `wait_for_guest_net_timeout`, `domain`, `guest_customization` (map with `host_name`, `domain`, `ipv4_address`, `ipv4_netmask`, `ipv4_gateway`, `dns_servers`)

## Notes
- The module clones from a vSphere template and optionally applies Linux guest customization. For Windows templates, add the appropriate `windows_options` in `modules/main.tf`.
- The backend is configured as local state; adjust `stacks/*/*/backend.tf` if you want remote state storage.
