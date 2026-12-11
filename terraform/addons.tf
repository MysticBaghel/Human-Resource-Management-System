resource "aws_eks_addon" "pod_identity" {
  cluster_name  = aws_eks_cluster.hrms.name
  addon_name    = "eks-pod-identity-agent"
  addon_version = "v1.5.0-eksbuild.3"

  depends_on = [aws_eks_node_group.hrms]
}

resource "aws_iam_role" "ebs_csi" {
  name = "${var.project_name}-ebs-csi"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "pods.eks.amazonaws.com"
      }
      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ebs_csi" {
  role       = aws_iam_role.ebs_csi.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}

resource "aws_eks_addon" "ebs_csi" {
  cluster_name  = aws_eks_cluster.hrms.name
  addon_name    = "aws-ebs-csi-driver"
  addon_version = "v1.69.0-eksbuild.1"

  pod_identity_association {
    role_arn        = aws_iam_role.ebs_csi.arn
    service_account = "ebs-csi-controller-sa"
  }

  depends_on = [
    aws_eks_addon.pod_identity,
    aws_iam_role_policy_attachment.ebs_csi
  ]
}

resource "aws_eks_addon" "vpc_cni" {
  cluster_name  = aws_eks_cluster.hrms.name
  addon_name    = "vpc-cni"
  addon_version = "v1.23.3-eksbuild.3"

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  configuration_values = jsonencode({
    enableNetworkPolicy = "true"
  })

  depends_on = [
    aws_iam_role_policy_attachment.eks_nodes
  ]
}
