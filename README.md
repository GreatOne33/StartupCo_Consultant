# StartupCo IAM Security Project

**Learning Project: Cloud Engineering Consultant Simulation**

## What I Built

I created a secure AWS Identity and Access Management (IAM) system for a fictional company called StartupCo. This project helped me learn how to implement enterprise-level security using Infrastructure as Code.

## The Problem StartupCo Had

- Users shared AWS root account credentials (very dangerous!)
- No password requirements - people used weak passwords
- No multi-factor authentication (MFA)
- Everyone had admin access to everything
- No way to track who did what in AWS

## My Solution

![StartupCo Architecture](Images/StartUpCo_Arch1.drawio.png)

### 1. Strong Password Policy
I implemented a password policy that requires:
- At least 14 characters
- Mix of uppercase, lowercase, numbers, and symbols
- Can't reuse last 7 passwords
- Must change every 90 days

![Password Policy](Images/strongpasspol_proof1.jpg)

### 2. Mandatory MFA for Everyone
- **No AWS access without MFA** - this was the key security improvement
- Users can set up their own MFA devices
- Allows password changes and MFA setup on first login

### 3. Role-Based Access (Right People, Right Access)

| Team | People | What They Can Do |
|------|--------|------------------|
| **Developers** | 4 people | Create/manage EC2 instances, S3 buckets, CloudWatch |
| **Operations** | 2 people | Manage infrastructure, databases, system monitoring |
| **Finance** | 1 person | View billing and costs only |
| **Analysts** | 3 people | Read-only access to data in S3 and databases |

![Groups and Users](Images/Groups_w_users1.jpg)

### 4. Secure Password Management
- Generated random passwords for all users
- Stored them securely in AWS Secrets Manager
- No more sharing passwords over email or Slack!

## What I Learned

### Technical Skills
- **Terraform**: Used Infrastructure as Code to build everything
- **AWS IAM**: Groups, users, policies, and permissions
- **Security Best Practices**: MFA, least privilege access, strong passwords
- **AWS Secrets Manager**: Secure credential storage

### Real-World Impact
- **100% MFA coverage** - eliminated the biggest security risk
- **Proper access control** - people only have access to what they need
- **Audit trail** - can now see who accessed what and when
- **Scalable system** - easy to add new users and adjust permissions

## How to Use This Project

### What You Need
- AWS account with admin permissions
- Terraform installed
- AWS CLI configured

### Deploy the Infrastructure
```bash
# Get the code
git clone https://github.com/GreatOne33/StartupCo_Consultant.git
cd StartupCo_Consultant

# Set up Terraform
terraform init

# See what will be created
terraform plan

# Create everything
terraform apply
```

### After Deployment
1. Get the initial passwords from AWS Secrets Manager
2. Give users their temporary passwords
3. Walk them through setting up MFA
4. Monitor everything through CloudTrail

## Project Files

```
StartupCo_Consultant/
├── main.tf              # Main infrastructure code
├── variables.tf         # Variable definitions  
├── terraform.tfvars     # User lists and permissions
├── outputs.tf           # Where to find passwords
├── Images/              # Architecture diagram and screenshots
└── README.md           # This file
```

## Screenshots of Success

Here are some screenshots showing the project working in AWS:

**Terraform Deployment:**
![Terraform Init](Images/terraform_init.jpg)

**Groups Created Successfully:**
- ![Developers Group](Images/dev_group_proof1.jpg)
- ![Operations Group](Images/operations_group_proof1.jpg)
- ![Finance Group](Images/finance_group_proof1.jpg)
- ![Analysts Group](Images/analysts_group_proof1.jpg)

**Users and Policies Applied:**
- ![Dev Group Policies](Images/dev_group_userspol_proof2a.jpg)
- ![Operations Policies](Images/ops_group_userspol_proof2a.jpg)
- ![Finance Policies](Images/fin_group_userspol_proof2a.jpg)
- ![Analysts Policies](Images/analysts_group_userspol_proof2a.jpg)

## What's Next

As I continue learning cloud engineering, I want to add:
- AWS Single Sign-On (SSO) for easier login
- Automated access reviews
- Custom monitoring dashboards
- Multi-account setup for different environments

## Key Takeaways

This project taught me that good cloud security isn't just about knowing the technology - it's about understanding business needs and implementing practical solutions that people will actually use.

The most important lesson: **Security should make things better, not harder.** By giving people the right access and making MFA mandatory, StartupCo became both more secure and more organized.

---

*This project demonstrates Infrastructure as Code, AWS security best practices, and real-world problem solving skills.*
