output "control_plane_public_ip" {
  description = "Public IP of the Kubernetes control-plane node."
  value       = aws_instance.control_plane.public_ip
}

output "worker_public_ip" {
  description = "Public IP of the Kubernetes worker node."
  value       = aws_instance.worker.public_ip
}

output "ssh_private_key_path" {
  description = "Private key path used by Ansible and optional SSH access."
  value       = local.effective_ssh_private_key_path
}

output "s3_website_endpoint" {
  description = "HTTP S3 static website endpoint."
  value       = "http://${aws_s3_bucket_website_configuration.frontend.website_endpoint}"
}

output "nlb_dns_name" {
  description = "DNS name of the NLB created by AWS Load Balancer Controller for ingress-nginx."
  value       = trimspace(data.local_file.nlb_dns_name.content)
}

output "test_api_book_url" {
  description = "Book service test URL."
  value       = "http://${trimspace(data.local_file.nlb_dns_name.content)}/book"
}

output "test_api_reader_url" {
  description = "Reader service test URL."
  value       = "http://${trimspace(data.local_file.nlb_dns_name.content)}/reader"
}

output "test_api_order_url" {
  description = "Order service test URL."
  value       = "http://${trimspace(data.local_file.nlb_dns_name.content)}/order"
}
