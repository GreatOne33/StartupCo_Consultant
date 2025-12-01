# variables.tf

# Declaring All of my variables here to keep the main tf clean

# Declare Variables for Dev, Finance, Analysts and Operations Users

variable "dev_users" {
  type = list(string)
}

variable "fin_users" {
  type = list(string)
}

variable "op_users" {
  type = list(string)
}

variable "an_users" {
  type = list(string)
}

# Declare variable for future ARN policies to be mapped to dev group

variable "dev_arns" {
  description = "List of IAM policy ARNs to attach to the dev group."
  type = list(string)
  }

# Declare variable for future ARN policies to be mapped to Operations group

variable "op_arns" {
  description = "List of IAM policy ARNs to attach to the Operations group."
  type = list(string)
  }

# Declare variable for future ARN policies to be mapped to Finance group

variable "fin_arns" {
  description = "List of IAM policy ARNS to attach to the Finance Group"
  type = list(string)
}

# Declare variable for future ARN policies to be mapped to Analysts Group

variable "an_arns" {
  description = "List of IAM policy ARNS to attach to the Analysts Group"
  type = list(string)
}
