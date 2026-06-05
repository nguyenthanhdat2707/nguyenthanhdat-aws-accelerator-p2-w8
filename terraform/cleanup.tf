resource "null_resource" "aws_lbc_cleanup" {
  triggers = {
    aws_region  = var.aws_region
    vpc_id      = aws_vpc.this.id
    script_path = abspath("${path.module}/scripts/cleanup-aws-lbc.sh")
  }

  provisioner "local-exec" {
    when        = destroy
    interpreter = ["/bin/bash", "-c"]
    command     = "/bin/bash '${self.triggers.script_path}' '${self.triggers.aws_region}' '${self.triggers.vpc_id}'"
  }

  depends_on = [
    aws_internet_gateway.this,
    aws_subnet.public
  ]
}
