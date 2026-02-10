# Tencent Cloud CVM Demo - Terraform Project | 腾讯云 CVM 演示 Terraform 项目

This project uses Terraform to automate the deployment of Tencent Cloud CVM instances and related resources, supporting **batch creation** and **multi-AZ deployment**. It is ideal for customer demos and learning Tencent Cloud Infrastructure as Code (IaC) best practices.

本项目使用 Terraform 自动化部署腾讯云 CVM 云服务器及相关资源，支持**批量创建**和**多可用区部署**，适用于客户演示和学习腾讯云基础设施即代码(IaC)的最佳实践。

## 📋 Features | 功能特性

| Feature / 功能 | Description / 描述 | Options / 支持选项 |
|------|------|----------|
| ✅ Batch Creation / 批量创建 | Create multiple CVM instances at once / 一次创建多台 CVM 实例 | 1-100 |
| ✅ Multi-AZ / 多可用区 | Cross-AZ deployment / 支持跨可用区部署 | single / round_robin / random / specified |
| ✅ VPC Network / VPC 网络 | Auto-create VPC and subnets / 自动创建 VPC 和子网 | Custom CIDR / 自定义网段 |
| ✅ Security Group / 安全组 | Pre-configured port rules / 预配置常用端口规则 | SSH / HTTP / HTTPS / ICMP |
| ✅ Multi-OS / 多操作系统 | Mainstream Linux distributions / 支持主流 Linux 发行版 | CentOS 7.9 / Ubuntu 22.04 |
| ✅ Flexible Billing / 灵活计费 | Multiple billing modes / 支持多种计费模式 | Pay-as-you-go / Subscription |
| ✅ System Disk / 系统盘 | Configurable disk type and size / 可配置磁盘类型和大小 | Premium / SSD / Enhanced SSD |
| ✅ Data Disk / 数据盘 | Optional creation with auto-attach / 可选创建并自动挂载 | Encryption supported / 支持加密 |
| ✅ Public Access / 公网访问 | Multiple public network access methods / 支持多种公网接入方式 | Instance IP / Elastic IP |
| ✅ Login Method / 登录方式 | Multiple authentication methods / 支持多种登录认证 | SSH Key / Password |
| ✅ Snapshot Policy / 快照策略 | Optional scheduled backup / 可选配置定时备份 | Custom schedule / 自定义周期 |
| ✅ Cloud-Init | Custom init scripts / 支持自定义初始化脚本 | Shell / Cloud-Config |

---

## 🏗 Architecture | 架构设计

### Architecture Diagram | 整体架构图

```
╔══════════════════════════════════════════════════════════════════════════════════════════╗
║                                                                                          ║
║                         Tencent Cloud Region: ap-singapore                               ║
║                                                                                          ║
║  ┌────────────────────────────────────────────────────────────────────────────────────┐  ║
║  │                                                                                    │  ║
║  │                              VPC: 10.0.0.0/16                                      │  ║
║  │                                                                                    │  ║
║  │  ┌────────────────────────────────────────────────────────────────────────────┐   │  ║
║  │  │                           Availability Zones                                │   │  ║
║  │  │                                                                            │   │  ║
║  │  │   ┌──────────────────┐   ┌──────────────────┐   ┌──────────────────┐      │   │  ║
║  │  │   │                  │   │                  │   │                  │      │   │  ║
║  │  │   │   ap-singapore-1 │   │   ap-singapore-2 │   │   ap-singapore-3 │      │   │  ║
║  │  │   │                  │   │                  │   │                  │      │   │  ║
║  │  │   │  ┌────────────┐  │   │  ┌────────────┐  │   │  ┌────────────┐  │      │   │  ║
║  │  │   │  │   Subnet   │  │   │  │   Subnet   │  │   │  │   Subnet   │  │      │   │  ║
║  │  │   │  │ 10.0.1.0/24│  │   │  │ 10.0.2.0/24│  │   │  │ 10.0.3.0/24│  │      │   │  ║
║  │  │   │  │            │  │   │  │            │  │   │  │            │  │      │   │  ║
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

### Resource Dependency Diagram | 资源依赖关系图

```
                              ┌─────────────────────┐
                              │  terraform.tfvars   │
                              │  (Config Input)     │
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
                                              │   (Result Output)   │
                                              └─────────────────────┘
```

### AZ Allocation Diagram (round_robin mode) | 可用区分配示意图

```
  6 Instances × 3 AZs = Round-Robin Allocation
  6 台实例 × 3 个可用区 = 轮询分配

  Instance    Index    Calc (i % 3)    Result
  ─────────  ──────   ─────────────   ────────────────────
  CVM-1        0        0 % 3 = 0     ──────►  ap-singapore-1
  CVM-2        1        1 % 3 = 1     ──────►  ap-singapore-2
  CVM-3        2        2 % 3 = 2     ──────►  ap-singapore-3
  CVM-4        3        3 % 3 = 0     ──────►  ap-singapore-1
  CVM-5        4        4 % 3 = 1     ──────►  ap-singapore-2
  CVM-6        5        5 % 3 = 2     ──────►  ap-singapore-3

  Final Distribution / 最终分布:
  ap-singapore-1: CVM-1, CVM-4  (2 instances / 2 台)
  ap-singapore-2: CVM-2, CVM-5  (2 instances / 2 台)
  ap-singapore-3: CVM-3, CVM-6  (2 instances / 2 台)
```

---

## 📁 File Structure | 文件结构

```
.
├── main.tf                    # Main config - all cloud resources / 主配置文件 - 定义所有云资源
├── variables.tf               # Variable definitions / 变量定义 - 所有可配置参数
├── outputs.tf                 # Output definitions / 输出定义 - 执行后显示的信息
├── terraform.tfvars.example   # Config template / 变量示例 - 复制后填入实际值
├── .gitignore                 # Git ignore - protect sensitive data / Git忽略 - 保护敏感信息
└── README.md                  # Documentation / 说明文档
```

---

## 🔧 Core Code Logic | 核心代码逻辑详解

### 1. AZ Allocation Algorithm | 可用区分配算法

```hcl
locals {
  # Get all availability zones / 获取所有可用区
  all_zones = data.tencentcloud_availability_zones_by_product.zones.zones[*].name
  # e.g.: ["ap-singapore-1", "ap-singapore-2", "ap-singapore-3"]
  
  # Determine effective zone list / 确定使用的可用区列表
  effective_zones = length(var.specified_availability_zones) > 0 
    ? var.specified_availability_zones  # Use user-specified / 使用用户指定的
    : local.all_zones                   # Use all zones / 使用所有可用区
  
  # Assign AZ for each instance / 为每个实例分配可用区
  instance_zones = [
    for i in range(var.instance_count) : 
    var.availability_zone_mode == "single" 
      ? local.effective_zones[0]                           # Single AZ: use first / 单可用区: 都用第一个
      : local.effective_zones[i % local.zone_count]        # Round-robin: modulo / 轮询: 取模分配
  ]
}
```

### 2. Dynamic Subnet Creation | 动态子网创建

```hcl
# Only create subnets for actually used AZs / 只为实际使用的可用区创建子网
resource "tencentcloud_subnet" "demo_subnet" {
  for_each          = toset(local.used_zones)  # Iterate used AZs / 遍历使用的可用区
  name              = "${var.project_name}-subnet-${each.value}"
  vpc_id            = tencentcloud_vpc.demo_vpc.id
  cidr_block        = var.subnet_cidrs[local.zone_to_subnet_index[each.value]]
  availability_zone = each.value
}
```

**Logic / 逻辑说明**:
- Uses `for_each` instead of `count`, keyed by AZ name / 使用 `for_each` 而非 `count`，以可用区名称为键
- Only creates subnets that are actually needed / 只创建实际需要的子网，避免资源浪费
- Each subnet is bound to its corresponding AZ / 每个子网绑定到对应的可用区

### 3. Batch Instance Creation with AZ Binding | 批量实例创建与可用区绑定

```hcl
resource "tencentcloud_instance" "demo_cvm" {
  count             = var.instance_count
  instance_name     = "${var.project_name}-cvm-${count.index + 1}"
  
  # Use pre-computed AZ / 使用预计算的可用区
  availability_zone = local.instance_zones[count.index]
  
  # Dynamically get instance type for the corresponding AZ / 动态获取对应可用区的实例规格
  instance_type     = data.tencentcloud_instance_types.recommended[
    local.instance_zones[count.index]
  ].instance_types.0.instance_type
  
  # Use subnet in the corresponding AZ / 使用对应可用区的子网
  subnet_id         = tencentcloud_subnet.demo_subnet[
    local.instance_zones[count.index]
  ].id
}
```

### 4. Conditional Resource Creation | 条件创建资源

```hcl
# Data disk - only when create_data_disk = true / 数据盘 - 仅当 create_data_disk = true 时创建
resource "tencentcloud_cbs_storage" "demo_data_disk" {
  count = var.create_data_disk ? var.instance_count : 0
}

# EIP - only when create_eip = true / EIP - 仅当 create_eip = true 时创建
resource "tencentcloud_eip" "demo_eip" {
  count = var.create_eip ? var.instance_count : 0
}

# SSH Key Pair - only when create_key_pair = true / SSH密钥对 - 仅当 create_key_pair = true 时创建
resource "tencentcloud_key_pair" "demo_key" {
  count = var.create_key_pair ? 1 : 0
}
```

### 5. Security Group Rules | 安全组规则配置

```hcl
resource "tencentcloud_security_group_rule_set" "demo_sg_rules" {
  security_group_id = tencentcloud_security_group.demo_sg.id

  # Ingress rules - structured config / 入站规则 - 结构化配置
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "22"
    description = "Allow SSH"
  }
  
  ingress { ... }  # HTTP:80, HTTPS:443, ICMP, 8080-8090
  
  # Egress - allow all outbound / 出站规则 - 允许所有出站
  egress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "ALL"
    port        = "ALL"
  }
}
```

---

## 🚀 Quick Start | 快速开始

### 1. Prerequisites | 前置条件

- Install [Terraform](https://www.terraform.io/downloads.html) (>= 1.0.0) / 安装 Terraform
- Tencent Cloud account with [API Keys](https://console.cloud.tencent.com/cam/capi) / 腾讯云账号和 API 密钥

### 2. Configure Variables | 配置变量

```bash
# Copy the example config / 复制示例配置文件
cp terraform.tfvars.example terraform.tfvars

# Edit and fill in your SecretId and SecretKey / 编辑配置文件，填入密钥
vim terraform.tfvars
```

### 3. Execution Flow | 执行流程

```bash
# Step 1: Initialize - download Provider plugin / 初始化 - 下载 Provider 插件
terraform init

# Step 2: Preview - review resources to be created (recommended) / 预览 - 查看将要创建的资源
terraform plan

# Step 3: Apply - create resources / 应用 - 创建资源
terraform apply

# Step 4: View outputs / 查看输出
terraform output quick_view

# Step 5: Destroy resources (after demo) / 销毁资源（演示完成后）
terraform destroy
```

### Execution Flow Diagram | 执行流程图

```
terraform init
     │
     ▼
┌──────────────────────────────────────┐
│  Download Tencent Cloud Provider     │
│  Create .terraform directory         │
│  Generate .terraform.lock.hcl        │
│  下载腾讯云 Provider 插件              │
│  创建 .terraform 目录                 │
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

## ⚙️ Configuration Guide | 配置说明

### Authentication | 认证配置

| Variable / 变量 | Description / 描述 | Required / 必填 | Sensitive / 敏感 |
|------|------|------|------|
| `secret_id` | Tencent Cloud API SecretId | ✅ | ✅ |
| `secret_key` | Tencent Cloud API SecretKey | ✅ | ✅ |
| `region` | Region, e.g., ap-singapore / 地域 | ✅ | ❌ |

### Network Configuration | 网络配置

| Variable / 变量 | Description / 描述 | Default / 默认值 |
|------|------|--------|
| `vpc_cidr` | VPC CIDR block / VPC 网段 | `10.0.0.0/16` |
| `subnet_cidrs` | Subnet CIDR list / 子网网段列表 | `["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]` |

### AZ Configuration | 可用区配置

| Variable / 变量 | Description / 描述 | Default / 默认值 |
|------|------|--------|
| `availability_zone_mode` | AZ allocation mode / 可用区分配模式 | `single` |
| `specified_availability_zones` | Specified AZ list / 指定可用区列表 | `[]` |

**AZ Mode Details / 可用区分配模式详解**:

| Mode / 模式 | Description / 说明 | Use Case / 适用场景 |
|------|------|----------|
| `single` | All instances in one AZ / 所有实例在同一可用区 | Dev/Test / 开发测试 |
| `round_robin` | Round-robin across AZs / 轮询分布到多个可用区 | **Production (recommended)** / **生产环境推荐** |
| `random` | Random distribution / 随机分布 | Distributed deployment / 分散部署 |
| `specified` | Use specified AZs only / 仅使用指定可用区 | Compliance / 合规要求 |

### Instance Configuration | 实例配置

| Variable / 变量 | Description / 描述 | Default / 默认值 | Options / 可选值 |
|------|------|--------|--------|
| `instance_count` | Number of instances / 实例数量 | `1` | 1-100 |
| `os_type` | Operating system / 操作系统 | `centos` | centos, ubuntu |
| `cpu_core_count` | CPU cores / CPU 核心数 | `2` | 1, 2, 4, 8, 16... |
| `memory_size` | Memory (GB) / 内存 | `4` | 1, 2, 4, 8, 16... |
| `instance_charge_type` | Billing mode / 计费模式 | `POSTPAID_BY_HOUR` | POSTPAID_BY_HOUR, PREPAID |

### Disk Configuration | 磁盘配置

| Variable / 变量 | Description / 描述 | Default / 默认值 |
|------|------|--------|
| `system_disk_type` | System disk type / 系统盘类型 | `CLOUD_PREMIUM` |
| `system_disk_size` | System disk size (GB) / 系统盘大小 | `50` |
| `create_data_disk` | Create data disk / 是否创建数据盘 | `false` |
| `data_disk_size` | Data disk size (GB) / 数据盘大小 | `100` |

**Disk Type Reference / 磁盘类型说明**:

| Type / 类型 | Name / 名称 | IOPS | Use Case / 适用场景 |
|------|------|------|----------|
| `CLOUD_PREMIUM` | Premium Cloud Disk / 高性能云硬盘 | Standard / 基础 | Small DB, Web / 中小型数据库 |
| `CLOUD_SSD` | SSD Cloud Disk / SSD 云硬盘 | High / 高 | Large DB, Core business / 核心业务 |
| `CLOUD_BSSD` | General SSD / 通用型 SSD | Medium-High / 中高 | General workloads / 通用工作负载 |
| `CLOUD_HSSD` | Enhanced SSD / 增强型 SSD | Ultra-High / 极高 | High-perf DB, SAP HANA / 高性能数据库 |

---

## 📝 Usage Examples | 使用示例

### Example 1: Single CVM (Minimal Config) | 创建单台 CVM

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-guangzhou"

instance_count    = 1
instance_password = "YourPassword@123"
```

### Example 2: Batch Create 3 CVMs (Single AZ) | 批量创建 3 台 (单可用区)

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-singapore"

instance_count        = 3
availability_zone_mode = "single"
os_type               = "centos"
cpu_core_count        = 2
memory_size           = 4
instance_password     = "YourPassword@123"
```

### Example 3: Batch + Multi-AZ (HA) | 批量创建 + 多可用区 (高可用)

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-singapore"

instance_count         = 6
availability_zone_mode = "round_robin"
instance_password      = "YourPassword@123"
```

**Output / 执行后输出**:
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

Zone Distribution Stats / 可用区分布统计:
ap-singapore-1: 2 instances / 2 台
ap-singapore-2: 2 instances / 2 台
ap-singapore-3: 2 instances / 2 台
```

### Example 4: Specified AZs | 指定特定可用区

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

### Example 5: High-Config + Data Disk + EIP + SSH Key | 高配 + 数据盘 + EIP + SSH密钥

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-beijing"

# 5 high-config instances / 5 台高配实例
instance_count         = 5
availability_zone_mode = "round_robin"

os_type        = "ubuntu"
cpu_core_count = 4
memory_size    = 8

# SSD system disk / SSD 系统盘
system_disk_type = "CLOUD_SSD"
system_disk_size = 100

# Data disk for each instance / 每台挂载数据盘
create_data_disk  = true
data_disk_type    = "CLOUD_SSD"
data_disk_size    = 200
data_disk_encrypt = true

# Elastic IP (replaces instance public IP) / 弹性 IP
allocate_public_ip = false
create_eip         = true
eip_bandwidth      = 20

# SSH key login (more secure) / SSH 密钥登录
create_key_pair = true
ssh_public_key  = "ssh-rsa AAAAB3NzaC1yc2EAAA... your-email@example.com"

# Scheduled snapshots / 定时快照
create_snapshot_policy   = true
snapshot_repeat_weekdays = [1, 3, 5]  # Mon, Wed, Fri / 周一、三、五
snapshot_repeat_hours    = [3]        # 3:00 AM
snapshot_retention_days  = 7          # Retain 7 days / 保留7天
```

### Example 6: Subscription Billing | 包年包月批量创建

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-shanghai"

instance_count = 10

# Subscription billing / 包年包月计费
instance_charge_type = "PREPAID"
prepaid_period       = 1                          # 1 month / 1个月
prepaid_renew_flag   = "NOTIFY_AND_AUTO_RENEW"    # Auto-renew / 自动续费

instance_password = "YourPassword@123"
```

---

## 🔐 Security Best Practices | 安全建议

### 1. Protect Sensitive Data | 保护敏感信息

```bash
# Add sensitive files to .gitignore / 将敏感文件添加到 .gitignore
echo "terraform.tfvars" >> .gitignore
echo "*.tfstate*" >> .gitignore
echo ".terraform/" >> .gitignore
```

### 2. Use Environment Variables | 使用环境变量

```bash
# Set env vars (recommended) / 设置环境变量（推荐）
export TF_VAR_secret_id="your-secret-id"
export TF_VAR_secret_key="your-secret-key"
export TF_VAR_instance_password="YourPassword@123"

# Terraform will read them automatically / 执行命令时自动读取
terraform apply
```

### 3. Use Tencent Cloud CAM Sub-Account | 使用 CAM 子账号

Create a dedicated sub-account for Terraform with minimal permissions:

为 Terraform 创建专用子账号，仅授予必要权限：

```
# Recommended policies / 推荐权限策略
- QcloudCVMFullAccess       # CVM full access / CVM 完全访问
- QcloudVPCFullAccess       # VPC full access / VPC 完全访问
- QcloudCBSFullAccess       # CBS full access / 云硬盘完全访问
```

### 4. Enable Remote State Storage | 启用远程状态存储

```hcl
# Add backend config in main.tf / 在 main.tf 中添加后端配置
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

## 📚 Common Commands | 常用命令

### Basic Commands | 基础命令

```bash
# Format code / 格式化代码
terraform fmt

# Validate syntax / 验证配置语法
terraform validate

# View current state / 查看当前状态
terraform show

# Refresh state (sync with cloud) / 刷新状态（同步云上状态）
terraform refresh
```

### Output Commands | 输出查看命令

```bash
# View all outputs / 查看所有输出
terraform output

# Formatted summary / 格式化汇总
terraform output quick_view

# All public IPs / 所有公网IP
terraform output public_ips

# Instance details / 实例详情
terraform output instances_summary

# AZ distribution / 可用区分布
terraform output zone_distribution_stats

# SSH commands / SSH连接命令
terraform output ssh_connection_commands
```

### Resource Management | 资源管理命令

```bash
# Create specific resource only / 只创建特定资源
terraform apply -target=tencentcloud_instance.demo_cvm

# Destroy only the 3rd instance / 只销毁第3台实例
terraform destroy -target=tencentcloud_instance.demo_cvm[2]

# Import existing resource / 导入已有资源
terraform import tencentcloud_instance.demo_cvm[0] ins-xxxxxx

# Remove from state without deleting / 移除资源但不删除
terraform state rm tencentcloud_instance.demo_cvm[0]
```

---

## ❓ FAQ | 常见问题

### Q1: How to change the number of instances? | 如何修改实例数量？

Modify `instance_count` and run `terraform apply`:
- **Increase**: New instances will be created / 增加数量：会创建新实例
- **Decrease**: Extra instances will be destroyed (from the last one) / 减少数量：会销毁多余实例

### Q2: How are instance names kept unique in batch creation? | 批量创建时如何确保名称不重复？

Names are automatically indexed / 程序自动添加序号：
- Single instance / 单台: `demo-cvm`
- Multiple / 多台: `demo-cvm-1`, `demo-cvm-2`, `demo-cvm-3` ...

### Q3: How to destroy only some instances? | 如何只销毁部分实例？

```bash
# Destroy the 3rd instance (0-indexed) / 销毁第3台实例（索引从0开始）
terraform destroy -target=tencentcloud_instance.demo_cvm[2]
```

### Q4: How to check available AZs in a region? | 如何查看某个地域有哪些可用区？

```bash
terraform plan
terraform output all_availability_zones
```

### Q5: Error "availability_zone conflicts with filter"?

This is a Provider version compatibility issue. The code already handles this. If the error persists, make sure you're using the latest code.

这是 Provider 版本兼容问题，代码已处理。如仍报错，请确保使用最新代码。

### Q6: How to switch OS? | 如何切换操作系统？

```hcl
os_type = "ubuntu"  # or "centos"
```
**Warning**: This will **recreate instances** and data will be lost!

**注意**：修改后会**重建实例**，数据会丢失！

### Q7: How to set custom init scripts? | 如何设置自定义初始化脚本？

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

## 🔗 Links | 相关链接

- [Tencent Cloud Terraform Provider Docs](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs)
- [Tencent Cloud CVM Product Docs / 腾讯云 CVM 产品文档](https://cloud.tencent.com/document/product/213)
- [Tencent Cloud Regions and AZs / 腾讯云地域和可用区](https://cloud.tencent.com/document/product/213/6091)
- [Terraform Official Docs](https://www.terraform.io/docs)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices)

---

## 📄 License | 许可证

MIT License

---

## 📞 Support | 支持

For any issues, please contact Tencent Cloud technical support or submit a ticket.

如有问题，请联系腾讯云技术支持或提交工单。
