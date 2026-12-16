variable "images" {
  description = <<EOT
Map of images, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - hyper_v_generation
    - source_virtual_machine_id
    - tags
    - zone_resilient
    - data_disk (block):
        - blob_uri (optional)
        - caching (optional)
        - disk_encryption_set_id (optional)
        - lun (optional)
        - managed_disk_id (optional)
        - size_gb (optional)
        - storage_type (required)
    - os_disk (block):
        - blob_uri (optional)
        - caching (optional)
        - disk_encryption_set_id (optional)
        - managed_disk_id (optional)
        - os_state (optional)
        - os_type (optional)
        - size_gb (optional)
        - storage_type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                  = string
    name                      = string
    resource_group_name       = string
    hyper_v_generation        = optional(string)
    source_virtual_machine_id = optional(string)
    tags                      = optional(map(string))
    zone_resilient            = optional(bool)
    data_disk = optional(list(object({
      blob_uri               = optional(string)
      caching                = optional(string)
      disk_encryption_set_id = optional(string)
      lun                    = optional(number)
      managed_disk_id        = optional(string)
      size_gb                = optional(number)
      storage_type           = string
    })))
    os_disk = optional(object({
      blob_uri               = optional(string)
      caching                = optional(string)
      disk_encryption_set_id = optional(string)
      managed_disk_id        = optional(string)
      os_state               = optional(string)
      os_type                = optional(string)
      size_gb                = optional(number)
      storage_type           = string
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
      for k, v in var.images : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.hyper_v_generation == null || (contains(["V1", "V2"], v.hyper_v_generation))
      )
    ])
    error_message = "must be one of: \"V1\", \"V2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.source_virtual_machine_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.source_virtual_machine_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.os_disk == null || (v.os_disk.os_type == null || (contains(["Linux", "Windows"], v.os_disk.os_type)))
      )
    ])
    error_message = "must be one of: \"Linux\", \"Windows\""
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.os_disk == null || (v.os_disk.os_state == null || (contains(["Generalized", "Specialized"], v.os_disk.os_state)))
      )
    ])
    error_message = "must be one of: \"Generalized\", \"Specialized\""
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.os_disk == null || (v.os_disk.managed_disk_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.os_disk.managed_disk_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.os_disk == null || (v.os_disk.caching == null || (contains(["None", "ReadOnly", "ReadWrite"], v.os_disk.caching)))
      )
    ])
    error_message = "must be one of: \"None\", \"ReadOnly\", \"ReadWrite\""
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.os_disk == null || (contains(["Premium_LRS", "PremiumV2_LRS", "Premium_ZRS", "Standard_LRS", "StandardSSD_LRS", "StandardSSD_ZRS", "UltraSSD_LRS"], v.os_disk.storage_type))
      )
    ])
    error_message = "must be one of: \"Premium_LRS\", \"PremiumV2_LRS\", \"Premium_ZRS\", \"Standard_LRS\", \"StandardSSD_LRS\", \"StandardSSD_ZRS\", \"UltraSSD_LRS\""
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.data_disk == null || alltrue([for item in v.data_disk : (item.managed_disk_id == null || (can(regex("^(/[^/]+/[^/]+)+$", item.managed_disk_id))))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.data_disk == null || alltrue([for item in v.data_disk : (item.caching == null || (contains(["None", "ReadOnly", "ReadWrite"], item.caching)))])
      )
    ])
    error_message = "must be one of: \"None\", \"ReadOnly\", \"ReadWrite\""
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.data_disk == null || alltrue([for item in v.data_disk : (contains(["Premium_LRS", "PremiumV2_LRS", "Premium_ZRS", "Standard_LRS", "StandardSSD_LRS", "StandardSSD_ZRS", "UltraSSD_LRS"], item.storage_type))])
      )
    ])
    error_message = "must be one of: \"Premium_LRS\", \"PremiumV2_LRS\", \"Premium_ZRS\", \"Standard_LRS\", \"StandardSSD_LRS\", \"StandardSSD_ZRS\", \"UltraSSD_LRS\""
  }
  validation {
    condition = alltrue([
      for k, v in var.images : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 9 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

