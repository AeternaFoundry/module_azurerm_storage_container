variable "storage_containers" {
  description = <<EOT
Map of storage_containers, attributes below
Required:
    - name
    - storage_account_id
Optional:
    - container_access_type
    - default_encryption_scope
    - encryption_scope_override_enabled
    - metadata
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                              = string
    storage_account_id                = string
    container_access_type             = optional(string)
    default_encryption_scope          = optional(string)
    encryption_scope_override_enabled = optional(bool)
    metadata                          = optional(map(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.storage_containers : (
        (can(regex("^\\$root$|^\\$web$|^[0-9a-z-]+$", v.name))) && (length(v.name) >= 3 && length(v.name) <= 63) && (!can(regex("^-", v.name)))
      )
    ])
    error_message = "all of: only lowercase alphanumeric characters and hyphens allowed; must be between 3 and 63 characters; cannot begin with a hyphen"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_containers : (
        can(regex("^(/[^/]+/[^/]+)+$", v.storage_account_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_containers : (
        v.default_encryption_scope == null || (can(regex("^[0-9a-zA-Z]{4,63}$", v.default_encryption_scope)))
      )
    ])
    error_message = "must be alphanumeric, and between 4 to 63 characters"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

