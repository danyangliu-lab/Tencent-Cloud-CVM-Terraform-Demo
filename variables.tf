# =============================================================================
# 变量定义文件
# 定义所有可配置的变量，方便客户根据需求调整
# =============================================================================

# -----------------------------------------------------------------------------
# 腾讯云认证信息
# -----------------------------------------------------------------------------

variable "secret_id" {
  description = "腾讯云 API 密钥 SecretId"
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "腾讯云 API 密钥 SecretKey"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "腾讯云地域，如 ap-guangzhou, ap-shanghai, ap-beijing 等"
  type        = string
  default     = "ap-guangzhou"
}

# -----------------------------------------------------------------------------
# 项目基础配置
# -----------------------------------------------------------------------------

variable "project_name" {
  description = "项目名称，用于资源命名前缀"
  type        = string
  default     = "demo"
}

variable "project_id" {
  description = "腾讯云项目 ID，0 表示默认项目"
  type        = number
  default     = 0
}

variable "common_tags" {
  description = "通用标签，应用于所有资源"
  type        = map(string)
  default = {
    Environment = "Demo"
    ManagedBy   = "Terraform"
    Project     = "CVM-Demo"
  }
}

# -----------------------------------------------------------------------------
# VPC 网络配置
# -----------------------------------------------------------------------------

variable "vpc_cidr" {
  description = "VPC 网段"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidrs" {
  description = "子网网段列表，每个可用区一个子网。如果使用多可用区，需要配置多个子网"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

# -----------------------------------------------------------------------------
# 可用区配置
# -----------------------------------------------------------------------------

variable "availability_zone_mode" {
  description = "可用区分配模式: single(单可用区), round_robin(轮询分布), random(随机分布), specified(指定可用区)"
  type        = string
  default     = "single"

  validation {
    condition     = contains(["single", "round_robin", "random", "specified"], var.availability_zone_mode)
    error_message = "availability_zone_mode 必须是 'single', 'round_robin', 'random' 或 'specified'."
  }
}

variable "specified_availability_zones" {
  description = "指定的可用区列表，仅当 availability_zone_mode 为 'specified' 时使用。留空则使用所有可用区"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# CVM 实例配置
# -----------------------------------------------------------------------------

variable "instance_count" {
  description = "CVM 实例数量"
  type        = number
  default     = 1

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 100
    error_message = "instance_count 必须在 1-100 之间."
  }
}

variable "os_type" {
  description = "操作系统类型: centos 或 ubuntu"
  type        = string
  default     = "centos"

  validation {
    condition     = contains(["centos", "ubuntu"], var.os_type)
    error_message = "os_type 必须是 'centos' 或 'ubuntu'."
  }
}

variable "instance_family" {
  description = "实例规格族，如 S5, SA2, S6 等"
  type        = string
  default     = "S5"
}

variable "cpu_core_count" {
  description = "CPU 核心数"
  type        = number
  default     = 2
}

variable "memory_size" {
  description = "内存大小 (GB)"
  type        = number
  default     = 4
}

variable "instance_charge_type" {
  description = "实例计费模式: POSTPAID_BY_HOUR(按量计费) 或 PREPAID(包年包月)"
  type        = string
  default     = "POSTPAID_BY_HOUR"

  validation {
    condition     = contains(["POSTPAID_BY_HOUR", "PREPAID"], var.instance_charge_type)
    error_message = "instance_charge_type 必须是 'POSTPAID_BY_HOUR' 或 'PREPAID'."
  }
}

variable "prepaid_period" {
  description = "包年包月时长 (月)，仅当 instance_charge_type 为 PREPAID 时有效"
  type        = number
  default     = 1
}

variable "prepaid_renew_flag" {
  description = "包年包月自动续费标识: NOTIFY_AND_AUTO_RENEW, NOTIFY_AND_MANUAL_RENEW, DISABLE_NOTIFY_AND_MANUAL_RENEW"
  type        = string
  default     = "NOTIFY_AND_MANUAL_RENEW"
}

variable "hostname" {
  description = "CVM 主机名"
  type        = string
  default     = "demo-host"
}

# -----------------------------------------------------------------------------
# 系统盘配置
# -----------------------------------------------------------------------------

variable "system_disk_type" {
  description = "系统盘类型: CLOUD_PREMIUM(高性能云硬盘), CLOUD_SSD(SSD云硬盘), CLOUD_BSSD(通用型SSD), CLOUD_HSSD(增强型SSD)"
  type        = string
  default     = "CLOUD_PREMIUM"
}

variable "system_disk_size" {
  description = "系统盘大小 (GB)"
  type        = number
  default     = 50
}

# -----------------------------------------------------------------------------
# 数据盘配置
# -----------------------------------------------------------------------------

variable "create_data_disk" {
  description = "是否创建数据盘"
  type        = bool
  default     = false
}

variable "data_disk_type" {
  description = "数据盘类型"
  type        = string
  default     = "CLOUD_PREMIUM"
}

variable "data_disk_size" {
  description = "数据盘大小 (GB)"
  type        = number
  default     = 100
}

variable "data_disk_encrypt" {
  description = "数据盘是否加密"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# 网络配置
# -----------------------------------------------------------------------------

variable "allocate_public_ip" {
  description = "是否分配公网 IP"
  type        = bool
  default     = true
}

variable "internet_max_bandwidth_out" {
  description = "公网出带宽上限 (Mbps)"
  type        = number
  default     = 10
}

variable "internet_charge_type" {
  description = "网络计费模式: TRAFFIC_POSTPAID_BY_HOUR(流量后付费) 或 BANDWIDTH_POSTPAID_BY_HOUR(带宽后付费)"
  type        = string
  default     = "TRAFFIC_POSTPAID_BY_HOUR"
}

# -----------------------------------------------------------------------------
# 弹性公网 IP 配置
# -----------------------------------------------------------------------------

variable "create_eip" {
  description = "是否创建弹性公网 IP (EIP)。注意: 如果启用 EIP，建议将 allocate_public_ip 设为 false"
  type        = bool
  default     = false
}

variable "eip_internet_charge_type" {
  description = "EIP 计费模式"
  type        = string
  default     = "TRAFFIC_POSTPAID_BY_HOUR"
}

variable "eip_bandwidth" {
  description = "EIP 带宽上限 (Mbps)"
  type        = number
  default     = 10
}

# -----------------------------------------------------------------------------
# SSH 密钥配置
# -----------------------------------------------------------------------------

variable "create_key_pair" {
  description = "是否创建 SSH 密钥对"
  type        = bool
  default     = false
}

variable "ssh_public_key" {
  description = "SSH 公钥内容，仅当 create_key_pair 为 true 时需要"
  type        = string
  default     = ""
}

variable "instance_password" {
  description = "实例登录密码，仅当 create_key_pair 为 false 时使用"
  type        = string
  sensitive   = true
  default     = ""
}

# -----------------------------------------------------------------------------
# 快照策略配置
# -----------------------------------------------------------------------------

variable "create_snapshot_policy" {
  description = "是否创建定时快照策略"
  type        = bool
  default     = false
}

variable "snapshot_repeat_weekdays" {
  description = "快照执行日期 (1-7 代表周一到周日)"
  type        = list(number)
  default     = [1, 4]  # 周一和周四
}

variable "snapshot_repeat_hours" {
  description = "快照执行时间点 (0-23)"
  type        = list(number)
  default     = [2]  # 凌晨2点
}

variable "snapshot_retention_days" {
  description = "快照保留天数"
  type        = number
  default     = 7
}

# -----------------------------------------------------------------------------
# 安全与监控配置
# -----------------------------------------------------------------------------

variable "disable_security_service" {
  description = "是否禁用云安全服务"
  type        = bool
  default     = false
}

variable "disable_monitor_service" {
  description = "是否禁用云监控服务"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# 用户数据 (Cloud-Init)
# -----------------------------------------------------------------------------

variable "user_data" {
  description = "用户自定义初始化脚本 (cloud-init)"
  type        = string
  default     = <<-EOF
#!/bin/bash
# 演示用初始化脚本
echo "Hello from Tencent Cloud CVM!" > /tmp/welcome.txt

# 更新系统
yum update -y || apt-get update -y

# 安装常用工具
yum install -y vim wget curl net-tools || apt-get install -y vim wget curl net-tools

# 设置时区
timedatectl set-timezone Asia/Shanghai

echo "Initialization completed at $(date)" >> /tmp/welcome.txt
EOF
}
