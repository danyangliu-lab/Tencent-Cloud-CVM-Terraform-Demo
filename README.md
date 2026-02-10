# Tencent Cloud CVM Demo - Terraform Project

This project uses Terraform to automate the deployment of Tencent Cloud CVM instances and related resources, supporting **batch creation** and **multi-AZ deployment**. It is ideal for customer demos and learning Tencent Cloud Infrastructure as Code (IaC) best practices.

## 📋 Features

| Feature | Description | Options |
|---------|-------------|---------|
| ✅ Batch Creation | Create multiple CVM instances at once | 1-100 instances |
| ✅ Multi-AZ | Cross-availability-zone deployment | single / round_robin / random / specified |
| ✅ VPC Network | Auto-create VPC and subnets | Custom CIDR |
| ✅ Security Group | Pre-configured port rules | SSH / HTTP / HTTPS / ICMP |
| ✅ Multi-OS | Mainstream Linux distributions | CentOS 7.9 / Ubuntu 22.04 |
| ✅ Flexible Billing | Multiple billing modes | Pay-as-you-go / Subscription |
| ✅ System Disk | Configurable disk type and size | Premium / SSD / Enhanced SSD |
| ✅ Data Disk | Optional creation with auto-attach | Encryption supported |
| ✅ Public Access | Multiple public network access methods | Instance IP / Elastic IP |
| ✅ Login Method | Multiple authentication methods | SSH Key / Password |
| ✅ Snapshot Policy | Optional scheduled backup | Custom schedule and retention |
| ✅ Cloud-Init | Custom initialization scripts | Shell / Cloud-Config |

---

## 🏗 Architecture

### Architecture Diagram

```
╔══════════════════════════════════════════════════════════════════════════════════════════╗
║                                                                                          ║
║                         Tencent Cloud Region: ap-singapore                               ║
║                                                                                          ║
║  ┌────────────────────────────────────────────────────────────────────────────────────┐  ║
║  │                              VPC: 10.0.0.0/16                                      │  ║
║  │                                                                                    │  ║
║  │  ┌────────────────────────────────────────────────────────────────────────────┐   │  ║
║  │  │                           Availability Zones                                │   │  ║
║  │  │                                                                            │   │  ║
║  │  │   ┌──────────────────┐   ┌──────────────────┐   ┌──────────────────┐      │   │  ║
║  │  │   │   ap-singapore-1 │   │   ap-singapore-2 │   │   ap-singapore-3 │      │   │  ║
║  │  │   │  ┌────────────┐  │   │  ┌────────────┐  │   │  ┌────────────┐  │      │   │  ║
║  │  │   │  │   Subnet   │  │   │  │   Subnet   │  │   │  │   Subnet   │  │      │   │  ║
║  │  │   │  │ 10.0.1.0/24│  │   │  │ 10.0.2.0/24│  │   │  │ 10.0.3.0/24│  │      │   │  ║
║  │  │   │  │ ┌────────┐ │  │   │  │ ┌────────┐ │  │   │  │ ┌────────┐ │  │      │   │  ║
║  │  │   │  │ │ CVM-1  │ │  │   │  │ │ CVM-2  │ │  │   │  │ │ CVM-3  │ │  │      │   │  ║
║  │  │   │  │ │ SYS+DAT│ │  │   │  │ │ SYS+DAT│ │  │   │  │ │ SYS+DAT│ │  │      │   │  ║
║  │  │   │  │ └────────┘ │  │   │  │ └────────┘ │  │   │  │ └────────┘ │  │      │   │  ║
║  │  │   │  └────────────┘  │   │  └────────────┘  │   │  └────────────┘  │      │   │  ║
║  │  │   └──────────────────┘   └──────────────────┘   └──────────────────┘      │   │  ║
║  │  └────────────────────────────────────────────────────────────────────────────┘   │  ║
║  └────────────────────────────────────────────────────────────────────────────────────┘  ║
║                                                                                          ║
║                                  ┌─────────────────┐                                     ║
║                                  │  Security Group  │                                     ║
║                                  │    (Shared)      │                                     ║
║                                  │  TCP:22/80/443   │                                     ║
║                                  │  ICMP:ALL        │                                     ║
║                                  └─────────────────┘                                     ║
║                                           │                                              ║
║          ┌────────────────────────────────┼────────────────────────────────┐             ║
║          ▼                                ▼                                ▼             ║
║  ┌───────────────┐                ┌───────────────┐                ┌───────────────┐    ║
║  │  Public IP /  │                │  Public IP /  │                │  Public IP /  │    ║
║  │    EIP-1      │                │    EIP-2      │                │    EIP-3      │    ║
║  └───────┬───────┘                └───────┬───────┘                └───────┬───────┘    ║
║          │                                │                                │             ║
╚══════════╪════════════════════════════════╪════════════════════════════════╪═════════════╝
           │                                │                                │
           ▼                                ▼                                ▼
    ┌─────────────────────────────────────────────────────────────────────────────┐
    │                                 Internet                                     │
    └─────────────────────────────────────────────────────────────────────────────┘
```

### Resource Dependency Diagram

```
                              ┌─────────────────────┐
                              │  terraform.tfvars   │
                              │   (Config Input)    │
                              └──────────┬──────────┘
                                         │
                                         ▼
                              ┌─────────────────────┐
                              │      main.tf        │
                              └──────────┬──────────┘
                                         │
                    ┌────────────────────┼────────────────────┐
                    ▼                    ▼                    ▼
            ┌──────────────┐   ┌──────────────┐   ┌──────────────┐
            │ Data Sources │   │    Locals    │   │  Resources   │
            │ AZs / Images │──►│ Zone Alloc.  │──►│              │
            │ Inst. Types  │   │ Subnet Map   │   │  VPC         │
            └──────────────┘   └──────────────┘   │   └─Subnet[] │
                                                  │   └─SecGroup │
                                                  │       └─CVM[]│
                                                  │       └─CBS[]│
                                                  │       └─EIP[]│
                                                  │       └─Snap │
                                                  └──────┬───────┘
                                                         │
                                                         ▼
                                              ┌─────────────────────┐
                                              │    outputs.tf       │
                                              │  (Result Output)    │
                                              └─────────────────────┘
```

### AZ Allocation Diagram (round_robin mode)

```
  6 Instances × 3 AZs = Round-Robin Allocation

  Instance    Index    Calc (i % 3)    Result
  ─────────  ──────   ─────────────   ────────────────────
  CVM-1        0        0 % 3 = 0     ──────►  ap-singapore-1
  CVM-2        1        1 % 3 = 1     ──────►  ap-singapore-2
  CVM-3        2        2 % 3 = 2     ──────►  ap-singapore-3
  CVM-4        3        3 % 3 = 0     ──────►  ap-singapore-1
  CVM-5        4        4 % 3 = 1     ──────►  ap-singapore-2
  CVM-6        5        5 % 3 = 2     ──────►  ap-singapore-3

  Final Distribution:
  ap-singapore-1: CVM-1, CVM-4  (2 instances)
  ap-singapore-2: CVM-2, CVM-5  (2 instances)
  ap-singapore-3: CVM-3, CVM-6  (2 instances)
```

---

## 📁 File Structure

```
.
├── main.tf                    # Main config - defines all cloud resources
├── variables.tf               # Variable definitions - all configurable parameters
├── outputs.tf                 # Output definitions - info displayed after execution
├── terraform.tfvars.example   # Config template - copy and fill in actual values
├── .gitignore                 # Git ignore - protects sensitive data
└── README.md                  # Documentation
```

---

## 🔧 Core Code Logic

### 1. AZ Allocation Algorithm

```hcl
locals {
  # Get all availability zones
  all_zones = data.tencentcloud_availability_zones_by_product.zones.zones[*].name
  # e.g.: ["ap-singapore-1", "ap-singapore-2", "ap-singapore-3"]
  
  # Determine effective zone list
  effective_zones = length(var.specified_availability_zones) > 0 
    ? var.specified_availability_zones  # Use user-specified list
    : local.all_zones                   # Use all available zones
  
  # Assign AZ for each instance
  instance_zones = [
    for i in range(var.instance_count) : 
    var.availability_zone_mode == "single" 
      ? local.effective_zones[0]                           # Single AZ: always use first
      : local.effective_zones[i % local.zone_count]        # Round-robin: modulo allocation
  ]
}
```

**Allocation example** (6 instances, 3 AZs, round_robin mode):

| Instance | Formula | Result |
|----------|---------|--------|
| CVM-1 | 0 % 3 = 0 | ap-singapore-1 |
| CVM-2 | 1 % 3 = 1 | ap-singapore-2 |
| CVM-3 | 2 % 3 = 2 | ap-singapore-3 |
| CVM-4 | 3 % 3 = 0 | ap-singapore-1 |
| CVM-5 | 4 % 3 = 1 | ap-singapore-2 |
| CVM-6 | 5 % 3 = 2 | ap-singapore-3 |

### 2. Dynamic Subnet Creation

```hcl
# Only create subnets for actually used AZs
resource "tencentcloud_subnet" "demo_subnet" {
  for_each          = toset(local.used_zones)
  name              = "${var.project_name}-subnet-${each.value}"
  vpc_id            = tencentcloud_vpc.demo_vpc.id
  cidr_block        = var.subnet_cidrs[local.zone_to_subnet_index[each.value]]
  availability_zone = each.value
}
```

**Logic**:
- Uses `for_each` instead of `count`, keyed by AZ name
- Only creates subnets that are actually needed, avoiding resource waste
- Each subnet is bound to its corresponding AZ

### 3. Batch Instance Creation with AZ Binding

```hcl
resource "tencentcloud_instance" "demo_cvm" {
  count             = var.instance_count
  instance_name     = "${var.project_name}-cvm-${count.index + 1}"
  
  # Use pre-computed AZ
  availability_zone = local.instance_zones[count.index]
  
  # Dynamically get instance type for the corresponding AZ
  instance_type     = data.tencentcloud_instance_types.recommended[
    local.instance_zones[count.index]
  ].instance_types.0.instance_type
  
  # Use subnet in the corresponding AZ
  subnet_id         = tencentcloud_subnet.demo_subnet[
    local.instance_zones[count.index]
  ].id
}
```

**Key points**:
- `count.index` serves as each instance's unique identifier
- AZ is retrieved via `local.instance_zones[count.index]`
- Instance type and subnet are dynamically selected based on AZ

### 4. Conditional Resource Creation

```hcl
# Data disk - only created when create_data_disk = true
resource "tencentcloud_cbs_storage" "demo_data_disk" {
  count = var.create_data_disk ? var.instance_count : 0
}

# EIP - only created when create_eip = true
resource "tencentcloud_eip" "demo_eip" {
  count = var.create_eip ? var.instance_count : 0
}

# SSH Key Pair - only created when create_key_pair = true
resource "tencentcloud_key_pair" "demo_key" {
  count = var.create_key_pair ? 1 : 0
}
```

### 5. Security Group Rules

```hcl
resource "tencentcloud_security_group_rule_set" "demo_sg_rules" {
  security_group_id = tencentcloud_security_group.demo_sg.id

  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "22"
    description = "Allow SSH"
  }
  
  ingress { ... }  # HTTP:80, HTTPS:443, ICMP, 8080-8090
  
  egress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "ALL"
    port        = "ALL"
  }
}
```

---

## 🚀 Quick Start

### 1. Prerequisites

- Install [Terraform](https://www.terraform.io/downloads.html) (>= 1.0.0)
- Tencent Cloud account with [API Keys](https://console.cloud.tencent.com/cam/capi)

### 2. Configure Variables

```bash
# Copy the example config file
cp terraform.tfvars.example terraform.tfvars

# Edit and fill in your SecretId and SecretKey
vim terraform.tfvars
```

### 3. Execution Flow

```bash
# Step 1: Initialize - download Provider plugin
terraform init

# Step 2: Preview - review resources to be created (recommended)
terraform plan

# Step 3: Apply - create resources
terraform apply

# Step 4: View outputs
terraform output quick_view

# Step 5: Destroy resources (after demo)
terraform destroy
```

### Execution Flow Diagram

```
terraform init
     │
     ▼
┌──────────────────────────────────────┐
│  Download Tencent Cloud Provider     │
│  Create .terraform directory         │
│  Generate .terraform.lock.hcl        │
└──────────────────────────────────────┘
     │
     ▼
terraform plan
     │
     ▼
┌──────────────────────────────────────┐
│  Read terraform.tfvars config        │
│  Query data sources (AZs, images)    │
│  Compute local variables             │
│  Generate execution plan             │
│  Show resources to create/modify     │
└──────────────────────────────────────┘
     │
     ▼
terraform apply
     │
     ▼
┌──────────────────────────────────────┐
│  Confirm execution (type "yes")      │
│  Call Tencent Cloud API              │
│  Wait for resource creation          │
│  Save state to terraform.tfstate     │
│  Display output information          │
└──────────────────────────────────────┘
     │
     ▼
terraform destroy
     │
     ▼
┌──────────────────────────────────────┐
│  Confirm destruction (type "yes")    │
│  Delete resources in reverse order   │
│  Clean up terraform.tfstate          │
└──────────────────────────────────────┘
```

---

## ⚙️ Configuration Guide

### Authentication

| Variable | Description | Required | Sensitive |
|----------|-------------|----------|-----------|
| `secret_id` | Tencent Cloud API SecretId | ✅ | ✅ |
| `secret_key` | Tencent Cloud API SecretKey | ✅ | ✅ |
| `region` | Region, e.g., ap-singapore | ✅ | ❌ |

### Network Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `vpc_cidr` | VPC CIDR block | `10.0.0.0/16` |
| `subnet_cidrs` | Subnet CIDR list | `["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]` |

### AZ Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `availability_zone_mode` | AZ allocation mode | `single` |
| `specified_availability_zones` | Specified AZ list | `[]` |

**AZ Mode Details**:

| Mode | Description | Use Case |
|------|-------------|----------|
| `single` | All instances in one AZ | Dev/Test, simple scenarios |
| `round_robin` | Round-robin across AZs | **Production (recommended)**, HA deployment |
| `random` | Random distribution | Distributed deployment |
| `specified` | Use specified AZs only | Precise control, compliance |

### Instance Configuration

| Variable | Description | Default | Options |
|----------|-------------|---------|---------|
| `instance_count` | Number of instances | `1` | 1-100 |
| `os_type` | Operating system | `centos` | centos, ubuntu |
| `cpu_core_count` | CPU cores | `2` | 1, 2, 4, 8, 16... |
| `memory_size` | Memory (GB) | `4` | 1, 2, 4, 8, 16... |
| `instance_charge_type` | Billing mode | `POSTPAID_BY_HOUR` | POSTPAID_BY_HOUR, PREPAID |

### Disk Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `system_disk_type` | System disk type | `CLOUD_PREMIUM` |
| `system_disk_size` | System disk size (GB) | `50` |
| `create_data_disk` | Whether to create data disk | `false` |
| `data_disk_size` | Data disk size (GB) | `100` |

**Disk Type Reference**:

| Type | Name | IOPS | Use Case |
|------|------|------|----------|
| `CLOUD_PREMIUM` | Premium Cloud Disk | Standard | Small DB, Web servers |
| `CLOUD_SSD` | SSD Cloud Disk | High | Large DB, core business |
| `CLOUD_BSSD` | General SSD | Medium-High | General workloads |
| `CLOUD_HSSD` | Enhanced SSD | Ultra-High | High-perf DB, SAP HANA |

---

## 📝 Usage Examples

### Example 1: Single CVM (Minimal Config)

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-guangzhou"

instance_count    = 1
instance_password = "YourPassword@123"
```

### Example 2: Batch Create 3 CVMs (Single AZ)

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-singapore"

instance_count         = 3
availability_zone_mode = "single"
os_type                = "centos"
cpu_core_count         = 2
memory_size            = 4
instance_password      = "YourPassword@123"
```

### Example 3: Batch + Multi-AZ Round-Robin (High Availability)

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-singapore"

instance_count         = 6
availability_zone_mode = "round_robin"
instance_password      = "YourPassword@123"
```

**Sample output**:
```
============================================
Tencent Cloud CVM Instances Created!
============================================
Instance Count: 6
Region: ap-singapore
AZ Mode: round_robin
Used AZs: ap-singapore-1, ap-singapore-2, ap-singapore-3

Instance List:
1. demo-cvm-1 | ins-xxx1 | AZ: ap-singapore-1 | Private: 10.0.1.10 | Public: 1.2.3.4
2. demo-cvm-2 | ins-xxx2 | AZ: ap-singapore-2 | Private: 10.0.2.10 | Public: 1.2.3.5
3. demo-cvm-3 | ins-xxx3 | AZ: ap-singapore-3 | Private: 10.0.3.10 | Public: 1.2.3.6
4. demo-cvm-4 | ins-xxx4 | AZ: ap-singapore-1 | Private: 10.0.1.11 | Public: 1.2.3.7
5. demo-cvm-5 | ins-xxx5 | AZ: ap-singapore-2 | Private: 10.0.2.11 | Public: 1.2.3.8
6. demo-cvm-6 | ins-xxx6 | AZ: ap-singapore-3 | Private: 10.0.3.11 | Public: 1.2.3.9
============================================

Zone Distribution Stats:
ap-singapore-1: 2 instances
ap-singapore-2: 2 instances
ap-singapore-3: 2 instances
```

### Example 4: Specified AZs

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-guangzhou"

instance_count                = 4
availability_zone_mode        = "specified"
specified_availability_zones  = ["ap-guangzhou-3", "ap-guangzhou-6"]
instance_password             = "YourPassword@123"
```

### Example 5: High-Config + Data Disk + EIP + SSH Key

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-beijing"

# 5 high-config instances with round-robin AZ
instance_count         = 5
availability_zone_mode = "round_robin"

os_type        = "ubuntu"
cpu_core_count = 4
memory_size    = 8

# SSD system disk
system_disk_type = "CLOUD_SSD"
system_disk_size = 100

# Data disk for each instance
create_data_disk  = true
data_disk_type    = "CLOUD_SSD"
data_disk_size    = 200
data_disk_encrypt = true

# Elastic IP (replaces instance public IP)
allocate_public_ip = false
create_eip         = true
eip_bandwidth      = 20

# SSH key login (more secure)
create_key_pair = true
ssh_public_key  = "ssh-rsa AAAAB3NzaC1yc2EAAA... your-email@example.com"

# Scheduled snapshots
create_snapshot_policy   = true
snapshot_repeat_weekdays = [1, 3, 5]  # Mon, Wed, Fri
snapshot_repeat_hours    = [3]        # 3:00 AM
snapshot_retention_days  = 7          # Retain for 7 days
```

### Example 6: Subscription Billing (Batch)

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-shanghai"

instance_count = 10

# Subscription billing
instance_charge_type = "PREPAID"
prepaid_period       = 1                          # 1 month
prepaid_renew_flag   = "NOTIFY_AND_AUTO_RENEW"    # Auto-renew

instance_password = "YourPassword@123"
```

---

## 🔐 Security Best Practices

### 1. Protect Sensitive Data

```bash
# Add sensitive files to .gitignore
echo "terraform.tfvars" >> .gitignore
echo "*.tfstate*" >> .gitignore
echo ".terraform/" >> .gitignore
```

### 2. Use Environment Variables

```bash
# Set environment variables (recommended)
export TF_VAR_secret_id="your-secret-id"
export TF_VAR_secret_key="your-secret-key"
export TF_VAR_instance_password="YourPassword@123"

# Terraform reads them automatically
terraform apply
```

### 3. Use Tencent Cloud CAM Sub-Account

Create a dedicated sub-account for Terraform with minimal permissions:

```
# Recommended policies
- QcloudCVMFullAccess       # CVM full access
- QcloudVPCFullAccess       # VPC full access
- QcloudCBSFullAccess       # CBS full access
```

### 4. Enable Remote State Storage

```hcl
# Add backend config in main.tf
terraform {
  backend "cos" {
    region  = "ap-guangzhou"
    bucket  = "your-terraform-state-bucket"
    prefix  = "cvm-demo"
    encrypt = true
  }
}
```

---

## 📚 Common Commands

### Basic Commands

```bash
# Format code
terraform fmt

# Validate syntax
terraform validate

# View current state
terraform show

# Refresh state (sync with cloud)
terraform refresh
```

### Output Commands

```bash
# View all outputs
terraform output

# Formatted summary
terraform output quick_view

# All public IPs
terraform output public_ips

# Instance details
terraform output instances_summary

# AZ distribution
terraform output zone_distribution_stats

# SSH commands
terraform output ssh_connection_commands
```

### Resource Management

```bash
# Create specific resource only
terraform apply -target=tencentcloud_instance.demo_cvm

# Destroy only the 3rd instance (0-indexed)
terraform destroy -target=tencentcloud_instance.demo_cvm[2]

# Import existing resource
terraform import tencentcloud_instance.demo_cvm[0] ins-xxxxxx

# Remove from state without deleting
terraform state rm tencentcloud_instance.demo_cvm[0]
```

---

## ❓ FAQ

### Q1: How to change the number of instances?

Modify `instance_count` and run `terraform apply`:
- **Increase**: New instances will be created
- **Decrease**: Extra instances will be destroyed (from the last one)

### Q2: How are instance names kept unique in batch creation?

Names are automatically indexed:
- Single instance: `demo-cvm`
- Multiple: `demo-cvm-1`, `demo-cvm-2`, `demo-cvm-3` ...

### Q3: How to destroy only some instances?

```bash
# Destroy the 3rd instance (0-indexed)
terraform destroy -target=tencentcloud_instance.demo_cvm[2]
```

### Q4: How to check available AZs in a region?

```bash
terraform plan
terraform output all_availability_zones
```

### Q5: Error "availability_zone conflicts with filter"?

This is a Provider version compatibility issue. The code already handles this. If the error persists, make sure you're using the latest code.

### Q6: How to switch the operating system?

```hcl
os_type = "ubuntu"  # or "centos"
```
> **Warning**: This will **recreate instances** and data will be lost!

### Q7: How to set custom init scripts?

```hcl
user_data = <<-EOF
#!/bin/bash
echo "Hello World"
yum install -y nginx
systemctl enable nginx
systemctl start nginx
EOF
```

---

## 🔗 Links

- [Tencent Cloud Terraform Provider Docs](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs)
- [Tencent Cloud CVM Product Docs](https://cloud.tencent.com/document/product/213)
- [Tencent Cloud Regions and AZs](https://cloud.tencent.com/document/product/213/6091)
- [Terraform Official Docs](https://www.terraform.io/docs)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices)

---

## 📄 License

MIT License

---

## 📞 Support

For any issues, please contact Tencent Cloud technical support or submit a ticket.
