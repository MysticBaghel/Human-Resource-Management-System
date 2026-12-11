output "cluster_name" {
  value = aws_eks_cluster.hrms.name
}

output "cluster_endpoint" {
  value = aws_eks_cluster.hrms.endpoint
}

output "node_group_name" {
  value = aws_eks_node_group.hrms.node_group_name
}
