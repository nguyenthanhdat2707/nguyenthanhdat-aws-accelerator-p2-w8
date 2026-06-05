data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_key_pair" "lab" {
  count      = var.create_key_pair ? 1 : 0
  key_name   = coalesce(var.key_name, "${var.project_name}-${random_id.suffix.hex}")
  public_key = var.generate_ssh_key ? tls_private_key.lab[0].public_key_openssh : file(pathexpand(var.public_key_path))

  tags = merge(local.common_tags, {
    Name = coalesce(var.key_name, "${var.project_name}-${random_id.suffix.hex}")
  })
}

resource "tls_private_key" "lab" {
  count     = var.create_key_pair && var.generate_ssh_key ? 1 : 0
  algorithm = "ED25519"
}

resource "local_sensitive_file" "lab_private_key" {
  count           = var.create_key_pair && var.generate_ssh_key ? 1 : 0
  filename        = local.generated_private_key_path
  content         = tls_private_key.lab[0].private_key_openssh
  file_permission = "0600"

  depends_on = [null_resource.generated_dir]
}

resource "aws_instance" "control_plane" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.nodes.id]
  associate_public_ip_address = true
  key_name                    = local.key_pair_name
  iam_instance_profile        = aws_iam_instance_profile.nodes.name

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  tags = merge(local.common_tags, local.cluster_tag, {
    Name = "${var.project_name}-control-plane"
    Role = "control-plane"
  })

  depends_on = [
    aws_internet_gateway.this,
    null_resource.aws_lbc_cleanup
  ]
}

resource "aws_instance" "worker" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.nodes.id]
  associate_public_ip_address = true
  key_name                    = local.key_pair_name
  iam_instance_profile        = aws_iam_instance_profile.nodes.name

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  tags = merge(local.common_tags, local.cluster_tag, {
    Name = "${var.project_name}-worker"
    Role = "worker"
  })

  depends_on = [
    aws_internet_gateway.this,
    null_resource.aws_lbc_cleanup
  ]
}
