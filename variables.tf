variable "network_function_collector_policies" {
  description = <<EOT
Map of network_function_collector_policies, attributes below
Required:
    - location
    - name
    - traffic_collector_id
    - ipfx_emission (block):
        - destination_types (required)
    - ipfx_ingestion (block):
        - source_resource_ids (required)
Optional:
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location             = string
    name                 = string
    traffic_collector_id = string
    tags                 = optional(map(string))
    ipfx_emission = object({
      destination_types = list(string)
    })
    ipfx_ingestion = object({
      source_resource_ids = set(string)
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.network_function_collector_policies : (
        can(regex("^[a-zA-Z0-9]([-._a-zA-Z0-9]{0,78}[a-zA-Z0-9_])?$", v.name))
      )
    ])
    error_message = "The name can contain only letters, numbers, periods (.), hyphens (-),and underscores (_), up to 80 characters, and it must begin with a letter or number and end with a letter, number or underscore."
  }
  validation {
    condition = alltrue([
      for k, v in var.network_function_collector_policies : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.network_function_collector_policies : (
        can(regex("^(/[^/]+/[^/]+)+$", v.traffic_collector_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.network_function_collector_policies : (
        alltrue([for x in v.ipfx_emission.destination_types : contains(["AzureMonitor"], x)])
      )
    ])
    error_message = "must be one of: \"AzureMonitor\""
  }
  validation {
    condition = alltrue([
      for k, v in var.network_function_collector_policies : (
        alltrue([for x in v.ipfx_ingestion.source_resource_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.network_function_collector_policies : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

