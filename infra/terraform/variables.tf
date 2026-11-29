variable "region" {
  type        = string
  default     = "us-east-1"
  description = "The AWS region to deploy the resources"
}

variable "project_name" {
  type        = string
  default     = "chatbot"
  description = "The name of the project"
}

variable "callback_urls" {
  type        = list(string)
  default     = ["http://localhost:3000/callback", "https://localhost:3000/callback"]
  description = "List of allowed callback URLs for the Cognito User Pool Client"
}

variable "logout_urls" {
  type        = list(string)
  default     = ["http://localhost:3000/", "https://localhost:3000/"]
  description = "List of allowed logout URLs for the Cognito User Pool Client"
}

variable "bedrock_model" {
  type        = string
  default     = "amazon.nova-micro-v1:0"
  description = "The Bedrock model ID to use for the chatbot"
}

variable "bedrock_region" {
  type        = string
  default     = "us-east-1"
  description = "The AWS region for Bedrock"
}
variable "orchestrator_runtime" {
  type        = string
  default     = "python"
  description = "The version of the orchestrator Lambda: python (infra/lambdas/orchestrator/app.py) or telvax (telvax/)"

  validation {
    condition     = contains(["python", "telvax"], var.orchestrator_runtime)
    error_message = "orchestrator_runtime must be python or telvax."
  }
}
