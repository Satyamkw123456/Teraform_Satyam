 variable "aws_region" {
   description = "The AWS region to deploy resources "
   type        = string 
   default     = "ap-southeast-2" 
   
 }

 variable "instance_type" {
   description = "EC2 instance type"
   type        = string
   default     = "t3.micro"

 }

 variable "project_name" {
   description = "tag prefix for resources"
   type        = string
   default     = "flask-express-part1"

 }