#!/usr/bin/env bash
set -euo pipefail

REGION="${1:?region is required}"
VPC_ID="${2:?vpc id is required}"

log() {
  printf '[cleanup-aws-lbc] %s\n' "$*"
}

aws_cli() {
  aws --region "$REGION" "$@"
}

read_words() {
  tr '\t' '\n' | sed '/^$/d' || true
}

log "cleaning AWS Load Balancer Controller resources in ${VPC_ID}"

mapfile -t lb_arns < <(
  aws_cli elbv2 describe-load-balancers \
    --query "LoadBalancers[?VpcId=='${VPC_ID}'].LoadBalancerArn" \
    --output text | read_words
)

for lb_arn in "${lb_arns[@]}"; do
  log "deleting load balancer ${lb_arn}"
  aws_cli elbv2 delete-load-balancer --load-balancer-arn "$lb_arn" || true
done

if ((${#lb_arns[@]} > 0)); then
  for _ in {1..60}; do
    remaining_lbs="$(
      aws_cli elbv2 describe-load-balancers \
        --query "LoadBalancers[?VpcId=='${VPC_ID}'].LoadBalancerArn" \
        --output text | xargs || true
    )"

    if [[ -z "$remaining_lbs" || "$remaining_lbs" == "None" ]]; then
      log "load balancers deleted"
      break
    fi

    log "waiting for load balancers to disappear"
    sleep 10
  done
fi

for _ in {1..30}; do
  mapfile -t tg_arns < <(
    aws_cli elbv2 describe-target-groups \
      --query "TargetGroups[?VpcId=='${VPC_ID}'].TargetGroupArn" \
      --output text | read_words
  )

  if ((${#tg_arns[@]} == 0)); then
    log "target groups deleted"
    break
  fi

  for tg_arn in "${tg_arns[@]}"; do
    log "deleting target group ${tg_arn}"
    aws_cli elbv2 delete-target-group --target-group-arn "$tg_arn" || true
  done

  sleep 10
done

for _ in {1..30}; do
  mapfile -t sg_ids < <(
    aws_cli ec2 describe-security-groups \
      --filters "Name=vpc-id,Values=${VPC_ID}" \
      --query "SecurityGroups[?starts_with(GroupName, 'k8s-') || contains(Description, '[k8s]')].GroupId" \
      --output text | read_words
  )

  if ((${#sg_ids[@]} == 0)); then
    log "load balancer security groups deleted"
    break
  fi

  for sg_id in "${sg_ids[@]}"; do
    log "deleting security group ${sg_id}"
    aws_cli ec2 delete-security-group --group-id "$sg_id" || true
  done

  sleep 10
done

log "remaining network interfaces in ${VPC_ID}:"
aws_cli ec2 describe-network-interfaces \
  --filters "Name=vpc-id,Values=${VPC_ID}" \
  --query "NetworkInterfaces[].{Id:NetworkInterfaceId,Type:InterfaceType,Status:Status,Description:Description}" \
  --output table || true

log "cleanup complete"
