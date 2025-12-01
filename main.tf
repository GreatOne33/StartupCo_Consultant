terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Creating Strong Password Policy for the Organization
resource "aws_iam_account_password_policy" "startupco_StrongPass_Policy" {
  minimum_password_length = 14
  require_lowercase_characters = true
  require_uppercase_characters = true
  require_numbers = true
  require_symbols = true
  password_reuse_prevention = 7
  max_password_age = 90
  allow_users_to_change_password = true
  hard_expiry = false 
}

# Create Random Password Generator
resource "random_password" "sCo_passwords" {
  for_each = local.all_users_map
  length = 14
  special = true
  override_special = "_%@$"
  min_special = 2
  min_upper = 2
  min_numeric = 2
}

# Create a Dedicated Secret for each User's Temporary Password
resource "aws_secretsmanager_secret" "sCo_passwords" {
  for_each = local.all_users_map
  name = "iam/${each.key}/initial-password"
  description = "Initial temporary password for IAM user ${each.key}."
}

# Store the generated password string inside the Secret
resource "aws_secretsmanager_secret_version" "sCo_passwords_version" {
  for_each = local.all_users_map
  secret_id = aws_secretsmanager_secret.sCo_passwords[each.key].id 

  # Store the Actual Generated Random Password
  secret_string = random_password.sCo_passwords[each.key].result
}

# Created MFA Policy for All Users and Allowed them to Setup MFA
# Also Denying Any Actions Unless Users have MFA Enabled and Setup 
resource "aws_iam_policy" "sCo_enforcement_policy" {
  name = "StartupCo-MFA-Enforcement"
  description = "Policy to deny all actions unless MFA is present, but allows self-management."
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AllowSelfMFA"
        Effect = "Allow"
        Action = [
          "iam:ChangePassword",
          "iam:GetUser",
          "iam:ListUsers",
          "iam:ListMFADevices",
          "iam:CreateVirtualMFADevice",
          "iam:EnableMFADevice",
          "iam:ResyncMFADevice",
          "iam:DeleteVirtualMFADevice",
          "iam:DeactivateMFADevice"
        ]
        Resource = [
          "arn:aws:iam::*:user/$${aws:username}",
          "arn:aws:iam::*:mfa/$${aws:username}"
        ]
      },
      {
        Sid = "DenyAllExceptSelfManagementIfNoMFA"
        Effect = "Deny"
        Action = ["*"]
        Resource = ["*"]
        Condition = {
          "BoolIfExists" = {
            "aws:MultiFactorAuthPresent" = "false"
          }
        }
      }
    ]
  })

}

# Create Groups: Developers, Operation, Finance, Analysts and All Users
resource "aws_iam_group" "Developers" {
  name = "sCo-Developers"
}

resource "aws_iam_group" "Operations" {
  name = "sCo-Operators"
}

resource "aws_iam_group" "Finance" {
  name = "sCo-Finance"
}

resource "aws_iam_group" "Analyst" {
  name = "sCo-Analysts"
}

resource "aws_iam_group" "All-Users" {
  name = "sCo-AllUsers"
}

# Attaching Policies / Permissions to Dev Group to Centralize Access 
resource "aws_iam_group_policy_attachment" "dev_policy" {
  for_each = toset(var.dev_arns)
  group = aws_iam_group.Developers.name
  policy_arn = each.value
}

# Attaching Policies / Permissions to Operations Group to Centralize Access 
resource "aws_iam_group_policy_attachment" "op_policy" {
  for_each = toset(var.op_arns)
  group = aws_iam_group.Operations.name
  policy_arn = each.value
}

# Attach Policy to Finance Group
resource "aws_iam_group_policy_attachment" "fin_policy" {
 for_each = toset(var.fin_arns)
 group = aws_iam_group.Finance.name 
 policy_arn = each.value
}

# Attach Policy to Analysts Group
resource "aws_iam_group_policy_attachment" "an_arns" {
  for_each = toset(var.an_arns)
  group = aws_iam_group.Analyst.name 
  policy_arn = each.value
}

# Creating Users from List of Personnel
resource "aws_iam_user" "dev_users" {
  for_each = toset(var.dev_users)
  name = each.key 
}

resource "aws_iam_user" "op_users" {
  for_each = toset(var.op_users)
  name = each.key 
}

resource "aws_iam_user" "fin_users" {
  for_each = toset(var.fin_users)
  name = each.key 
}

resource "aws_iam_user" "an_users" {
  for_each = toset(var.an_users)
  name = each.key 
}

# Adding Users to Groups 
resource "aws_iam_group_membership" "dev_members" {
  name = "sCo-Dev-Members"
  group = aws_iam_group.Developers.name
  users = [
    for user in aws_iam_user.dev_users : user.name
    ]
}

resource "aws_iam_group_membership" "op_members" {
  name = "sCo-Op-Members"
  group = aws_iam_group.Operations.name
  users = [
    for user in aws_iam_user.op_users : user.name
  ]
}

resource "aws_iam_group_membership" "fin_members" {
  name = "sCo-Fin-Members"
  group = aws_iam_group.Finance.name 
  users = [
    for user in aws_iam_user.fin_users : user.name
  ]
}

resource "aws_iam_group_membership" "an_members" {
  name = "sCo-Analysts-Members"
  group = aws_iam_group.Analyst.name 
  users = [
    for user in aws_iam_user.an_users : user.name
  ]
}

# Create Locals to group all users into All Users group to Enforce MFA
locals {
  all_users_map  = merge(
    aws_iam_user.dev_users,
    aws_iam_user.op_users,
    aws_iam_user.fin_users,
    aws_iam_user.an_users
  )
}

# Assign All Users to All Users Group
resource "aws_iam_group_membership" "allusers_members" {
  name = "sCo-AllUsers-Members"
  group = aws_iam_group.All-Users.name
  users = [
    for user in local.all_users_map : user.name 
  ]
}

# Attach the MFA Enforcement Policy to the All USers Group 
resource "aws_iam_group_policy_attachment" "all_users_mfa_attachment" {
  group = aws_iam_group.All-Users.name
  policy_arn = aws_iam_policy.sCo_enforcement_policy.arn
}

