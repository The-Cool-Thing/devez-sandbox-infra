output "ecr_repo_urls" {
  description = "Function name to ECR repo URL."
  value       = { for fn, m in module.ecr : fn => m.repository_url }
}

output "lambda_function_names" {
  description = "Function name to Lambda name."
  value       = { for fn, m in module.lambda : fn => m.function_name }
}

output "api_url" {
  description = "Base URL of the API."
  value       = module.api.api_url
}

output "ci_role_arn" {
  description = "Set as AWS_DEPLOY_ROLE_ARN in the app repo's GitHub settings."
  value       = module.ci.role_arn
}