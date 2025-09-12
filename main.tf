provider "aws" {
  region = "us-east-1"  # ajuste para sua região
}

# SNS Topic (broker central)
resource "aws_sns_topic" "event_bus" {
  name = "eda-event-bus"
}

# SQS Queue - Orders
resource "aws_sqs_queue" "orders_queue" {
  name = "eda-orders-queue"
}

# SQS Queue - Payments
resource "aws_sqs_queue" "payments_queue" {
  name = "eda-payments-queue"
}

# Permissões SNS → Orders Queue
resource "aws_sqs_queue_policy" "orders_policy" {
  queue_url = aws_sqs_queue.orders_queue.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "sqs:SendMessage"
        Resource  = aws_sqs_queue.orders_queue.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_sns_topic.event_bus.arn
          }
        }
      }
    ]
  })
}

# Permissões SNS → Payments Queue
resource "aws_sqs_queue_policy" "payments_policy" {
  queue_url = aws_sqs_queue.payments_queue.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "sqs:SendMessage"
        Resource  = aws_sqs_queue.payments_queue.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_sns_topic.event_bus.arn
          }
        }
      }
    ]
  })
}

# Subscription SNS → Orders Queue
resource "aws_sns_topic_subscription" "orders_sub" {
  topic_arn = aws_sns_topic.event_bus.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.orders_queue.arn
}

# Subscription SNS → Payments Queue
resource "aws_sns_topic_subscription" "payments_sub" {
  topic_arn = aws_sns_topic.event_bus.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.payments_queue.arn
}