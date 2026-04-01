variable "project_name" {
  type        = string
  description = "AWS CodeBuild and code pipeline project name"
}

variable "sns_topic_name" {
  description = "SNS topic name"
  type        = string
}

variable "eventrule_pipeline_name" {
  type        = string
  description = "CodePipeline name to watch for state changes"
}

variable "sns_subscribers_emails" {
  type        = string
  description = "JSON array of email addresses to subscribe to SNS topic"
}
