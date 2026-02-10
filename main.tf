# =============================================================================
# Tencent Cloud CVM Demo - Terraform Configuration
# Purpose: Create a complete cloud server environment including VPC, Subnets,
#          Security Groups, and CVM Instances
# =============================================================================

# -----------------------------------------------------------------------------
# Terraform Configuration and Provider Setup
# -----------------------------------------------------------------------------
terraform {
  required_version = ">= 1.0.0"

  required_providers {
    tencentcloud = {
      source  = "tencentcloudstack/tencentcloud"
      version = ">= 1.81.0"
    }
  }
}

# Configure Tencent Cloud Provider
provider "tencentcloud" {
  secret_id  = var.secret_id
  secret_key = var.secret_key
  region     = var.region
}

# -----------------------------------------------------------------------------
# Data Sources - Retrieve Availability Zones and Image Information
# -----------------------------------------------------------------------------

# Get availability zone list
data "tencentcloud_availability_zones_by_product" "zones" {
  product = "cvm"
}

# Local Variables - Compute availability zone allocation
locals {
  # Get all availability zone names
  all_zones = data.tencentcloud_availability_zones_by_product.zones.zones[*].name
  
  # Determine the effective availability zone list
  effective_zones = length(var.specified_availability_zones) > 0 ? var.specified_availability_zones : local.all_zones
  
  # Number of availability zones
  zone_count = length(local.effective_zones)
  
  # Assign availability zone for each instance
  instance_zones = [
    for i in range(var.instance_count) : 
    var.availability_zone_mode == "single" ? local.effective_zones[0] :
    var.availability_zone_mode == "round_robin" ? local.effective_zones[i % local.zone_count] :
    var.availability_zone_mode == "random" ? local.effective_zones[i % local.zone_count] :  # random simulated via round_robin, similar effect in practice
    var.availability_zone_mode == "specified" ? local.effective_zones[i % local.zone_count] :
    local.effective_zones[0]
  ]
  
  # Get actually used availability zones (deduplicated)
  used_zones = distinct(local.instance_zones)
  
  # Create subnet mapping for each used availability zone
  zone_to_subnet_index = { for i, zone in local.used_zones : zone => i }
}

# Get CVM image list (CentOS 7.9)
data "tencentcloud_images" "centos" {
  image_type = ["PUBLIC_IMAGE"]
  os_name    = "centos 7.9"
}

# Get CVM image list (Ubuntu 22.04)
data "tencentcloud_images" "ubuntu" {
  image_type = ["PUBLIC_IMAGE"]
  os_name    = "ubuntu 22.04"
}

# Get instance types for each availability zone
data "tencentcloud_instance_types" "recommended" {
  for_each          = toset(local.used_zones)
  cpu_core_count    = var.cpu_core_count
  memory_size       = var.memory_size
  availability_zone = each.value
}

# -----------------------------------------------------------------------------
# VPC Network Resources
# -----------------------------------------------------------------------------

# Create VPC
resource "tencentcloud_vpc" "demo_vpc" {
  name         = "${var.project_name}-vpc"
  cidr_block   = var.vpc_cidr
  is_multicast = false

  tags = var.common_tags
}

# Create a subnet for each used availability zone
resource "tencentcloud_subnet" "demo_subnet" {
  for_each          = toset(local.used_zones)
  name              = "${var.project_name}-subnet-${each.value}"
  vpc_id            = tencentcloud_vpc.demo_vpc.id
  cidr_block        = var.subnet_cidrs[local.zone_to_subnet_index[each.value]]
  availability_zone = each.value
  is_multicast      = false

  tags = merge(var.common_tags, {
    AvailabilityZone = each.value
  })
}

# -----------------------------------------------------------------------------
# Security Group Configuration
# -----------------------------------------------------------------------------

# Create Security Group
resource "tencentcloud_security_group" "demo_sg" {
  name        = "${var.project_name}-sg"
  description = "Demo security group for CVM instances"

  tags = var.common_tags
}

# Security Group Rule Set
resource "tencentcloud_security_group_rule_set" "demo_sg_rules" {
  security_group_id = tencentcloud_security_group.demo_sg.id

  # Ingress - Allow SSH access
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "22"
    description = "Allow SSH"
  }

  # Ingress - Allow HTTP access
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "80"
    description = "Allow HTTP"
  }

  # Ingress - Allow HTTPS access
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "443"
    description = "Allow HTTPS"
  }

  # Ingress - Allow ICMP (ping)
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "ICMP"
    description = "Allow ICMP ping"
  }

  # Ingress - Allow custom ports (e.g., application ports)
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "8080-8090"
    description = "Allow custom app ports"
  }

  # Egress - Allow all outbound traffic
  egress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "ALL"
    port        = "ALL"
    description = "Allow all outbound traffic"
  }
}

# -----------------------------------------------------------------------------
# SSH Key Pair (Optional)
# -----------------------------------------------------------------------------

# Create SSH Key Pair
resource "tencentcloud_key_pair" "demo_key" {
  count      = var.create_key_pair ? 1 : 0
  key_name   = "${var.project_name}-key"
  public_key = var.ssh_public_key

  tags = var.common_tags
}

# -----------------------------------------------------------------------------
# Cloud Block Storage (Data Disks beyond System Disk)
# -----------------------------------------------------------------------------

# Create data disk (optional) - one independent data disk per instance, same AZ as instance
resource "tencentcloud_cbs_storage" "demo_data_disk" {
  count             = var.create_data_disk ? var.instance_count : 0
  storage_name      = "${var.project_name}-data-disk-${count.index + 1}"
  storage_type      = var.data_disk_type
  storage_size      = var.data_disk_size
  availability_zone = local.instance_zones[count.index]
  encrypt           = var.data_disk_encrypt

  tags = merge(var.common_tags, {
    Name             = "${var.project_name}-data-disk-${count.index + 1}"
    AvailabilityZone = local.instance_zones[count.index]
  })
}

# -----------------------------------------------------------------------------
# CVM Instances (Batch Creation Supported, Multi-AZ Supported)
# -----------------------------------------------------------------------------

# Batch create CVM instances
resource "tencentcloud_instance" "demo_cvm" {
  count                      = var.instance_count
  instance_name              = var.instance_count > 1 ? "${var.project_name}-cvm-${count.index + 1}" : "${var.project_name}-cvm"
  availability_zone          = local.instance_zones[count.index]
  image_id                   = var.os_type == "centos" ? data.tencentcloud_images.centos.images.0.image_id : data.tencentcloud_images.ubuntu.images.0.image_id
  instance_type              = data.tencentcloud_instance_types.recommended[local.instance_zones[count.index]].instance_types.0.instance_type
  instance_charge_type       = var.instance_charge_type
  instance_charge_type_prepaid_period = var.instance_charge_type == "PREPAID" ? var.prepaid_period : null
  instance_charge_type_prepaid_renew_flag = var.instance_charge_type == "PREPAID" ? var.prepaid_renew_flag : null

  # Network configuration - use subnet in the corresponding AZ
  vpc_id                     = tencentcloud_vpc.demo_vpc.id
  subnet_id                  = tencentcloud_subnet.demo_subnet[local.instance_zones[count.index]].id
  allocate_public_ip         = var.allocate_public_ip
  internet_max_bandwidth_out = var.allocate_public_ip ? var.internet_max_bandwidth_out : null
  internet_charge_type       = var.allocate_public_ip ? var.internet_charge_type : null

  # Security Groups
  orderly_security_groups    = [tencentcloud_security_group.demo_sg.id]

  # System Disk Configuration
  system_disk_type           = var.system_disk_type
  system_disk_size           = var.system_disk_size

  # Login Settings
  key_ids                    = var.create_key_pair ? [tencentcloud_key_pair.demo_key[0].id] : null
  password                   = var.create_key_pair ? null : var.instance_password

  # Hostname - append index for batch creation
  hostname                   = var.instance_count > 1 ? "${var.hostname}-${count.index + 1}" : var.hostname

  # User Data (cloud-init script)
  user_data                  = var.user_data != "" ? base64encode(var.user_data) : null

  # Other Configuration
  project_id                 = var.project_id
  disable_security_service   = var.disable_security_service
  disable_monitor_service    = var.disable_monitor_service

  tags = merge(var.common_tags, {
    Name             = var.instance_count > 1 ? "${var.project_name}-cvm-${count.index + 1}" : "${var.project_name}-cvm"
    Index            = tostring(count.index + 1)
    AvailabilityZone = local.instance_zones[count.index]
  })

  lifecycle {
    ignore_changes = [
      # Ignore password changes to prevent recreation on every apply
      password,
    ]
  }
}

# Attach data disk to CVM
resource "tencentcloud_cbs_storage_attachment" "demo_attachment" {
  count       = var.create_data_disk ? var.instance_count : 0
  storage_id  = tencentcloud_cbs_storage.demo_data_disk[count.index].id
  instance_id = tencentcloud_instance.demo_cvm[count.index].id
}

# -----------------------------------------------------------------------------
# Elastic IP (Optional, alternative to instance's built-in public IP)
# -----------------------------------------------------------------------------

# Create EIP - one independent EIP per instance
resource "tencentcloud_eip" "demo_eip" {
  count                      = var.create_eip ? var.instance_count : 0
  name                       = var.instance_count > 1 ? "${var.project_name}-eip-${count.index + 1}" : "${var.project_name}-eip"
  internet_charge_type       = var.eip_internet_charge_type
  internet_max_bandwidth_out = var.eip_bandwidth

  tags = merge(var.common_tags, {
    Name = var.instance_count > 1 ? "${var.project_name}-eip-${count.index + 1}" : "${var.project_name}-eip"
  })
}

# Bind EIP to CVM
resource "tencentcloud_eip_association" "demo_eip_bindding" {
  count       = var.create_eip ? var.instance_count : 0
  eip_id      = tencentcloud_eip.demo_eip[count.index].id
  instance_id = tencentcloud_instance.demo_cvm[count.index].id
}

# -----------------------------------------------------------------------------
# Scheduled Snapshot Policy (Optional)
# -----------------------------------------------------------------------------

# Create scheduled snapshot policy
resource "tencentcloud_cbs_snapshot_policy" "demo_snapshot_policy" {
  count             = var.create_snapshot_policy ? 1 : 0
  snapshot_policy_name = "${var.project_name}-snapshot-policy"
  repeat_weekdays   = var.snapshot_repeat_weekdays
  repeat_hours      = var.snapshot_repeat_hours
  retention_days    = var.snapshot_retention_days
}

# Attach snapshot policy to all instances' system disks
resource "tencentcloud_cbs_snapshot_policy_attachment" "demo_policy_attachment" {
  count              = var.create_snapshot_policy ? var.instance_count : 0
  storage_id         = tencentcloud_instance.demo_cvm[count.index].system_disk_id
  snapshot_policy_id = tencentcloud_cbs_snapshot_policy.demo_snapshot_policy[0].id
}
