# Mini Book Hub AWS Lab

This repo builds a complete AWS lab without EKS. Terraform creates the AWS infrastructure, writes an Ansible inventory, then runs Ansible automatically to bootstrap a self-managed Kubernetes cluster on EC2.

## Architecture

Browser -> S3 static website over HTTP

Frontend JavaScript -> `http://<NLB-DNS>/book`, `/reader`, `/order`

NLB -> `ingress-nginx-controller` Service -> ingress-nginx Pod -> Ingress rules -> backend ClusterIP Services -> backend Pods

Important constraints:

- No EKS
- No ALB
- No CloudFront
- Only 1 control-plane EC2 and 1 worker EC2
- Only ingress-nginx is exposed by the NLB
- Backend services are `ClusterIP` only
- HTTP only

## Prerequisites

- AWS credentials configured locally for Terraform
- Terraform installed
- Ansible installed
- SSH key available if you disable the generated lab key
- Optional: kubectl for local debugging

By default Terraform generates a lab SSH key under `terraform/.generated/` and uses it for Ansible.

To use your own key instead, set:

```hcl
generate_ssh_key     = false
public_key_path      = "~/.ssh/id_ed25519.pub"
ssh_private_key_path = "~/.ssh/id_ed25519"
```

Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars` if you want to adjust key paths, region, or SSH CIDR.

This lab intentionally makes the S3 website publicly readable over HTTP. Your AWS account-level S3 Block Public Access settings must allow this lab bucket policy.

## Deploy

```bash
cd terraform
terraform init
terraform apply
```

After apply finishes, Terraform outputs:

- `control_plane_public_ip`
- `worker_public_ip`
- `ssh_private_key_path`
- `s3_website_endpoint`
- `nlb_dns_name`
- `test_api_book_url`
- `test_api_reader_url`
- `test_api_order_url`

## Test Frontend

Open the Terraform output:

```text
s3_website_endpoint
```

The page has three buttons: Load Books, Load Readers, and Load Orders.

## Test API

```bash
curl http://<NLB-DNS>/book
curl http://<NLB-DNS>/reader
curl http://<NLB-DNS>/order
```

## Debug Kubernetes

SSH to the control-plane node:

```bash
ssh -i <ssh_private_key_path> ubuntu@<control_plane_public_ip>
```

Then run:

```bash
kubectl get nodes
kubectl get pods -A
kubectl get svc -A
kubectl get ingress -A
kubectl get endpointslice -A
kubectl logs -n ingress-nginx deploy/ingress-nginx-controller
kubectl logs -n kube-system deploy/aws-load-balancer-controller
```

Useful checks:

```bash
kubectl -n ingress-nginx get svc ingress-nginx-controller
kubectl -n mini-book-hub get deploy,svc,ingress,hpa
```

## Destroy

```bash
cd terraform
terraform destroy
```

The Terraform destroy path runs a local AWS CLI cleanup before deleting the VPC network. This removes NLB, target groups, and security groups created by AWS Load Balancer Controller outside Terraform state.

## Notes

- Backend images are built on the control-plane node and pushed to a local registry at `<control-plane-private-ip>:5000`.
- Both Kubernetes nodes trust that local registry through containerd config.
- The frontend is rendered by Ansible after the NLB DNS is available, then uploaded to the S3 website bucket.
- The optional HPA manifest is included for the book service. It can be created without metrics-server, but it needs metrics-server to actively scale.

## References

- Kubernetes kubeadm package repository: https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/
- AWS Load Balancer Controller Helm install: https://docs.aws.amazon.com/eks/latest/userguide/lbc-helm.html
- AWS Load Balancer Controller NLB annotations: https://docs.aws.amazon.com/eks/latest/userguide/network-load-balancing.html
- ingress-nginx Helm install: https://kubernetes.github.io/ingress-nginx/deploy/
