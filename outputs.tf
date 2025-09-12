output "sns_topic_arn" {
  value = aws_sns_topic.event_bus.arn
}

output "orders_queue_url" {
  value = aws_sqs_queue.orders_queue.id
}

output "payments_queue_url" {
  value = aws_sqs_queue.payments_queue.id
}