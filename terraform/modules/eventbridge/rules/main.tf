resource "aws_sns_topic" "pipeline_notifications" {
  name = "${var.sns_topic_name}-codepipeline-notifications"
}

resource "aws_ssm_parameter" "sns_subscription_endpoint" {
  name  = "/sns/${var.project_name}-codepipeline-notification/emails"
  type  = "String"
  value = var.sns_subscribers_emails
}

resource "aws_sns_topic_subscription" "email_subscription" {
  for_each  = toset(local.sns_subscribers_emails_list)
  topic_arn = aws_sns_topic.pipeline_notifications.arn
  protocol  = "email"
  endpoint  = each.value
}

data "aws_ssm_parameter" "sns_endpoint" {
  name = aws_ssm_parameter.sns_subscription_endpoint.name
}

locals {
  sns_subscribers_emails_list = jsondecode(var.sns_subscribers_emails)
}

resource "aws_cloudwatch_event_rule" "codepipeline_rule" {
  name        = var.sns_topic_name
  description = "Capture state changes of CodePipeline"

  event_pattern = jsonencode({
    "source"      : ["aws.codepipeline"],
    "detail-type" : ["CodePipeline Pipeline Execution State Change"],
    "detail" : {
      "pipeline" : [var.eventrule_pipeline_name]
    }
  })
}

resource "aws_cloudwatch_event_target" "sns_target" {
  rule      = aws_cloudwatch_event_rule.codepipeline_rule.name
  target_id = "sns"
  arn       = aws_sns_topic.pipeline_notifications.arn
}

resource "aws_sns_topic_policy" "allow_eventbridge" {
  arn = aws_sns_topic.pipeline_notifications.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow",
        Principal = { Service = "events.amazonaws.com" },
        Action    = "sns:Publish",
        Resource  = aws_sns_topic.pipeline_notifications.arn,
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_cloudwatch_event_rule.codepipeline_rule.arn
          }
        }
      }
    ]
  })
}
