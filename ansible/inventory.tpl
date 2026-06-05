[control_plane]
control-plane ansible_host=${control_plane_public} private_ip=${control_plane_private} instance_id=${control_plane_instance_id} availability_zone=${availability_zone}

[workers]
worker ansible_host=${worker_public} private_ip=${worker_private} instance_id=${worker_instance_id} availability_zone=${availability_zone}

[k8s_nodes:children]
control_plane
workers

[all:vars]
ansible_user=${ansible_user}
ansible_ssh_private_key_file=${ssh_private_key_path}
ansible_python_interpreter=/usr/bin/python3
aws_region=${aws_region}
cluster_name=${cluster_name}
vpc_id=${vpc_id}
s3_bucket=${s3_bucket}
s3_website_endpoint=${s3_website_endpoint}
terraform_dir=${terraform_dir}
kubernetes_minor_version=${kubernetes_minor}
aws_lbc_chart_version=${aws_lbc_chart_version}
backend_image_tag=${backend_image_tag}
registry_host=${control_plane_private}:5000
control_plane_private_ip=${control_plane_private}
