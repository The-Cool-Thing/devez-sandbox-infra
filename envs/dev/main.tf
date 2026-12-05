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
