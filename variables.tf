variable "app_service_connections" {
  description = <<EOT
Map of app_service_connections, attributes below
Required:
    - app_service_id
    - name
    - target_resource_id
    - authentication (block):
        - certificate (optional)
        - client_id (optional)
        - name (optional)
        - principal_id (optional)
        - secret (optional)
        - subscription_id (optional)
        - type (required)
Optional:
    - client_type
    - vnet_solution
    - secret_store (block):
        - key_vault_id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    app_service_id     = string
    name               = string
    target_resource_id = string
    client_type        = optional(string)
    vnet_solution      = optional(string)
    authentication = object({
      certificate     = optional(string)
      client_id       = optional(string)
      name            = optional(string)
      principal_id    = optional(string)
      secret          = optional(string)
      subscription_id = optional(string)
      type            = string
    })
    secret_store = optional(object({
      key_vault_id = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        can(regex("^(/[^/]+/[^/]+)+$", v.target_resource_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        v.client_type == null || (contains(["none", "dotnet", "java", "python", "go", "php", "ruby", "django", "nodejs", "springBoot"], v.client_type))
      )
    ])
    error_message = "must be one of: \"none\", \"dotnet\", \"java\", \"python\", \"go\", \"php\", \"ruby\", \"django\", \"nodejs\", \"springBoot\""
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        v.secret_store == null || (length(v.secret_store.key_vault_id) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        v.vnet_solution == null || (contains(["privateLink", "serviceEndpoint"], v.vnet_solution))
      )
    ])
    error_message = "must be one of: \"privateLink\", \"serviceEndpoint\""
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        contains(["secret", "servicePrincipalSecret", "servicePrincipalCertificate", "systemAssignedIdentity", "userAssignedIdentity"], v.authentication.type)
      )
    ])
    error_message = "must be one of: \"secret\", \"servicePrincipalSecret\", \"servicePrincipalCertificate\", \"systemAssignedIdentity\", \"userAssignedIdentity\""
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        v.authentication.name == null || (length(v.authentication.name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        v.authentication.secret == null || (length(v.authentication.secret) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        v.authentication.client_id == null || (length(v.authentication.client_id) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        v.authentication.subscription_id == null || (length(v.authentication.subscription_id) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        v.authentication.principal_id == null || (length(v.authentication.principal_id) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_connections : (
        v.authentication.certificate == null || (length(v.authentication.certificate) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

