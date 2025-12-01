# outputs.tf

output "initial_passwords" {
  description = "Initial, temporary passwords for all StartupCo users. Users MUST reset on first login."
  value = {
    for username, secret in aws_secretsmanager_secret.sCo_passwords :
    username => secret.name
  }

}