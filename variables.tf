variable "container_app_job" {}

# Defaults
variable "tags_default" { default = null }
variable "replica_timeout_in_seconds_default" { default = 900 }

variable "config_parallelism_default" { default = 1 }
variable "replica_completion_count_default" { default = 1 }
variable "cron_expression_default" { default = "0 3 * * *" }

variable "min_executions_default" { default = 1 }
variable "max_executions_default" { default = 1 }
variable "polling_interval_in_seconds_default" { default = 10 }

variable "image_default" { default = "nginx:latest" }
variable "cpu_default" { default = 0.25 }
variable "memory_default" { default = "0.5Gi" }
variable "identity_ids_default" { default = [] }
variable "command_default" { default = null }

# Probe Defaults
variable "liveness_probe_defaults" {
                      default = {
                          port = 80
                          transport = "HTTP"
                          failure_count_threshold = 3
                          initial_delay = 60
                          interval_seconds = 30
                          path = "/"
                          timeout = 20
                      } 
                          }

variable "readiness_probe_defaults" {
                      default = {
                          port = 80
                          transport = "HTTP"
                          failure_count_threshold = 3
                          initial_delay = 60
                          interval_seconds = 30
                          path = "/"
                          timeout = 20
                          success_count_threshold = 3
                      } 
                          }

variable "startup_probe_defaults" {
                      default = {
                          port = 80
                          transport = "HTTP"
                          failure_count_threshold = 3
                          initial_delay = 60
                          interval_seconds = 30
                          path = "/"
                          timeout = 20
                      } 
                          }
