# =============================================================================
# 输出定义文件
# 定义 Terraform 执行后输出的重要信息 (支持批量实例和多可用区)
# =============================================================================

# -----------------------------------------------------------------------------
# VPC 相关输出
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = tencentcloud_vpc.demo_vpc.id
}

output "vpc_cidr" {
  description = "VPC 网段"
  value       = tencentcloud_vpc.demo_vpc.cidr_block
}

output "subnet_ids" {
  description = "子网 ID 列表 (按可用区)"
  value       = { for zone, subnet in tencentcloud_subnet.demo_subnet : zone => subnet.id }
}

output "subnet_cidrs" {
  description = "子网网段列表 (按可用区)"
  value       = { for zone, subnet in tencentcloud_subnet.demo_subnet : zone => subnet.cidr_block }
}

# -----------------------------------------------------------------------------
# 可用区相关输出
# -----------------------------------------------------------------------------

output "all_availability_zones" {
  description = "该地域所有可用区"
  value       = local.all_zones
}

output "used_availability_zones" {
  description = "实际使用的可用区"
  value       = local.used_zones
}

output "availability_zone_mode" {
  description = "可用区分配模式"
  value       = var.availability_zone_mode
}

output "instance_zone_distribution" {
  description = "实例可用区分布"
  value       = local.instance_zones
}

# -----------------------------------------------------------------------------
# 安全组相关输出
# -----------------------------------------------------------------------------

output "security_group_id" {
  description = "安全组 ID"
  value       = tencentcloud_security_group.demo_sg.id
}

output "security_group_name" {
  description = "安全组名称"
  value       = tencentcloud_security_group.demo_sg.name
}

# -----------------------------------------------------------------------------
# CVM 实例相关输出 (支持批量)
# -----------------------------------------------------------------------------

output "instance_count" {
  description = "CVM 实例总数"
  value       = var.instance_count
}

output "instance_ids" {
  description = "所有 CVM 实例 ID 列表"
  value       = tencentcloud_instance.demo_cvm[*].id
}

output "instance_names" {
  description = "所有 CVM 实例名称列表"
  value       = tencentcloud_instance.demo_cvm[*].instance_name
}

output "private_ips" {
  description = "所有 CVM 内网 IP 列表"
  value       = tencentcloud_instance.demo_cvm[*].private_ip
}

output "public_ips" {
  description = "所有 CVM 公网 IP 列表"
  value       = var.create_eip ? tencentcloud_eip.demo_eip[*].public_ip : tencentcloud_instance.demo_cvm[*].public_ip
}

output "instance_type" {
  description = "实例规格"
  value       = length(tencentcloud_instance.demo_cvm) > 0 ? tencentcloud_instance.demo_cvm[0].instance_type : null
}

output "image_id" {
  description = "镜像 ID"
  value       = length(tencentcloud_instance.demo_cvm) > 0 ? tencentcloud_instance.demo_cvm[0].image_id : null
}

output "system_disk_ids" {
  description = "所有系统盘 ID 列表"
  value       = tencentcloud_instance.demo_cvm[*].system_disk_id
}

# -----------------------------------------------------------------------------
# SSH 密钥相关输出
# -----------------------------------------------------------------------------

output "key_pair_id" {
  description = "SSH 密钥对 ID (如果创建了)"
  value       = var.create_key_pair ? tencentcloud_key_pair.demo_key[0].id : null
}

# -----------------------------------------------------------------------------
# 数据盘相关输出
# -----------------------------------------------------------------------------

output "data_disk_ids" {
  description = "所有数据盘 ID 列表 (如果创建了)"
  value       = var.create_data_disk ? tencentcloud_cbs_storage.demo_data_disk[*].id : []
}

# -----------------------------------------------------------------------------
# EIP 相关输出
# -----------------------------------------------------------------------------

output "eip_ids" {
  description = "所有弹性公网 IP ID 列表 (如果创建了)"
  value       = var.create_eip ? tencentcloud_eip.demo_eip[*].id : []
}

output "eip_addresses" {
  description = "所有弹性公网 IP 地址列表 (如果创建了)"
  value       = var.create_eip ? tencentcloud_eip.demo_eip[*].public_ip : []
}

# -----------------------------------------------------------------------------
# 快照策略相关输出
# -----------------------------------------------------------------------------

output "snapshot_policy_id" {
  description = "快照策略 ID (如果创建了)"
  value       = var.create_snapshot_policy ? tencentcloud_cbs_snapshot_policy.demo_snapshot_policy[0].id : null
}

# -----------------------------------------------------------------------------
# 连接信息汇总 (支持批量)
# -----------------------------------------------------------------------------

output "ssh_connection_commands" {
  description = "所有实例的 SSH 连接命令"
  value = [
    for i, instance in tencentcloud_instance.demo_cvm : 
    var.create_key_pair 
      ? "ssh -i <your-private-key> root@${var.create_eip ? tencentcloud_eip.demo_eip[i].public_ip : instance.public_ip}"
      : "ssh root@${var.create_eip ? tencentcloud_eip.demo_eip[i].public_ip : instance.public_ip}"
  ]
}

output "instances_summary" {
  description = "所有实例信息汇总"
  value = [
    for i, instance in tencentcloud_instance.demo_cvm : {
      index         = i + 1
      instance_id   = instance.id
      instance_name = instance.instance_name
      instance_type = instance.instance_type
      private_ip    = instance.private_ip
      public_ip     = var.create_eip ? tencentcloud_eip.demo_eip[i].public_ip : instance.public_ip
      region        = var.region
      zone          = instance.availability_zone
    }
  ]
}

# -----------------------------------------------------------------------------
# 快速查看 (格式化输出)
# -----------------------------------------------------------------------------

output "quick_view" {
  description = "快速查看所有实例的关键信息"
  value = <<-EOT
    
    ============================================
    腾讯云 CVM 实例创建完成！
    ============================================
    实例数量: ${var.instance_count}
    地域: ${var.region}
    可用区模式: ${var.availability_zone_mode}
    使用的可用区: ${join(", ", local.used_zones)}
    VPC: ${tencentcloud_vpc.demo_vpc.id}
    安全组: ${tencentcloud_security_group.demo_sg.id}
    
    实例列表:
    ${join("\n    ", [
      for i, instance in tencentcloud_instance.demo_cvm :
      "${i + 1}. ${instance.instance_name} | ${instance.id} | 可用区: ${instance.availability_zone} | 内网: ${instance.private_ip} | 公网: ${var.create_eip ? tencentcloud_eip.demo_eip[i].public_ip : instance.public_ip}"
    ])}
    ============================================
  EOT
}

# -----------------------------------------------------------------------------
# 可用区分布统计
# -----------------------------------------------------------------------------

output "zone_distribution_stats" {
  description = "各可用区实例分布统计"
  value = {
    for zone in local.used_zones : zone => length([
      for i, z in local.instance_zones : z if z == zone
    ])
  }
}
