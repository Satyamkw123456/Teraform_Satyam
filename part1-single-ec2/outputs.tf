output "instance_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "express_url" {
  description = "Express Frontend URL"
  value       = "http://${aws_instance.app_server.public_ip}:3000"
}

output "flask_url" {
  description = "Flask Backend URL"
  value       = "http://${aws_instance.app_server.public_ip}:5000/api/message"
}