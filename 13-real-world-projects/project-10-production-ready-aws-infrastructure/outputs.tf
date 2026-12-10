output "alb_dns_name" { value = aws_lb.this.dns_name }
output "rds_endpoint" { value = aws_db_instance.this.address }
output "application_log_group" { value = aws_cloudwatch_log_group.app.name }
