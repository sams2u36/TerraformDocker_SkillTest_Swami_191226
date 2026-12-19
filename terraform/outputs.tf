output "frontend_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "frontend_url" {
  description = "URL to access the live frontend"
  value       = "http://${aws_instance.app_server.public_ip}"
}