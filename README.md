# 腾讯云 CVM 演示 Terraform 项目

本项目使用 Terraform 自动化部署腾讯云 CVM 云服务器及相关资源，支持**批量创建**和**多可用区部署**，适用于客户演示和学习腾讯云基础设施即代码(IaC)的最佳实践。

## 📋 功能特性

| 功能 | 描述 | 支持选项 |
|------|------|----------|
| ✅ 批量创建 | 一次创建多台 CVM 实例 | 1-100 台 |
| ✅ 多可用区 | 支持跨可用区部署 | 单可用区/轮询/随机/指定 |
| ✅ VPC 网络 | 自动创建 VPC 和子网 | 自定义网段 |
| ✅ 安全组 | 预配置常用端口规则 | SSH/HTTP/HTTPS/ICMP |
| ✅ 多操作系统 | 支持主流 Linux 发行版 | CentOS 7.9 / Ubuntu 22.04 |
| ✅ 灵活计费 | 支持多种计费模式 | 按量计费/包年包月 |
| ✅ 系统盘 | 可配置磁盘类型和大小 | 高性能/SSD/增强型SSD |
| ✅ 数据盘 | 可选创建并自动挂载 | 支持加密 |
| ✅ 公网访问 | 支持多种公网接入方式 | 实例公网IP/弹性EIP |
| ✅ 登录方式 | 支持多种登录认证 | SSH密钥对/密码 |
| ✅ 快照策略 | 可选配置定时备份 | 自定义周期和保留时间 |
| ✅ Cloud-Init | 支持自定义初始化脚本 | Shell/Cloud-Config |

---

## 🏗 架构设计

### 整体架构图

```
╔══════════════════════════════════════════════════════════════════════════════════════════╗
║                                                                                          ║
║                            腾讯云 Region: ap-singapore                                    ║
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
║  │  │   │  │ │        │ │  │   │  │ │        │ │  │   │  │ │        │ │  │      │   │  ║
║  │  │   │  │ │ CVM-1  │ │  │   │  │ │ CVM-2  │ │  │   │  │ │ CVM-3  │ │  │      │   │  ║
║  │  │   │  │ │        │ │  │   │  │ │        │ │  │   │  │ │        │ │  │      │   │  ║
║  │  │   │  │ │ ┌────┐ │ │  │   │  │ │ ┌────┐ │ │  │   │  │ │ ┌────┐ │ │  │      │   │  ║
║  │  │   │  │ │ │SYS │ │ │  │   │  │ │ │SYS │ │ │  │   │  │ │ │SYS │ │ │  │      │   │  ║
║  │  │   │  │ │ │DISK│ │ │  │   │  │ │ │DISK│ │ │  │   │  │ │ │DISK│ │ │  │      │   │  ║
║  │  │   │  │ │ └────┘ │ │  │   │  │ │ └────┘ │ │  │   │  │ │ └────┘ │ │  │      │   │  ║
║  │  │   │  │ │ ┌────┐ │ │  │   │  │ │ ┌────┐ │ │  │   │  │ │ ┌────┐ │ │  │      │   │  ║
║  │  │   │  │ │ │DATA│ │ │  │   │  │ │ │DATA│ │ │  │   │  │ │ │DATA│ │ │  │      │   │  ║
║  │  │   │  │ │ │DISK│ │ │  │   │  │ │ │DISK│ │ │  │   │  │ │ │DISK│ │ │  │      │   │  ║
║  │  │   │  │ │ └────┘ │ │  │   │  │ │ └────┘ │ │  │   │  │ │ └────┘ │ │  │      │   │  ║
║  │  │   │  │ │        │ │  │   │  │ │        │ │  │   │  │ │        │ │  │      │   │  ║
║  │  │   │  │ └────────┘ │  │   │  │ └────────┘ │  │   │  │ └────────┘ │  │      │   │  ║
║  │  │   │  │            │  │   │  │            │  │   │  │            │  │      │   │  ║
║  │  │   │  └────────────┘  │   │  └────────────┘  │   │  └────────────┘  │      │   │  ║
║  │  │   │                  │   │                  │   │                  │      │   │  ║
║  │  │   └──────────────────┘   └──────────────────┘   └──────────────────┘      │   │  ║
║  │  │                                                                            │   │  ║
║  │  └────────────────────────────────────────────────────────────────────────────┘   │  ║
║  │                                                                                    │  ║
║  └────────────────────────────────────────────────────────────────────────────────────┘  ║
║                                                                                          ║
║                                  ┌─────────────────┐                                     ║
║                                  │  Security Group │                                     ║
║                                  │   (共享安全组)   │                                     ║
║                                  │                 │                                     ║
║                                  │  ┌───────────┐  │                                     ║
║                                  │  │ TCP:22    │  │                                     ║
║                                  │  │ TCP:80    │  │                                     ║
║                                  │  │ TCP:443   │  │                                     ║
║                                  │  │ ICMP:ALL  │  │                                     ║
║                                  │  └───────────┘  │                                     ║
║                                  └─────────────────┘                                     ║
║                                           │                                              ║
║          ┌────────────────────────────────┼────────────────────────────────┐             ║
║          │                                │                                │             ║
║          ▼                                ▼                                ▼             ║
║  ┌───────────────┐                ┌───────────────┐                ┌───────────────┐    ║
║  │   Public IP   │                │   Public IP   │                │   Public IP   │    ║
║  │   / EIP-1     │                │   / EIP-2     │                │   / EIP-3     │    ║
║  │  1.2.3.4      │                │  1.2.3.5      │                │  1.2.3.6      │    ║
║  └───────┬───────┘                └───────┬───────┘                └───────┬───────┘    ║
║          │                                │                                │             ║
╚══════════╪════════════════════════════════╪════════════════════════════════╪═════════════╝
           │                                │                                │
           ▼                                ▼                                ▼
    ┌─────────────────────────────────────────────────────────────────────────────┐
    │                                 Internet                                     │
    └─────────────────────────────────────────────────────────────────────────────┘
```

### 资源依赖关系图

```
                              ┌─────────────────────┐
                              │  terraform.tfvars   │
                              │    (配置输入)        │
                              └──────────┬──────────┘
                                         │
                                         ▼
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                                                                                         │
│                                     main.tf                                             │
│                                                                                         │
│  ┌─────────────────────────────────────────────────────────────────────────────────┐   │
│  │                              Data Sources                                        │   │
│  │  ┌─────────────────────────────────────────────────────────────────────────┐    │   │
│  │  │                                                                         │    │   │
│  │  │  ┌───────────────────┐  ┌───────────────────┐  ┌───────────────────┐   │    │   │
│  │  │  │ availability_zones│  │   images_centos   │  │  instance_types   │   │    │   │
│  │  │  │                   │  │                   │  │                   │   │    │   │
│  │  │  │ 获取可用区列表     │  │ 获取 CentOS 镜像  │  │ 获取实例规格      │   │    │   │
│  │  │  └───────────────────┘  └───────────────────┘  └───────────────────┘   │    │   │
│  │  │                                                                         │    │   │
│  │  └─────────────────────────────────────────────────────────────────────────┘    │   │
│  └───────────────────────────────────────┬─────────────────────────────────────────┘   │
│                                          │                                              │
│                                          ▼                                              │
│  ┌─────────────────────────────────────────────────────────────────────────────────┐   │
│  │                              Local Variables                                     │   │
│  │  ┌─────────────────────────────────────────────────────────────────────────┐    │   │
│  │  │                                                                         │    │   │
│  │  │   all_zones ──────► effective_zones ──────► instance_zones              │    │   │
│  │  │   (所有可用区)        (实际使用)              (实例分配)                 │    │   │
│  │  │                                                                         │    │   │
│  │  └─────────────────────────────────────────────────────────────────────────┘    │   │
│  └───────────────────────────────────────┬─────────────────────────────────────────┘   │
│                                          │                                              │
│                                          ▼                                              │
│  ┌─────────────────────────────────────────────────────────────────────────────────┐   │
│  │                                 Resources                                        │   │
│  │                                                                                  │   │
│  │       ┌─────────┐                                                               │   │
│  │       │   VPC   │                                                               │   │
│  │       └────┬────┘                                                               │   │
│  │            │                                                                     │   │
│  │            ▼                                                                     │   │
│  │  ┌──────────────────┐     ┌──────────────────┐                                  │   │
│  │  │     Subnet[]     │     │  Security Group  │                                  │   │
│  │  │  (每可用区一个)   │     │    (共享)        │                                  │   │
│  │  └────────┬─────────┘     └────────┬─────────┘                                  │   │
│  │           │                        │                                             │   │
│  │           └────────────┬───────────┘                                             │   │
│  │                        │                                                         │   │
│  │                        ▼                                                         │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │   │
│  │  │  Key Pair   │  │ CBS Storage │  │     CVM     │  │     EIP     │             │   │
│  │  │   (可选)    │  │   (可选)    │  │   (批量)    │  │   (可选)    │             │   │
│  │  └─────────────┘  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘             │   │
│  │                          │                │                │                     │   │
│  │                          └────────────────┼────────────────┘                     │   │
│  │                                           │                                      │   │
│  │                                           ▼                                      │   │
│  │                              ┌─────────────────────┐                             │   │
│  │                              │  Snapshot Policy    │                             │   │
│  │                              │      (可选)         │                             │   │
│  │                              └─────────────────────┘                             │   │
│  │                                                                                  │   │
│  └──────────────────────────────────────────────────────────────────────────────────┘   │
│                                                                                         │
└─────────────────────────────────────────────────────────────────────────────────────────┘
                                         │
                                         ▼
                              ┌─────────────────────┐
                              │    outputs.tf       │
                              │    (输出结果)        │
                              └─────────────────────┘
```

### 可用区分配示意图 (round_robin 模式)

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                                                                                         │
│                        6 台实例 × 3 个可用区 = 轮询分配                                  │
│                                                                                         │
│  ┌─────────────────────────────────────────────────────────────────────────────────┐   │
│  │                                                                                  │   │
│  │     Instance      Index    计算 (i % 3)    分配结果                              │   │
│  │    ──────────    ──────   ─────────────   ────────────────────                   │   │
│  │                                                                                  │   │
│  │     CVM-1          0        0 % 3 = 0     ──────►  ap-singapore-1               │   │
│  │     CVM-2          1        1 % 3 = 1     ──────►  ap-singapore-2               │   │
│  │     CVM-3          2        2 % 3 = 2     ──────►  ap-singapore-3               │   │
│  │     CVM-4          3        3 % 3 = 0     ──────►  ap-singapore-1               │   │
│  │     CVM-5          4        4 % 3 = 1     ──────►  ap-singapore-2               │   │
│  │     CVM-6          5        5 % 3 = 2     ──────►  ap-singapore-3               │   │
│  │                                                                                  │   │
│  └─────────────────────────────────────────────────────────────────────────────────┘   │
│                                                                                         │
│                                         ▼                                               │
│                                                                                         │
│  ┌─────────────────────────────────────────────────────────────────────────────────┐   │
│  │                              最终分布结果                                        │   │
│  │                                                                                  │   │
│  │   ┌────────────────────┐  ┌────────────────────┐  ┌────────────────────┐        │   │
│  │   │   ap-singapore-1   │  │   ap-singapore-2   │  │   ap-singapore-3   │        │   │
│  │   │                    │  │                    │  │                    │        │   │
│  │   │   ┌────┐  ┌────┐   │  │   ┌────┐  ┌────┐   │  │   ┌────┐  ┌────┐   │        │   │
│  │   │   │CVM1│  │CVM4│   │  │   │CVM2│  │CVM5│   │  │   │CVM3│  │CVM6│   │        │   │
│  │   │   └────┘  └────┘   │  │   └────┘  └────┘   │  │   └────┘  └────┘   │        │   │
│  │   │                    │  │                    │  │                    │        │   │
│  │   │     共 2 台        │  │     共 2 台        │  │     共 2 台        │        │   │
│  │   └────────────────────┘  └────────────────────┘  └────────────────────┘        │   │
│  │                                                                                  │   │
│  └─────────────────────────────────────────────────────────────────────────────────┘   │
│                                                                                         │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 📁 文件结构与说明

```
.
├── main.tf                    # 主配置文件 - 定义所有云资源
├── variables.tf               # 变量定义 - 所有可配置参数
├── outputs.tf                 # 输出定义 - 执行后显示的信息
├── terraform.tfvars.example   # 变量示例 - 复制后填入实际值
├── .gitignore                 # Git忽略 - 保护敏感信息
└── README.md                  # 说明文档
```

### 文件详细说明

#### `main.tf` - 主配置文件

主配置文件包含以下核心模块：

```hcl
# 1. Provider 配置 - 配置腾讯云认证和地域
provider "tencentcloud" {
  secret_id  = var.secret_id
  secret_key = var.secret_key
  region     = var.region
}

# 2. Data Sources - 动态获取云上信息
data "tencentcloud_availability_zones_by_product" "zones" { ... }
data "tencentcloud_images" "centos" { ... }
data "tencentcloud_instance_types" "recommended" { ... }

# 3. Local Variables - 计算可用区分配逻辑
locals {
  instance_zones = [for i in range(var.instance_count) : ...]
}

# 4. Resources - 创建云资源
resource "tencentcloud_vpc" "demo_vpc" { ... }
resource "tencentcloud_subnet" "demo_subnet" { ... }
resource "tencentcloud_instance" "demo_cvm" { ... }
```

#### `variables.tf` - 变量定义文件

定义所有可配置参数，支持：
- 类型约束 (`string`, `number`, `bool`, `list`, `map`)
- 默认值设置
- 输入验证 (`validation` 块)
- 敏感标记 (`sensitive = true`)

#### `outputs.tf` - 输出定义文件

定义执行后输出的关键信息：
- 资源 ID 和名称
- IP 地址列表
- SSH 连接命令
- 可用区分布统计

---

## 🔧 核心代码逻辑详解

### 1. 可用区分配算法

```hcl
locals {
  # 获取所有可用区
  all_zones = data.tencentcloud_availability_zones_by_product.zones.zones[*].name
  # 例如: ["ap-singapore-1", "ap-singapore-2", "ap-singapore-3"]
  
  # 确定使用的可用区列表
  effective_zones = length(var.specified_availability_zones) > 0 
    ? var.specified_availability_zones  # 使用用户指定的
    : local.all_zones                   # 使用所有可用区
  
  # 为每个实例分配可用区
  instance_zones = [
    for i in range(var.instance_count) : 
    var.availability_zone_mode == "single" 
      ? local.effective_zones[0]                           # 单可用区: 都用第一个
      : local.effective_zones[i % local.zone_count]        # 轮询/随机: 取模分配
  ]
}
```

**分配示例** (6台实例，3个可用区，round_robin模式)：

| 实例序号 | 计算公式 | 分配结果 |
|---------|---------|---------|
| CVM-1 | 0 % 3 = 0 | ap-singapore-1 |
| CVM-2 | 1 % 3 = 1 | ap-singapore-2 |
| CVM-3 | 2 % 3 = 2 | ap-singapore-3 |
| CVM-4 | 3 % 3 = 0 | ap-singapore-1 |
| CVM-5 | 4 % 3 = 1 | ap-singapore-2 |
| CVM-6 | 5 % 3 = 2 | ap-singapore-3 |

### 2. 动态子网创建

```hcl
# 只为实际使用的可用区创建子网
resource "tencentcloud_subnet" "demo_subnet" {
  for_each          = toset(local.used_zones)  # 遍历使用的可用区
  name              = "${var.project_name}-subnet-${each.value}"
  vpc_id            = tencentcloud_vpc.demo_vpc.id
  cidr_block        = var.subnet_cidrs[local.zone_to_subnet_index[each.value]]
  availability_zone = each.value
}
```

**逻辑说明**：
- 使用 `for_each` 而非 `count`，以可用区名称为键
- 只创建实际需要的子网，避免资源浪费
- 每个子网绑定到对应的可用区

### 3. 批量实例创建与可用区绑定

```hcl
resource "tencentcloud_instance" "demo_cvm" {
  count             = var.instance_count
  instance_name     = "${var.project_name}-cvm-${count.index + 1}"
  
  # 使用预计算的可用区
  availability_zone = local.instance_zones[count.index]
  
  # 动态获取对应可用区的实例规格
  instance_type     = data.tencentcloud_instance_types.recommended[
    local.instance_zones[count.index]
  ].instance_types.0.instance_type
  
  # 使用对应可用区的子网
  subnet_id         = tencentcloud_subnet.demo_subnet[
    local.instance_zones[count.index]
  ].id
}
```

**关键点**：
- `count.index` 作为每个实例的唯一标识
- 通过 `local.instance_zones[count.index]` 获取该实例的可用区
- 实例规格、子网都根据可用区动态选择

### 4. 条件创建资源

```hcl
# 数据盘 - 仅当 create_data_disk = true 时创建
resource "tencentcloud_cbs_storage" "demo_data_disk" {
  count = var.create_data_disk ? var.instance_count : 0
  # 如果启用，为每个实例创建一个数据盘
  # 如果禁用，count = 0，不创建任何数据盘
}

# EIP - 仅当 create_eip = true 时创建
resource "tencentcloud_eip" "demo_eip" {
  count = var.create_eip ? var.instance_count : 0
}

# SSH密钥对 - 仅当 create_key_pair = true 时创建
resource "tencentcloud_key_pair" "demo_key" {
  count = var.create_key_pair ? 1 : 0
}
```

### 5. 安全组规则配置

```hcl
resource "tencentcloud_security_group_rule_set" "demo_sg_rules" {
  security_group_id = tencentcloud_security_group.demo_sg.id

  # 入站规则 - 结构化配置，清晰明了
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "22"
    description = "Allow SSH"
  }
  
  ingress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "TCP"
    port        = "80"
    description = "Allow HTTP"
  }
  
  # ... 更多规则
  
  # 出站规则 - 允许所有出站
  egress {
    action      = "ACCEPT"
    cidr_block  = "0.0.0.0/0"
    protocol    = "ALL"
    port        = "ALL"
  }
}
```

---

## 🚀 快速开始

### 1. 前置条件

- 安装 [Terraform](https://www.terraform.io/downloads.html) (>= 1.0.0)
- 拥有腾讯云账号并获取 [API 密钥](https://console.cloud.tencent.com/cam/capi)

### 2. 配置变量

```bash
# 复制示例配置文件
cp terraform.tfvars.example terraform.tfvars

# 编辑配置文件，填入您的 SecretId 和 SecretKey
vim terraform.tfvars
```

### 3. 执行流程

```bash
# 步骤1: 初始化 - 下载 Provider 插件
terraform init

# 步骤2: 预览 - 查看将要创建的资源 (推荐)
terraform plan

# 步骤3: 应用 - 创建资源
terraform apply

# 步骤4: 查看输出
terraform output quick_view

# 步骤5: 销毁资源 (演示完成后)
terraform destroy
```

### 4. 执行流程图

```
terraform init
     │
     ▼
┌─────────────────────────────────────┐
│  下载腾讯云 Provider 插件            │
│  创建 .terraform 目录               │
│  生成 .terraform.lock.hcl 锁定文件  │
└─────────────────────────────────────┘
     │
     ▼
terraform plan
     │
     ▼
┌─────────────────────────────────────┐
│  读取 terraform.tfvars 配置         │
│  查询数据源 (可用区、镜像等)         │
│  计算本地变量                        │
│  生成执行计划                        │
│  显示将要创建/修改/删除的资源        │
└─────────────────────────────────────┘
     │
     ▼
terraform apply
     │
     ▼
┌─────────────────────────────────────┐
│  确认执行 (输入 yes)                 │
│  调用腾讯云 API 创建资源             │
│  等待资源创建完成                    │
│  保存状态到 terraform.tfstate       │
│  显示输出信息                        │
└─────────────────────────────────────┘
     │
     ▼
terraform destroy
     │
     ▼
┌─────────────────────────────────────┐
│  确认销毁 (输入 yes)                 │
│  按依赖关系逆序删除资源              │
│  清理 terraform.tfstate             │
└─────────────────────────────────────┘
```

---

## ⚙️ 配置说明

### 认证配置

| 变量 | 描述 | 必填 | 敏感 |
|------|------|------|------|
| `secret_id` | 腾讯云 API SecretId | ✅ | ✅ |
| `secret_key` | 腾讯云 API SecretKey | ✅ | ✅ |
| `region` | 地域 (如 ap-singapore) | ✅ | ❌ |

### 网络配置

| 变量 | 描述 | 默认值 |
|------|------|--------|
| `vpc_cidr` | VPC 网段 | `10.0.0.0/16` |
| `subnet_cidrs` | 子网网段列表 | `["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]` |

### 可用区配置

| 变量 | 描述 | 默认值 |
|------|------|--------|
| `availability_zone_mode` | 可用区分配模式 | `single` |
| `specified_availability_zones` | 指定可用区列表 | `[]` |

**可用区分配模式详解**：

| 模式 | 说明 | 适用场景 |
|------|------|----------|
| `single` | 所有实例在同一可用区 | 开发测试、简单场景 |
| `round_robin` | 轮询分布到多个可用区 | **生产环境推荐**、高可用部署 |
| `random` | 随机分布到多个可用区 | 分散部署 |
| `specified` | 仅使用指定的可用区 | 精确控制、合规要求 |

### 实例配置

| 变量 | 描述 | 默认值 | 可选值 |
|------|------|--------|--------|
| `instance_count` | 实例数量 | `1` | 1-100 |
| `os_type` | 操作系统 | `centos` | centos, ubuntu |
| `cpu_core_count` | CPU 核心数 | `2` | 1, 2, 4, 8, 16... |
| `memory_size` | 内存 (GB) | `4` | 1, 2, 4, 8, 16... |
| `instance_charge_type` | 计费模式 | `POSTPAID_BY_HOUR` | POSTPAID_BY_HOUR, PREPAID |

### 磁盘配置

| 变量 | 描述 | 默认值 | 可选值 |
|------|------|--------|--------|
| `system_disk_type` | 系统盘类型 | `CLOUD_PREMIUM` | CLOUD_PREMIUM, CLOUD_SSD, CLOUD_BSSD, CLOUD_HSSD |
| `system_disk_size` | 系统盘大小 (GB) | `50` | 50-1000 |
| `create_data_disk` | 是否创建数据盘 | `false` | true, false |
| `data_disk_size` | 数据盘大小 (GB) | `100` | 10-16000 |

**磁盘类型说明**：

| 类型 | 名称 | IOPS | 适用场景 |
|------|------|------|----------|
| `CLOUD_PREMIUM` | 高性能云硬盘 | 基础 | 中小型数据库、Web 服务器 |
| `CLOUD_SSD` | SSD 云硬盘 | 高 | 中大型数据库、核心业务 |
| `CLOUD_BSSD` | 通用型 SSD | 中高 | 通用工作负载 |
| `CLOUD_HSSD` | 增强型 SSD | 极高 | 高性能数据库、SAP HANA |

### 网络配置

| 变量 | 描述 | 默认值 |
|------|------|--------|
| `allocate_public_ip` | 是否分配公网 IP | `true` |
| `internet_max_bandwidth_out` | 出带宽上限 (Mbps) | `10` |
| `internet_charge_type` | 网络计费模式 | `TRAFFIC_POSTPAID_BY_HOUR` |
| `create_eip` | 是否创建弹性 IP | `false` |

---

## 📝 使用示例

### 示例 1: 创建单台 CVM (最小配置)

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-guangzhou"

instance_count    = 1
instance_password = "YourPassword@123"
```

### 示例 2: 批量创建 3 台 CVM (单可用区)

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-singapore"

# 批量创建 3 台
instance_count = 3

# 单可用区模式 (默认)
availability_zone_mode = "single"

# 实例配置
os_type        = "centos"
cpu_core_count = 2
memory_size    = 4

instance_password = "YourPassword@123"
```

**执行后输出**：
```
============================================
腾讯云 CVM 实例创建完成！
============================================
实例数量: 3
地域: ap-singapore
可用区模式: single
使用的可用区: ap-singapore-1

实例列表:
1. demo-cvm-1 | ins-xxx1 | 可用区: ap-singapore-1 | 内网: 10.0.1.10 | 公网: 1.2.3.4
2. demo-cvm-2 | ins-xxx2 | 可用区: ap-singapore-1 | 内网: 10.0.1.11 | 公网: 1.2.3.5
3. demo-cvm-3 | ins-xxx3 | 可用区: ap-singapore-1 | 内网: 10.0.1.12 | 公网: 1.2.3.6
============================================
```

### 示例 3: 批量创建 + 多可用区轮询分布 (高可用)

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-singapore"

# 批量创建 6 台
instance_count = 6

# 轮询分布到多个可用区 (高可用推荐)
availability_zone_mode = "round_robin"

instance_password = "YourPassword@123"
```

**执行后输出**：
```
============================================
腾讯云 CVM 实例创建完成！
============================================
实例数量: 6
地域: ap-singapore
可用区模式: round_robin
使用的可用区: ap-singapore-1, ap-singapore-2, ap-singapore-3

实例列表:
1. demo-cvm-1 | ins-xxx1 | 可用区: ap-singapore-1 | 内网: 10.0.1.10 | 公网: 1.2.3.4
2. demo-cvm-2 | ins-xxx2 | 可用区: ap-singapore-2 | 内网: 10.0.2.10 | 公网: 1.2.3.5
3. demo-cvm-3 | ins-xxx3 | 可用区: ap-singapore-3 | 内网: 10.0.3.10 | 公网: 1.2.3.6
4. demo-cvm-4 | ins-xxx4 | 可用区: ap-singapore-1 | 内网: 10.0.1.11 | 公网: 1.2.3.7
5. demo-cvm-5 | ins-xxx5 | 可用区: ap-singapore-2 | 内网: 10.0.2.11 | 公网: 1.2.3.8
6. demo-cvm-6 | ins-xxx6 | 可用区: ap-singapore-3 | 内网: 10.0.3.11 | 公网: 1.2.3.9
============================================

可用区分布统计:
ap-singapore-1: 2 台
ap-singapore-2: 2 台
ap-singapore-3: 2 台
```

### 示例 4: 指定特定可用区

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-guangzhou"

instance_count = 4

# 只使用指定的两个可用区
availability_zone_mode       = "specified"
specified_availability_zones = ["ap-guangzhou-3", "ap-guangzhou-6"]

instance_password = "YourPassword@123"
```

### 示例 5: 高配实例 + 数据盘 + EIP + SSH密钥

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-beijing"

# 批量创建 5 台高配实例
instance_count         = 5
availability_zone_mode = "round_robin"

# 实例配置
os_type        = "ubuntu"
cpu_core_count = 4
memory_size    = 8

# SSD 系统盘
system_disk_type = "CLOUD_SSD"
system_disk_size = 100

# 每台都挂载数据盘
create_data_disk  = true
data_disk_type    = "CLOUD_SSD"
data_disk_size    = 200
data_disk_encrypt = true

# 使用弹性 IP (替代实例公网IP)
allocate_public_ip = false
create_eip         = true
eip_bandwidth      = 20

# SSH 密钥登录 (更安全)
create_key_pair = true
ssh_public_key  = "ssh-rsa AAAAB3NzaC1yc2EAAA... your-email@example.com"

# 定时快照 (应用到所有实例)
create_snapshot_policy   = true
snapshot_repeat_weekdays = [1, 3, 5]  # 周一、三、五
snapshot_repeat_hours    = [3]        # 凌晨3点
snapshot_retention_days  = 7          # 保留7天
```

### 示例 6: 包年包月批量创建

```hcl
# terraform.tfvars
secret_id  = "your-secret-id"
secret_key = "your-secret-key"
region     = "ap-shanghai"

instance_count = 10

# 包年包月计费
instance_charge_type = "PREPAID"
prepaid_period       = 1                          # 购买1个月
prepaid_renew_flag   = "NOTIFY_AND_AUTO_RENEW"    # 自动续费

instance_password = "YourPassword@123"
```

---

## 🔐 安全建议

### 1. 保护敏感信息

```bash
# 将敏感文件添加到 .gitignore
echo "terraform.tfvars" >> .gitignore
echo "*.tfstate*" >> .gitignore
echo ".terraform/" >> .gitignore
```

### 2. 使用环境变量

```bash
# 设置环境变量 (推荐)
export TF_VAR_secret_id="your-secret-id"
export TF_VAR_secret_key="your-secret-key"
export TF_VAR_instance_password="YourPassword@123"

# 然后执行 terraform 命令时会自动读取
terraform apply
```

### 3. 使用腾讯云 CAM 子账号

建议为 Terraform 创建专用子账号，仅授予必要权限：

```
# 推荐权限策略
- QcloudCVMFullAccess       # CVM 完全访问
- QcloudVPCFullAccess       # VPC 完全访问
- QcloudCBSFullAccess       # 云硬盘完全访问
- QcloudCLBFullAccess       # 负载均衡 (如需要)
```

### 4. 启用远程状态存储

```hcl
# 在 main.tf 中添加后端配置
terraform {
  backend "cos" {
    region = "ap-guangzhou"
    bucket = "your-terraform-state-bucket"
    prefix = "cvm-demo"
    encrypt = true
  }
}
```

---

## 📚 常用命令

### 基础命令

```bash
# 格式化代码
terraform fmt

# 验证配置语法
terraform validate

# 查看当前状态
terraform show

# 刷新状态 (同步云上实际状态)
terraform refresh
```

### 输出查看命令

```bash
# 查看所有输出
terraform output

# 查看格式化汇总
terraform output quick_view

# 查看所有公网IP
terraform output public_ips

# 查看实例详情
terraform output instances_summary

# 查看可用区分布
terraform output zone_distribution_stats

# 查看SSH连接命令
terraform output ssh_connection_commands
```

### 资源管理命令

```bash
# 只创建特定资源
terraform apply -target=tencentcloud_instance.demo_cvm

# 只销毁第3台实例
terraform destroy -target=tencentcloud_instance.demo_cvm[2]

# 导入已有资源
terraform import tencentcloud_instance.demo_cvm[0] ins-xxxxxx

# 移除资源但不删除
terraform state rm tencentcloud_instance.demo_cvm[0]
```

---

## ❓ 常见问题 FAQ

### Q1: 如何修改已创建实例的数量？

修改 `instance_count` 后执行 `terraform apply`：
- **增加数量**：会创建新实例
- **减少数量**：会销毁多余的实例（从最后一台开始）

### Q2: 批量创建时如何确保实例名称不重复？

程序会自动为每台实例添加序号：
- 单台时：`demo-cvm`
- 多台时：`demo-cvm-1`, `demo-cvm-2`, `demo-cvm-3` ...

### Q3: 如何只销毁部分实例？

```bash
# 销毁第 3 台实例 (索引从0开始)
terraform destroy -target=tencentcloud_instance.demo_cvm[2]
```

### Q4: 如何查看某个地域有哪些可用区？

```bash
# 执行 plan 后查看输出
terraform plan
terraform output all_availability_zones
```

### Q5: 报错 "availability_zone conflicts with filter" 怎么办？

这是 Provider 版本兼容问题，代码已处理。如仍报错，请确保使用最新代码。

### Q6: 如何切换操作系统？

修改 `os_type` 变量：
```hcl
os_type = "ubuntu"  # 或 "centos"
```
注意：修改后会**重建实例**，数据会丢失！

### Q7: 如何给实例设置自定义初始化脚本？

修改 `user_data` 变量：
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

## 🔗 相关链接

- [腾讯云 Terraform Provider 文档](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs)
- [腾讯云 CVM 产品文档](https://cloud.tencent.com/document/product/213)
- [腾讯云地域和可用区](https://cloud.tencent.com/document/product/213/6091)
- [Terraform 官方文档](https://www.terraform.io/docs)
- [Terraform 最佳实践](https://www.terraform.io/docs/cloud/guides/recommended-practices)

---

## 📄 许可证

MIT License

---

## 📞 支持

如有问题，请联系腾讯云技术支持或提交工单。
