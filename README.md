# Terraform AWS Deployment - Flask Backend and Express Frontend

Author: Satyam Wagaskar
Region: ap-southeast-2
Remote State Bucket: satyam-tf-state-213102790305 (Amazon S3 with versioning)
GitHub Repository: REPLACE_WITH_YOUR_GITHUB_REPO_URL

## Project Overview
Deploys a Python Flask API and Node.js Express frontend across three progressive AWS architectures managed with Terraform:
- Part 1 (part1-single-ec2): Both Flask (5000) and Express (3000) on one EC2 instance using user_data.
- Part 2 (part2-separate-ec2): Custom VPC with two separate EC2 instances communicating over private IP.
- Part 3 (part3-ecs-ecr-alb): Containerized Flask and Express pushed to Amazon ECR and run on ECS Fargate behind an Application Load Balancer in a multi-AZ VPC.

## Repository Structure
- apps/flask-backend: app.py, requirements.txt, Dockerfile
- apps/express-frontend: index.js, package.json, Dockerfile, public/index.html
- backend-setup: One-time Terraform setup for the S3 remote state bucket
- part1-single-ec2: main.tf, variables.tf, outputs.tf, user_data.sh
- part2-separate-ec2: main.tf, variables.tf, outputs.tf, flask_user_data.sh, express_user_data.sh
- part3-ecs-ecr-alb: main.tf, variables.tf, outputs.tf

## Deployment Steps

### 0. Authenticate AWS CLI and Terraform
```cmd
aws login --profile default --region ap-southeast-2
set AWS_PROFILE=terraform
set AWS_REGION=ap-southeast-2
```

### 1. Create S3 Remote State Backend
```cmd
cd backend-setup
terraform init
terraform apply -auto-approve
```

### 2. Deploy Part 1 (Single EC2)
```cmd
cd part1-single-ec2
terraform init
terraform plan
terraform apply -auto-approve
```

### 3. Deploy Part 2 (Separate EC2s and Custom VPC)
```cmd
cd part2-separate-ec2
terraform init
terraform plan
terraform apply -auto-approve
```

### 4. Deploy Part 3 (ECR, ECS Fargate, Multi-AZ VPC, and ALB)
```cmd
cd part3-ecs-ecr-alb
terraform init
terraform apply -target=aws_ecr_repository.flask -target=aws_ecr_repository.express -auto-approve
docker build -t flask-express-part3-flask ../apps/flask-backend
docker build -t flask-express-part3-express ../apps/express-frontend
# Log in to ECR, tag and push both images, then run:
terraform plan
terraform apply -auto-approve
```

## Cleanup
Run terraform destroy -auto-approve inside part3-ecs-ecr-alb, part2-separate-ec2, and part1-single-ec2 when testing is complete.
"# Teraform_Satyam" 


GitHub Repository: https://github.com/Satyamkw123456/Teraform_Satyam.git
