resource "aws_iam_role" "nodes" {
  name = "${var.project_name}-nodes-${random_id.suffix.hex}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-nodes-role"
  })
}

resource "aws_iam_instance_profile" "nodes" {
  name = "${var.project_name}-nodes-${random_id.suffix.hex}"
  role = aws_iam_role.nodes.name

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-nodes-profile"
  })
}

resource "aws_iam_policy" "aws_lbc" {
  name        = "${var.project_name}-aws-lbc-${random_id.suffix.hex}"
  description = "IAM policy for AWS Load Balancer Controller in the self-managed lab"
  policy      = file("${path.module}/aws-load-balancer-controller-iam-policy.json")

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-aws-lbc-policy"
  })
}

resource "aws_iam_role_policy_attachment" "aws_lbc" {
  role       = aws_iam_role.nodes.name
  policy_arn = aws_iam_policy.aws_lbc.arn
}

resource "aws_iam_role_policy" "frontend_s3_upload" {
  name = "${var.project_name}-frontend-s3-upload"
  role = aws_iam_role.nodes.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = aws_s3_bucket.frontend.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:PutObjectAcl"
        ]
        Resource = "${aws_s3_bucket.frontend.arn}/*"
      }
    ]
  })
}
