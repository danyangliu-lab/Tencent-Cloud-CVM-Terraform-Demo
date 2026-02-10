# =============================================================================
# Output Definitions
# Define important information to display after Terraform execution
# (Supports batch instances and multi-AZ)
# =============================================================================

# -----------------------------------------------------------------------------
# VPC Related Outputs
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = tencentcloud_vpc.demo_vpc.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = tencentcloud_vpc.demo_vpc.cidr_block
}

output "subnet_ids" {
  description = "Subnet ID list (by availability zone)"
  value       = { for zone, subnet in tencentcloud_subnet.demo_subnet : zone => subnet.id }
}

output "subnet_cidrs" {
  description = "Subnet CIDR block list (by availability zone)"
  value       = { for zone, subnet in tencentcloud_subnet.demo_subnet : zone => subnet.cidr_block }
}

# -----------------------------------------------------------------------------
# Availability Zone Related Outputs
# -----------------------------------------------------------------------------

output "all_availability_zones" {
  description = "All availability zones in the region"
  value       = local.all_zones
}

output "used_availability_zones" {
  description = "Actually used availability zones"
  value       = local.used_zones
}

output "availability_zone_mode" {
  description = "Availability zone allocation mode"
  value       = var.availability_zone_mode
}

output "instance_zone_distribution" {
  description = "Instance availability zone distribution"
  value       = local.instance_zones
}

# -----------------------------------------------------------------------------
# Security Group Related Outputs
# -----------------------------------------------------------------------------

output "security_group_id" {
  description = "Security Group ID"
  value       = tencentcloud_security_group.demo_sg.id
}

output "security_group_name" {
  description = "Security Group name"
  value       = tencentcloud_security_group.demo_sg.name
}

# -----------------------------------------------------------------------------
# CVM Instance Related Outputs (Batch Supported)
# -----------------------------------------------------------------------------

output "instance_count" {
  description = "Total number of CVM instances"
  value       = var.instance_count
}

output "instance_ids" {
  description = "List of all CVM instance IDs"
  value       = tencentcloud_instance.demo_cvm[*].id
}

output "instance_names" {
  description = "List of all CVM instance names"
  value       = tencentcloud_instance.demo_cvm[*].instance_name
}

output "private_ips" {
  description = "List of all CVM private IPs"
  value       = tencentcloud_instance.demo_cvm[*].private_ip
}

output "public_ips" {
  description = "List of all CVM public IPs"
  value       = var.create_eip ? tencentcloud_eip.demo_eip[*].public_ip : tencentcloud_instance.demo_cvm[*].public_ip
}

output "instance_type" {
  description = "Instance type"
  value       = length(tencentcloud_instance.demo_cvm) > 0 ? tencentcloud_instance.demo_cvm[0].instance_type : null
}

output "image_id" {
  description = "Image ID"
  value       = length(tencentcloud_instance.demo_cvm) > 0 ? tencentcloud_instance.demo_cvm[0].image_id : null
}

output "system_disk_ids" {
  description = "List of all system disk IDs"
  value       = tencentcloud_instance.demo_cvm[*].system_disk_id
}

# -----------------------------------------------------------------------------
# SSH Key Related Outputs
# -----------------------------------------------------------------------------

output "key_pair_id" {
  description = "SSH key pair ID (if created)"
  value       = var.create_key_pair ? tencentcloud_key_pair.demo_key[0].id : null
}

# -----------------------------------------------------------------------------
# Data Disk Related Outputs
# -----------------------------------------------------------------------------

output "data_disk_ids" {
  description = "List of all data disk IDs (if created)"
  value       = var.create_data_disk ? tencentcloud_cbs_storage.demo_data_disk[*].id : []
}

# -----------------------------------------------------------------------------
# EIP Related Outputs
# -----------------------------------------------------------------------------

output "eip_ids" {
  description = "List of all Elastic IP IDs (if created)"
  value       = var.create_eip ? tencentcloud_eip.demo_eip[*].id : []
}

output "eip_addresses" {
  description = "List of all Elastic IP addresses (if created)"
  value       = var.create_eip ? tencentcloud_eip.demo_eip[*].public_ip : []
}

# -----------------------------------------------------------------------------
# Snapshot Policy Related Outputs
# -----------------------------------------------------------------------------

output "snapshot_policy_id" {
  description = "Snapshot policy ID (if created)"
  value       = var.create_snapshot_policy ? tencentcloud_cbs_snapshot_policy.demo_snapshot_policy[0].id : null
}

# -----------------------------------------------------------------------------
# Connection Info Summary (Batch Supported)
# -----------------------------------------------------------------------------

output "ssh_connection_commands" {
  description = "SSH connection commands for all instances"
  value = [
    for i, instance in tencentcloud_instance.demo_cvm : 
    var.create_key_pair 
      ? "ssh -i <your-private-key> root@${var.create_eip ? tencentcloud_eip.demo_eip[i].public_ip : instance.public_ip}"
      : "ssh root@${var.create_eip ? tencentcloud_eip.demo_eip[i].public_ip : instance.public_ip}"
  ]
}

output "instances_summary" {
  description = "Summary of all instance information"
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
# Quick View (Formatted Output)
# -----------------------------------------------------------------------------

output "quick_view" {
  description = "Quick overview of all instance key information"
  value = <<-EOT
    
    ============================================
    Tencent Cloud CVM Instances Created!
    ============================================
    Instance Count: ${var.instance_count}
    Region: ${var.region}
    AZ Mode: ${var.availability_zone_mode}
    Used AZs: ${join(", ", local.used_zones)}
    VPC: ${tencentcloud_vpc.demo_vpc.id}
    Security Group: ${tencentcloud_security_group.demo_sg.id}
    
    Instance List:
    ${join("\n    ", [
      for i, instance in tencentcloud_instance.demo_cvm :
      "${i + 1}. ${instance.instance_name} | ${instance.id} | AZ: ${instance.availability_zone} | Private: ${instance.private_ip} | Public: ${var.create_eip ? tencentcloud_eip.demo_eip[i].public_ip : instance.public_ip}"
    ])}
    ============================================
  EOT
}

# -----------------------------------------------------------------------------
# Availability Zone Distribution Statistics
# -----------------------------------------------------------------------------

output "zone_distribution_stats" {
  description = "Instance distribution statistics per availability zone"
  value = {
    for zone in local.used_zones : zone => length([
      for i, z in local.instance_zones : z if z == zone
    ])
  }
}
