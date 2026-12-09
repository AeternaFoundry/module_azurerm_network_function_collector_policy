resource "azurerm_network_function_collector_policy" "network_function_collector_policies" {
  for_each = var.network_function_collector_policies

  location             = each.value.location
  name                 = each.value.name
  traffic_collector_id = each.value.traffic_collector_id
  tags                 = each.value.tags

  ipfx_emission {
    destination_types = each.value.ipfx_emission.destination_types
  }

  ipfx_ingestion {
    source_resource_ids = each.value.ipfx_ingestion.source_resource_ids
  }

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []
    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

