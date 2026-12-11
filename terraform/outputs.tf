data "aws_caller_identity" "current" {}

output "deployment_identity" {
  description = "Authenticated AWS identity"
  value       = data.aws_caller_identity.current.arn
}

output "vpc_id" {
  value = aws_vpc.hrms.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "availability_zones" {
  value = aws_subnet.public[*].availability_zone
}
