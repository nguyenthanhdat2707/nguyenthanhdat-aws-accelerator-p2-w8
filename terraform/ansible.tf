resource "local_file" "ansible_inventory" {
  filename        = local.ansible_inventory_path
  file_permission = "0600"

  content = templatefile("${local.ansible_dir}/inventory.tpl", {
    ansible_user              = var.ansible_user
    ssh_private_key_path      = local.effective_ssh_private_key_path
    control_plane_public      = aws_instance.control_plane.public_ip
    control_plane_private     = aws_instance.control_plane.private_ip
    control_plane_instance_id = aws_instance.control_plane.id
    worker_public             = aws_instance.worker.public_ip
    worker_private            = aws_instance.worker.private_ip
    worker_instance_id        = aws_instance.worker.id
    aws_region                = var.aws_region
    availability_zone         = local.selected_az
    cluster_name              = var.cluster_name
    vpc_id                    = aws_vpc.this.id
    s3_bucket                 = aws_s3_bucket.frontend.bucket
    s3_website_endpoint       = "http://${aws_s3_bucket_website_configuration.frontend.website_endpoint}"
    terraform_dir             = abspath(path.module)
    kubernetes_minor          = var.kubernetes_minor_version
    aws_lbc_chart_version     = var.aws_lbc_chart_version
    backend_image_tag         = var.backend_image_tag
  })

  depends_on = [
    null_resource.generated_dir,
    local_sensitive_file.lab_private_key
  ]
}

resource "null_resource" "ansible" {
  triggers = {
    control_plane_id = aws_instance.control_plane.id
    worker_id        = aws_instance.worker.id
    inventory_hash   = local_file.ansible_inventory.content_sha1
    deployment_hash  = local.deployment_hash
    inventory_path   = local_file.ansible_inventory.filename
    ansible_dir      = local.ansible_dir
  }

  provisioner "local-exec" {
    working_dir = path.module
    interpreter = ["/bin/bash", "-c"]
    command     = <<-EOT
      set -euo pipefail
      ANSIBLE_CONFIG="${local.ansible_dir}/ansible.cfg" ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i "${local_file.ansible_inventory.filename}" "${local.ansible_dir}/playbook.yml"
    EOT
  }

  depends_on = [
    aws_instance.control_plane,
    aws_instance.worker,
    aws_internet_gateway.this,
    aws_iam_role_policy_attachment.aws_lbc,
    aws_iam_role_policy.frontend_s3_upload,
    aws_route_table_association.public,
    local_file.ansible_inventory
  ]
}

data "local_file" "nlb_dns_name" {
  filename   = "${local.generated_dir}/nlb_dns_name.txt"
  depends_on = [null_resource.ansible]
}
