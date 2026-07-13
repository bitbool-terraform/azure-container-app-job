resource "azurerm_container_app_job" "container_app_job" {

  name                         = var.container_app_job.name
  location                     = var.container_app_job.location
  resource_group_name          = var.container_app_job.resource_group
  container_app_environment_id = var.container_app_job.environment_id
  tags                         = lookup(var.container_app_job,"tags",var.tags_default)
  workload_profile_name        = var.container_app_job.workload_profile
  replica_timeout_in_seconds   = lookup(var.container_app_job,"replica_timeout_in_seconds",var.replica_timeout_in_seconds_default)

  dynamic "manual_trigger_config" {
    for_each = lookup(var.container_app_job.trigger,"type",null) == "manual" ? [1] : []

    content {
    parallelism              = lookup(var.container_app_job.trigger,"config_parallelism",var.config_parallelism_default)
    replica_completion_count = lookup(var.container_app_job.trigger,"replica_completion_count",var.replica_completion_count_default)
    }
  }

  dynamic "schedule_trigger_config" {
    for_each = lookup(var.container_app_job.trigger,"type",null) == "schedule" ? [1] : []

    content {
    cron_expression          = lookup(var.container_app_job.trigger,"cron_expression",var.cron_expression_default)  
    parallelism              = lookup(var.container_app_job.trigger,"config_parallelism",var.config_parallelism_default)
    replica_completion_count = lookup(var.container_app_job.trigger,"replica_completion_count",var.replica_completion_count_default)
    }
  }

  dynamic "event_trigger_config" {
    for_each = lookup(var.container_app_job.trigger,"type",null) == "event" ? [1] : []

    content {
      parallelism              = lookup(var.container_app_job.trigger,"config_parallelism",var.config_parallelism_default)
      replica_completion_count = lookup(var.container_app_job.trigger,"replica_completion_count",var.replica_completion_count_default)

      scale {
        min_executions = lookup(var.container_app_job.trigger.scale,"min_executions",var.min_executions_default)
        max_executions = lookup(var.container_app_job.trigger.scale,"max_executions",var.max_executions_default)
        polling_interval_in_seconds = lookup(var.container_app_job.trigger.scale,"polling_interval_in_seconds",var.polling_interval_in_seconds_default)
        

        dynamic "rules" {
          for_each = lookup(var.container_app_job.trigger,"rules",null) ? [] : [1]

          content {
            name             = rules.value.name
            custom_rule_type = rules.value.custom_rule_type

            authentication {
              secret_name       = rules.value.secret_name
              trigger_parameter = rules.value.trigger_parameter
            }

            metadata = lookup(each.value,"metadata",null)
          }
        }
      }
    }
  }

  dynamic "secret" {
    for_each = local.secrets_for_secret

    content {
      name                =  secret.value.secret_name
      identity            =  secret.value.identity_id
      key_vault_secret_id =  secret.value.secret_id
    }
  }

  template {

  dynamic "volume" {
    for_each = lookup(var.container_app_job,"volumes",{})
    content {
      name         = volume.key
      storage_name = volume.value.storage_name
      storage_type = lookup(volume.value,"storage_type", "AzureFile")
    }
  }

  container {
        name    = var.container_app_job.name
        image   = lookup(var.container_app_job,"image",var.image_default)

        command = lookup(var.container_app_job,"command",var.command_default)
        args    = lookup(var.container_app_job,"args",null)

        cpu     = lookup(var.container_app_job,"cpu",var.cpu_default)
        memory  = lookup(var.container_app_job,"memory",var.memory_default)


        dynamic "env" {
          for_each = lookup(var.container_app_job,"env_vars",{})

          content {
            name  = env.key
            value = env.value
          }
        }


        dynamic "env" { # secrets
          for_each = local.secrets_for_env

          content {
            name        = env.value.envvar_name
            secret_name = env.value.secret_name
          }
        }

        dynamic "volume_mounts" {
          for_each = lookup(var.container_app_job,"volumes",{})
          content {
            name = volume_mounts.key
            path = volume_mounts.value.path
          }
        }

        dynamic "liveness_probe" {
          for_each = lookup(lookup(var.container_app_job,"liveness_probe",{}),"enabled",var.readiness_probe_defaults.enabled) == true ? [1] : []

          content {
            port                    = try(var.container_app_job.liveness_probe.port,var.container_app_job.ingress.target_port,var.liveness_probe_defaults.port)
            transport               = lookup(lookup(var.container_app_job,"liveness_probe",{}),"transport",var.liveness_probe_defaults.transport)
            failure_count_threshold = lookup(lookup(var.container_app_job,"liveness_probe",{}),"failure_count_threshold",var.liveness_probe_defaults.failure_count_threshold)
            host                    = lookup(lookup(var.container_app_job,"liveness_probe",{}),"host",null)
            initial_delay           = lookup(lookup(var.container_app_job,"liveness_probe",{}),"initial_delay",var.liveness_probe_defaults.initial_delay)
            interval_seconds        = lookup(lookup(var.container_app_job,"liveness_probe",{}),"interval_seconds",var.liveness_probe_defaults.interval_seconds)
            path                    = lookup(lookup(var.container_app_job,"liveness_probe",{}),"transport",var.liveness_probe_defaults.transport) == "TCP" ? null : lookup(lookup(var.container_app_job,"liveness_probe",{}),"path",var.liveness_probe_defaults.path)
            timeout                 = lookup(lookup(var.container_app_job,"liveness_probe",{}),"timeout",var.liveness_probe_defaults.timeout)

            dynamic "header" {
              for_each = lookup(lookup(var.container_app_job,"liveness_probe",{}),"headers",null) != null ? var.container_app_job.liveness_probe.headers : {}

              content {
                name  = header.value.name
                value = header.value.value
              }
            }
          }
        }

        dynamic "readiness_probe" {
          for_each = lookup(lookup(var.container_app_job,"readiness_probe",{}),"enabled",var.readiness_probe_defaults.enabled) == true ? [1] : []

          content {
            port                    = try(var.container_app_job.readiness_probe.port,var.container_app_job.ingress.target_port,var.readiness_probe_defaults.port)
            transport               = lookup(lookup(var.container_app_job,"readiness_probe",{}),"transport",var.readiness_probe_defaults.transport)
            failure_count_threshold = lookup(lookup(var.container_app_job,"readiness_probe",{}),"failure_count_threshold",var.readiness_probe_defaults.failure_count_threshold)
            host                    = lookup(lookup(var.container_app_job,"readiness_probe",{}),"host",null)
            initial_delay           = lookup(lookup(var.container_app_job,"readiness_probe",{}),"initial_delay",var.readiness_probe_defaults.initial_delay)
            interval_seconds        = lookup(lookup(var.container_app_job,"readiness_probe",{}),"interval_seconds",var.readiness_probe_defaults.interval_seconds)
            path                    = lookup(lookup(var.container_app_job,"readiness_probe",{}),"transport",var.readiness_probe_defaults.transport) == "TCP" ? null : lookup(lookup(var.container_app_job,"readiness_probe",{}),"path",var.readiness_probe_defaults.path)
            success_count_threshold = lookup(lookup(var.container_app_job,"readiness_probe",{}),"success_count_threshold",var.readiness_probe_defaults.success_count_threshold)
            timeout                 = lookup(lookup(var.container_app_job,"readiness_probe",{}),"timeout",var.readiness_probe_defaults.timeout)

            dynamic "header" {
              for_each = lookup(lookup(var.container_app_job,"readiness_probe",{}),"headers",null) != null ? var.container_app_job.readiness_probe.headers : {}

              content {
                name  = header.value.name
                value = header.value.value
              }
            }
          }
        }

        dynamic "startup_probe" {
          for_each = lookup(lookup(var.container_app_job,"startup_probe",{}),"enabled",var.startup_probe_defaults.enabled) == true ? [1] : []

          content {
            port                    = try(var.container_app_job.startup_probe.port,var.container_app_job.ingress.target_port,var.startup_probe_defaults.port)
            transport               = lookup(lookup(var.container_app_job,"startup_probe",{}),"transport",var.startup_probe_defaults.transport)
            failure_count_threshold = lookup(lookup(var.container_app_job,"startup_probe",{}),"failure_count_threshold",var.startup_probe_defaults.failure_count_threshold)
            host                    = lookup(lookup(var.container_app_job,"startup_probe",{}),"host",null)
            initial_delay           = lookup(lookup(var.container_app_job,"startup_probe",{}),"initial_delay",var.startup_probe_defaults.initial_delay)
            interval_seconds        = lookup(lookup(var.container_app_job,"startup_probe",{}),"interval_seconds",var.startup_probe_defaults.interval_seconds)
            path                    = lookup(lookup(var.container_app_job,"startup_probe",{}),"transport",var.startup_probe_defaults.transport) == "TCP" ? null : lookup(lookup(var.container_app_job,"startup_probe",{}),"path",var.startup_probe_defaults.path)
            timeout                 = lookup(lookup(var.container_app_job,"startup_probe",{}),"timeout",var.startup_probe_defaults.timeout)

            dynamic "header" {
              for_each = lookup(lookup(var.container_app_job,"startup_probe",{}),"headers",null) != null ? var.container_app_job.startup_probe.headers : {}

              content {
                name  = header.value.name
                value = header.value.name
              }
            }
          }
        }
  }
  }

    lifecycle {
    ignore_changes = [
      template[0].container[0].image,
      tags
    ]
  }

  dynamic "identity" {
    for_each = length(lookup(var.container_app_job, "identity_ids", var.identity_ids_default)) > 0 ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = toset(lookup(var.container_app_job, "identity_ids", var.identity_ids_default))
    }
  }

  dynamic "registry" {
    for_each = lookup(var.container_app_job,"registry",null) != null ? [1] : []

    content {
      server               = var.container_app_job.registry.server
      identity             = lookup(var.container_app_job.registry,"identity_id",local.identity_id_default)
      password_secret_name = lookup(var.container_app_job.registry,"password_secret_name",null)
      username             = lookup(var.container_app_job.registry,"username",null)
    }
  }
}