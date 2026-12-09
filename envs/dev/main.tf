locals {
  cfg = yamldecode(file("${path.module}/devez.yaml"))
}

provider "aws" {
  region = local.cfg.aws.region

  # Safety: refuses to run if your AWS login points at any other account.
  allowed_account_ids = [local.cfg.aws.account_id]

  default_tags {
    tags = {
      app        = local.cfg.app
      env        = local.cfg.env
      managed_by = "devez"
    }
  }
}

# One ECR repo per function in devez.yaml.
module "ecr" {
  source   = "git::https://github.com/The-Cool-Thing/devez-modules.git//modules/ecr-repo?ref=v0.1.0"
  for_each = local.cfg.functions

  app  = local.cfg.app
  env  = local.cfg.env
  name = each.value.image

  # dev only: lets you tear down repos that still hold images.
  force_delete = local.cfg.env == "dev"
}

# One lambda per function in devez.yaml.
module "lambda" {
  source   = "git::https://github.com/The-Cool-Thing/devez-modules.git//modules/lambda-function?ref=v0.8.0"
  for_each = local.cfg.functions

  app                 = local.cfg.app
  env                 = local.cfg.env
  name                = each.key
  initial_image_uri   = module.placeholder.image_uri # new Lambdas start from the placeholder; CI ships the real code
  memory              = try(each.value.memory, 256)
  timeout             = try(each.value.timeout, 10)
  env_vars            = try(each.value.env_vars, {})
}

# Public API: all routes, throttling and WAF.
module "api" {
  source = "git::https://github.com/The-Cool-Thing/devez-modules.git//modules/api?ref=v0.6.0"

  app = local.cfg.app
  env = local.cfg.env

  routes = {
    for fn, f in local.cfg.functions : fn => {
      route            = f.route
      function_name    = module.lambda[fn].function_name
      alias_name       = module.lambda[fn].alias_name
      alias_invoke_arn = module.lambda[fn].alias_invoke_arn
      throttle         = try(f.throttle, null)
    }
  }

  throttle = try(local.cfg.api.throttle, null)
  waf      = try(local.cfg.api.waf, null)
}

# Lets the app repo deploy code from GitHub Actions. No stored AWS keys.
module "ci" {
  source = "git::https://github.com/The-Cool-Thing/devez-modules.git//modules/ci-role?ref=v0.5.0"

  app                  = local.cfg.app
  env                  = local.cfg.env
  github_repository    = "The-Cool-Thing/devez-sandbox-app"
  github_owner_id      = 189529513
  github_repository_id = 1488852547
}


# Image every new Lambda starts with, until CI deploys the real code. One per AWS account.
module "placeholder" {
  source = "git::https://github.com/The-Cool-Thing/devez-modules.git//modules/placeholder?ref=v0.7.0"
}