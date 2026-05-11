base = {
  project                   = "github-assume-role"
  environment               = "production"
  owner_team                = "sre"
  stage_account_id          = "" #account id for stage
  sharedservices_account_id = "" #account id for sharedservices
  prod_account_id           = "" #account id for prod
}

role = {
  terraform_role_name      = "atlantis-role"
  sharedservices_role_name = "sharedservices-role"

}

policy = {
  policy_name = "terraform_policy_assumerole_policy"
  path        = "/"
  description = "policy for terraform to provision resources"
}