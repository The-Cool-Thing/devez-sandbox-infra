output "ecr_repo_urls" {
  description = "Function name to ECR repo URL."
  value       = { for fn, m in module.ecr : fn => m.repository_url }
}

output "lambda_function_names" {
  description = "Function name to Lambda name."
  value       = { for fn, m in module.lambda : fn => m.function_name }
}