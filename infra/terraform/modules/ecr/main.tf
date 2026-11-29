resource "aws_ecr_repository" "orchestrator" {
  name         = "${var.project_name}-orchestrator"
  force_delete = true
}

resource "null_resource" "docker_upload" {
  # A new image when the runtime of the orchestrator changes.
  triggers = {
    runtime = var.orchestrator_runtime
  }

  provisioner "local-exec" {
    command = "bash ${var.docker_script} ${aws_ecr_repository.orchestrator.repository_url} ${aws_ecr_repository.orchestrator.name} ${var.region} ${var.orchestrator_runtime}"
  }

  depends_on = [aws_ecr_repository.orchestrator]
}
