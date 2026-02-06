# =============================================================================
# 腾讯云 CVM 演示 Terraform 配置
# 功能: 创建完整的云服务器环境，包括 VPC、子网、安全组和 CVM 实例
# =============================================================================

# -----------------------------------------------------------------------------
# Terraform 配置和 Provider 设置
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

# 配置腾讯云 Provider
provider "tencentcloud" {
  secret_id  = var.secret_id
  secret_key = var.secret_key
  region     = var.region
}

# -----------------------------------------------------------------------------
# 数据源 - 获取可用区和镜像信息
# -----------------------------------------------------------------------------

# 获取可用区列表
data "tencentcloud_availability_zones_by_product" "zones" {
  product = "cvm"
}

# 本地变量 - 计算可用区分配
locals {
  # 获取所有可用区名称
  all_zones = data.tencentcloud_availability_zones_by_product.zones.zones[*].name
  
  # 确定使用的可用区列表
  effective_zones = length(var.specified_availability_zones) > 0 ? var.specified_availability_zones : local.all_zones
  
  # 可用区数量
  zone_count = length(local.effective_zones)
  
  # 为每个实例分配可用区
  instance_zones = [
    for i in range(var.instance_count) : 
    var.availability_zone_mode == "single" ? local.effective_zones[0] :
    var.availability_zone_mode == "round_robin" ? local.effective_zones[i % local.zone_count] :
    var.availability_zone_mode == "random" ? local.effective_zones[i % local.zone_count] :  # random 用轮询模拟，实际部署时效果类似
    var.availability_zone_mode == "specified" ? local.effective_zones[i % local.zone_count] :
    local.effective_zones[0]
  ]
  
  # 获取实际使用的可用区（去重）
  used_zones = distinct(local.instance_zones)
  
  # 为每个使用的可用区创建子网映射
  zone_to_subnet_index = { for i, zone in local.used_zones : zone => i }
}

# 获取 CVM 镜像列表 (CentOS 7.9)
data "tencentcloud_images" "centos" {
  image_type = ["PUBLIC_IMAGE"]
  os_name    = "centos 7.9"
}

# 获取 CVM 镜像列表 (Ubuntu 22.04)
data "tencentcloud_images" "ubuntu" {
  image_type = ["PUBLIC_IMAGE"]
  os_name    = "ubuntu 22.04"
}

# 为每个可用区获取实例规格
data "tencentcloud_instance_types" "recommended" {
  for_each          = toset(local.used_zones)
  cpu_core_count    = var.cpu_core_count
  memory_size       = var.memory_size
  availability_zone = each.value
}

# -----------------------------------------------------------------------------
# VPC 网络资源
# -----------------------------------------------------------------------------

# 创建 VPC
resource "tencentcloud_vpc" "demo_vpc" {
  name         = "${var.project_name}-vpc"
  cidr_block   = var.vpc_cidr
  is_multicast = false

  tags = var.common_tags
}

# 为每个使用的可用区创建子网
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
# 安全组配置
# -----------------------------------------------------------------------------

# 创建安全组
resource "tencentcloud_security_group" "demo_sg" {
  name        = "${var.project_name}-sg"
  description = "Demo security group for CVM instances"

  tags = var.common_tags
}

# 安全组规则集
resource "tencentcloud_security_group_rule_set" "demo_sg_rules" {
  security_group_id = tencentcloud_security_group.demo_sg.id

  # 入站规则 - 允许 SSH 访问
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "22"
    description = "Allow SSH"
  }

  # 入站规则 - 允许 HTTP 访问
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "80"
    description = "Allow HTTP"
  }

  # 入站规则 - 允许 HTTPS 访问
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "443"
    description = "Allow HTTPS"
  }

  # 入站规则 - 允许 ICMP (ping)
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "ICMP"
    description = "Allow ICMP ping"
  }

  # 入站规则 - 允许自定义端口 (如应用端口)
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "8080-8090"
    description = "Allow custom app ports"
  }

  # 出站规则 - 允许所有出站流量
  egress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "ALL"
    port        = "ALL"
    description = "Allow all outbound traffic"
  }
}

# -----------------------------------------------------------------------------
# SSH 密钥对 (可选)
# -----------------------------------------------------------------------------

# 创建 SSH 密钥对
resource "tencentcloud_key_pair" "demo_key" {
  count      = var.create_key_pair ? 1 : 0
  key_name   = "${var.project_name}-key"
  public_key = var.ssh_public_key

  tags = var.common_tags
}

# -----------------------------------------------------------------------------
# 云硬盘 (系统盘之外的数据盘)
# -----------------------------------------------------------------------------

# 创建数据盘 (可选) - 为每个实例创建独立数据盘，与实例同可用区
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
# CVM 实例 (支持批量创建，支持多可用区)
# -----------------------------------------------------------------------------

# 批量创建 CVM 实例
resource "tencentcloud_instance" "demo_cvm" {
  count                      = var.instance_count
  instance_name              = var.instance_count > 1 ? "${var.project_name}-cvm-${count.index + 1}" : "${var.project_name}-cvm"
  availability_zone          = local.instance_zones[count.index]
  image_id                   = var.os_type == "centos" ? data.tencentcloud_images.centos.images.0.image_id : data.tencentcloud_images.ubuntu.images.0.image_id
  instance_type              = data.tencentcloud_instance_types.recommended[local.instance_zones[count.index]].instance_types.0.instance_type
  instance_charge_type       = var.instance_charge_type
  instance_charge_type_prepaid_period = var.instance_charge_type == "PREPAID" ? var.prepaid_period : null
  instance_charge_type_prepaid_renew_flag = var.instance_charge_type == "PREPAID" ? var.prepaid_renew_flag : null

  # 网络配置 - 使用对应可用区的子网
  vpc_id                     = tencentcloud_vpc.demo_vpc.id
  subnet_id                  = tencentcloud_subnet.demo_subnet[local.instance_zones[count.index]].id
  allocate_public_ip         = var.allocate_public_ip
  internet_max_bandwidth_out = var.allocate_public_ip ? var.internet_max_bandwidth_out : null
  internet_charge_type       = var.allocate_public_ip ? var.internet_charge_type : null

  # 安全组
  orderly_security_groups    = [tencentcloud_security_group.demo_sg.id]

  # 系统盘配置
  system_disk_type           = var.system_disk_type
  system_disk_size           = var.system_disk_size

  # 登录设置
  key_ids                    = var.create_key_pair ? [tencentcloud_key_pair.demo_key[0].id] : null
  password                   = var.create_key_pair ? null : var.instance_password

  # 主机名 - 批量创建时添加序号
  hostname                   = var.instance_count > 1 ? "${var.hostname}-${count.index + 1}" : var.hostname

  # 用户数据 (cloud-init 脚本)
  user_data                  = var.user_data != "" ? base64encode(var.user_data) : null

  # 其他配置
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
      # 忽略密码变更，避免每次 apply 都触发重建
      password,
    ]
  }
}

# 挂载数据盘到 CVM
resource "tencentcloud_cbs_storage_attachment" "demo_attachment" {
  count       = var.create_data_disk ? var.instance_count : 0
  storage_id  = tencentcloud_cbs_storage.demo_data_disk[count.index].id
  instance_id = tencentcloud_instance.demo_cvm[count.index].id
}

# -----------------------------------------------------------------------------
# 弹性公网 IP (可选，替代实例自带公网IP)
# -----------------------------------------------------------------------------

# 创建 EIP - 为每个实例创建独立 EIP
resource "tencentcloud_eip" "demo_eip" {
  count                      = var.create_eip ? var.instance_count : 0
  name                       = var.instance_count > 1 ? "${var.project_name}-eip-${count.index + 1}" : "${var.project_name}-eip"
  internet_charge_type       = var.eip_internet_charge_type
  internet_max_bandwidth_out = var.eip_bandwidth

  tags = merge(var.common_tags, {
    Name = var.instance_count > 1 ? "${var.project_name}-eip-${count.index + 1}" : "${var.project_name}-eip"
  })
}

# 绑定 EIP 到 CVM
resource "tencentcloud_eip_association" "demo_eip_bindding" {
  count       = var.create_eip ? var.instance_count : 0
  eip_id      = tencentcloud_eip.demo_eip[count.index].id
  instance_id = tencentcloud_instance.demo_cvm[count.index].id
}

# -----------------------------------------------------------------------------
# 定时快照策略 (可选)
# -----------------------------------------------------------------------------

# 创建定时快照策略
resource "tencentcloud_cbs_snapshot_policy" "demo_snapshot_policy" {
  count             = var.create_snapshot_policy ? 1 : 0
  snapshot_policy_name = "${var.project_name}-snapshot-policy"
  repeat_weekdays   = var.snapshot_repeat_weekdays
  repeat_hours      = var.snapshot_repeat_hours
  retention_days    = var.snapshot_retention_days
}

# 关联快照策略到所有实例的系统盘
resource "tencentcloud_cbs_snapshot_policy_attachment" "demo_policy_attachment" {
  count              = var.create_snapshot_policy ? var.instance_count : 0
  storage_id         = tencentcloud_instance.demo_cvm[count.index].system_disk_id
  snapshot_policy_id = tencentcloud_cbs_snapshot_policy.demo_snapshot_policy[0].id
}
