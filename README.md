# devez-sandbox-infra

Infrastructure for the **sandbox** app, deployed to the `devez-sandbox` AWS account (`913039436764`). Used to test devEZ modules before real apps use them.

It uses modules from [devez-modules](https://github.com/The-Cool-Thing/devez-modules), pinned to a version tag.

## Layout

```
envs/
  dev/
    devez.yaml     ← what the app needs. Edit this.
    main.tf        ← reads devez.yaml, calls the modules
    versions.tf    ← OpenTofu/provider versions + where state is stored
    outputs.tf     ← values printed after apply (e.g. ECR URLs)
```

`prd/` will be added the same way.

## State

Stored in S3 bucket `devez-tfstate-913039436764`, key `<env>/terraform.tfstate`. Versioning is on, and locking uses `use_lockfile`.

## Run it

```bash
aws sso login --profile devez-sandbox
export AWS_PROFILE=devez-sandbox

cd envs/dev
tofu init
tofu plan
tofu apply
```

The provider has `allowed_account_ids` set from `devez.yaml`, so it refuses to run against any other account.

## Changing things

1. Edit `envs/<env>/devez.yaml`.
2. Validate it against the schema in devez-modules (`schema/v1/devez.schema.json`).
3. `tofu plan`, check the output, then `tofu apply`.

To upgrade a module, change `?ref=vX.Y.Z` in `main.tf`. Do `dev` first.
