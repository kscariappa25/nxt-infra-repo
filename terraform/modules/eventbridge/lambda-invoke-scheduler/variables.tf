variable "schedule_name" {
  type        = string
  description = "AWS Eventbridge scheduler schedule name."
}

variable "schedule_group_name" {
  type        = string
  description = "AWS Eventbridge scheduler schedule group name."
  default     = "default"
}

variable "target_lambda_arn" {
  type        = string
  description = "AWS Eventbridge scheduler schedule target service arn."
}

variable "schedule_target_role_arn" {
  type        = string
  description = "AWS Eventbridge scheduler schedule target role arn."
}

variable "schedule_expression" {
  type        = string
  description = "AWS Eventbridge scheduler schedule expression."
}
