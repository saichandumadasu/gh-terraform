terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}


# Configure the AWS Provider
provider "aws" {
  region = "ap-south-1"
}






resource "aws_iam_user" "developer" {
  for_each = toset(["ec2user1"])
  name     = each.key
}

# create a policy for ec2user1 for ec2 describe* and attach to user

resource "aws_iam_policy" "ec2user1_policy" {
  name        = "ec2user1_policy"
  description = "Policy for ec2user1 to allow EC2 describe actions"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "ec2:Describe*"
        ]
        Effect   = "Allow"
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:RequestedRegion" = "ap-south-1"
          }
        }
      }
    ]
  })
}

resource "aws_iam_user_policy_attachment" "ec2user1_policy_attachment" {
  user       = aws_iam_user.developer["ec2user1"].name
  policy_arn = aws_iam_policy.ec2user1_policy.arn
}