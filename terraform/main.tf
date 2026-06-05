data "aws_availability_zones" "available" {
  state = "available"
}

resource "random_id" "suffix" {
  byte_length = 4
}

locals {
  selected_az                    = coalesce(var.availability_zone, data.aws_availability_zones.available.names[0])
  key_pair_name                  = var.create_key_pair ? aws_key_pair.lab[0].key_name : var.key_name
  generated_dir                  = abspath("${path.module}/.generated")
  ansible_dir                    = abspath("${path.module}/../ansible")
  ansible_inventory_path         = "${local.ansible_dir}/inventory.ini"
  generated_private_key_path     = "${local.generated_dir}/${var.project_name}-${random_id.suffix.hex}.pem"
  effective_ssh_private_key_path = var.create_key_pair && var.generate_ssh_key ? local.generated_private_key_path : pathexpand(var.ssh_private_key_path)

  cluster_tag = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }

  common_tags = merge(var.tags, {
    Project = var.project_name
    Lab     = "xbrain-w8"
  })

  ansible_files  = [for f in fileset("${path.module}/../ansible", "**") : f if f != "inventory.ini"]
  k8s_files      = fileset("${path.module}/../k8s", "**")
  backend_files  = fileset("${path.module}/../backend", "**")
  frontend_files = fileset("${path.module}/../frontend", "**")

  deployment_hash = sha1(join("", concat(
    [for f in local.ansible_files : filesha1("${path.module}/../ansible/${f}")],
    [for f in local.k8s_files : filesha1("${path.module}/../k8s/${f}")],
    [for f in local.backend_files : filesha1("${path.module}/../backend/${f}")],
    [for f in local.frontend_files : filesha1("${path.module}/../frontend/${f}")]
  )))
}

resource "null_resource" "generated_dir" {
  provisioner "local-exec" {
    command     = "mkdir -p '${local.generated_dir}'"
    interpreter = ["/bin/bash", "-c"]
  }
}
