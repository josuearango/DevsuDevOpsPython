data "digitalocean_kubernetes_versions" "supported" {
  version_prefix = var.kubernetes_version_prefix
}

resource "digitalocean_kubernetes_cluster" "devsu" {
  name          = var.cluster_name
  region        = var.region
  version       = data.digitalocean_kubernetes_versions.supported.latest_version
  auto_upgrade  = true
  surge_upgrade = true

  maintenance_policy {
    day        = "sunday"
    start_time = "08:00"
  }

  node_pool {
    name       = "devsu-worker-pool"
    size       = var.node_size
    auto_scale = true
    min_nodes  = var.min_nodes
    max_nodes  = var.max_nodes
  }
}
