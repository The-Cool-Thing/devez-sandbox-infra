output "ecr_repo_urls" {
  description = "Function name to ECR repo URL."
  value       = { for fn, m in module.ecr : fn => m.repository_url }
}
