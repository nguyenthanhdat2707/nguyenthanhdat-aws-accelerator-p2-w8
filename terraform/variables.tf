variable "aws_region" {
  description = "AWS region for the lab."
  type        = string
  default     = "ap-southeast-1"
}

variable "availability_zone" {
  description = "Optional AZ for the single public subnet. Defaults to the first available AZ."
  type        = string
  default     = null
}

variable "project_name" {
  description = "Name prefix for lab resources."
  type        = string
  default     = "mini-book-hub"
}

variable "cluster_name" {
  description = "Kubernetes cluster name used by kubeadm and AWS Load Balancer Controller."
  type        = string
  default     = "mini-book-hub-lab"
}

variable "vpc_cidr" {
  description = "CIDR block for the lab VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the single public subnet."
  type        = string
  default     = "10.20.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance type for both Kubernetes nodes."
  type        = string
  default     = "t3.medium"
}

variable "create_key_pair" {
  description = "Create an EC2 key pair. Set false to use an existing key_name."
  type        = bool
  default     = true
}

variable "generate_ssh_key" {
  description = "Generate a lab SSH key in terraform/.generated. Set false to use public_key_path and ssh_private_key_path."
  type        = bool
  default     = true
}

variable "key_name" {
  description = "Existing EC2 key pair name when create_key_pair is false."
  type        = string
  default     = null
}

variable "public_key_path" {
  description = "Local SSH public key path used when create_key_pair is true and generate_ssh_key is false."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ssh_private_key_path" {
  description = "Local SSH private key path used by Ansible when generate_ssh_key is false."
  type        = string
  default     = "~/.ssh/id_ed25519"
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to SSH to the EC2 nodes."
  type        = string
  default     = "0.0.0.0/0"
}

variable "ansible_user" {
  description = "SSH user for the selected AMI."
  type        = string
  default     = "ubuntu"
}

variable "kubernetes_minor_version" {
  description = "Kubernetes apt repository minor version."
  type        = string
  default     = "v1.36"
}

variable "aws_lbc_chart_version" {
  description = "AWS Load Balancer Controller Helm chart version."
  type        = string
  default     = "1.14.0"
}

variable "backend_image_tag" {
  description = "Tag used for locally built backend images."
  type        = string
  default     = "lab"
}

variable "s3_force_destroy" {
  description = "Delete all objects in the frontend bucket during terraform destroy."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Extra tags applied to AWS resources."
  type        = map(string)
  default     = {}
}
