variable "aws_region" {
  description = "AWS region to deploy Part 3 resources"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Name prefix for Part 3 resources"
  type        = string
  default     = "flask-express-part3"
}

variable "flask_port" {
  description = "Container port for Flask backend"
  type        = number
  default     = 5000
}

variable "express_port" {
  description = "Container port for Express frontend"
  type        = number
  default     = 3000
}
