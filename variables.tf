# =============================================================================
# Variable Definitions
# Define all configurable variables for easy customization
# =============================================================================

# -----------------------------------------------------------------------------
# Tencent Cloud Authentication
# -----------------------------------------------------------------------------

variable "secret_id" {
  description = "Tencent Cloud API SecretId"
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud API SecretKey"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "Tencent Cloud region, e.g., ap-guangzhou, ap-shanghai, ap-beijing"
  type        = string
  default     = "ap-guangzhou"
}

# -----------------------------------------------------------------------------
# Project Basic Configuration
# -----------------------------------------------------------------------------

variable "project_name" {
  description = "Project name, used as resource naming prefix"
  type        = string
  default     = "demo"
}

variable "project_id" {
  description = "Tencent Cloud project ID, 0 means default project"
  type        = number
  default     = 0
}

variable "common_tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "Demo"
    ManagedBy   = "Terraform"
    Project     = "CVM-Demo"
  }
}

# -----------------------------------------------------------------------------
# VPC Network Configuration
# -----------------------------------------------------------------------------

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidrs" {
  description = "List of subnet CIDR blocks, one subnet per availability zone. Configure multiple subnets for multi-AZ deployment"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

# -----------------------------------------------------------------------------
# Availability Zone Configuration
# -----------------------------------------------------------------------------

variable "availability_zone_mode" {
  description = "AZ allocation mode: single (single AZ), round_robin (round-robin distribution), random (random distribution), specified (use specified AZ list)"
  type        = string
  default     = "single"

  validation {
    condition     = contains(["single", "round_robin", "random", "specified"], var.availability_zone_mode)
    error_message = "availability_zone_mode must be one of: 'single', 'round_robin', 'random', or 'specified'."
  }
}

variable "specified_availability_zones" {
  description = "List of specified availability zones, only used when availability_zone_mode is 'specified'. Leave empty to use all available zones"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# CVM Instance Configuration
# -----------------------------------------------------------------------------

variable "instance_count" {
  description = "Number of CVM instances"
  type        = number
  default     = 1

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 100
    error_message = "instance_count must be between 1 and 100."
  }
}

variable "os_type" {
  description = "Operating system type: centos or ubuntu"
  type        = string
  default     = "centos"

  validation {
    condition     = contains(["centos", "ubuntu"], var.os_type)
    error_message = "os_type must be 'centos' or 'ubuntu'."
  }
}

variable "instance_family" {
  description = "Instance family, e.g., S5, SA2, S6"
  type        = string
  default     = "S5"
}

variable "cpu_core_count" {
  description = "Number of CPU cores"
  type        = number
  default     = 2
}

variable "memory_size" {
  description = "Memory size (GB)"
  type        = number
  default     = 4
}

variable "instance_charge_type" {
  description = "Instance billing mode: POSTPAID_BY_HOUR (pay-as-you-go) or PREPAID (subscription)"
  type        = string
  default     = "POSTPAID_BY_HOUR"

  validation {
    condition     = contains(["POSTPAID_BY_HOUR", "PREPAID"], var.instance_charge_type)
    error_message = "instance_charge_type must be 'POSTPAID_BY_HOUR' or 'PREPAID'."
  }
}

variable "prepaid_period" {
  description = "Subscription period (months), only effective when instance_charge_type is PREPAID"
  type        = number
  default     = 1
}

variable "prepaid_renew_flag" {
  description = "Subscription auto-renewal flag: NOTIFY_AND_AUTO_RENEW, NOTIFY_AND_MANUAL_RENEW, DISABLE_NOTIFY_AND_MANUAL_RENEW"
  type        = string
  default     = "NOTIFY_AND_MANUAL_RENEW"
}

variable "hostname" {
  description = "CVM hostname"
  type        = string
  default     = "demo-host"
}

# -----------------------------------------------------------------------------
# System Disk Configuration
# -----------------------------------------------------------------------------

variable "system_disk_type" {
  description = "System disk type: CLOUD_PREMIUM (Premium Cloud Disk), CLOUD_SSD (SSD), CLOUD_BSSD (General SSD), CLOUD_HSSD (Enhanced SSD)"
  type        = string
  default     = "CLOUD_PREMIUM"
}

variable "system_disk_size" {
  description = "System disk size (GB)"
  type        = number
  default     = 50
}

# -----------------------------------------------------------------------------
# Data Disk Configuration
# -----------------------------------------------------------------------------

variable "create_data_disk" {
  description = "Whether to create a data disk"
  type        = bool
  default     = false
}

variable "data_disk_type" {
  description = "Data disk type"
  type        = string
  default     = "CLOUD_PREMIUM"
}

variable "data_disk_size" {
  description = "Data disk size (GB)"
  type        = number
  default     = 100
}

variable "data_disk_encrypt" {
  description = "Whether to encrypt the data disk"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Network Configuration
# -----------------------------------------------------------------------------

variable "allocate_public_ip" {
  description = "Whether to allocate a public IP"
  type        = bool
  default     = true
}

variable "internet_max_bandwidth_out" {
  description = "Maximum outbound internet bandwidth (Mbps)"
  type        = number
  default     = 10
}

variable "internet_charge_type" {
  description = "Network billing mode: TRAFFIC_POSTPAID_BY_HOUR (pay-per-traffic) or BANDWIDTH_POSTPAID_BY_HOUR (pay-per-bandwidth)"
  type        = string
  default     = "TRAFFIC_POSTPAID_BY_HOUR"
}

# -----------------------------------------------------------------------------
# Elastic IP Configuration
# -----------------------------------------------------------------------------

variable "create_eip" {
  description = "Whether to create an Elastic IP (EIP). Note: if using EIP, it is recommended to set allocate_public_ip to false"
  type        = bool
  default     = false
}

variable "eip_internet_charge_type" {
  description = "EIP billing mode"
  type        = string
  default     = "TRAFFIC_POSTPAID_BY_HOUR"
}

variable "eip_bandwidth" {
  description = "EIP maximum bandwidth (Mbps)"
  type        = number
  default     = 10
}

# -----------------------------------------------------------------------------
# SSH Key Configuration
# -----------------------------------------------------------------------------

variable "create_key_pair" {
  description = "Whether to create an SSH key pair"
  type        = bool
  default     = false
}

variable "ssh_public_key" {
  description = "SSH public key content, required only when create_key_pair is true"
  type        = string
  default     = ""
}

variable "instance_password" {
  description = "Instance login password, used only when create_key_pair is false"
  type        = string
  sensitive   = true
  default     = ""
}

# -----------------------------------------------------------------------------
# Snapshot Policy Configuration
# -----------------------------------------------------------------------------

variable "create_snapshot_policy" {
  description = "Whether to create a scheduled snapshot policy"
  type        = bool
  default     = false
}

variable "snapshot_repeat_weekdays" {
  description = "Snapshot execution days (1-7 for Monday to Sunday)"
  type        = list(number)
  default     = [1, 4]  # Monday and Thursday
}

variable "snapshot_repeat_hours" {
  description = "Snapshot execution hours (0-23)"
  type        = list(number)
  default     = [2]  # 2:00 AM
}

variable "snapshot_retention_days" {
  description = "Snapshot retention days"
  type        = number
  default     = 7
}

# -----------------------------------------------------------------------------
# Security and Monitoring Configuration
# -----------------------------------------------------------------------------

variable "disable_security_service" {
  description = "Whether to disable cloud security service"
  type        = bool
  default     = false
}

variable "disable_monitor_service" {
  description = "Whether to disable cloud monitoring service"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# User Data (Cloud-Init)
# -----------------------------------------------------------------------------

variable "user_data" {
  description = "Custom initialization script (cloud-init)"
  type        = string
  default     = <<-EOF
#!/bin/bash
# Demo initialization script
echo "Hello from Tencent Cloud CVM!" > /tmp/welcome.txt

# Update system
yum update -y || apt-get update -y

# Install common tools
yum install -y vim wget curl net-tools || apt-get install -y vim wget curl net-tools

# Set timezone
timedatectl set-timezone Asia/Shanghai

echo "Initialization completed at $(date)" >> /tmp/welcome.txt
EOF
}
