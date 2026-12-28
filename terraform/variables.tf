variable "do_token" {
  description = "DigitalOcean API token. Pass it as TF_VAR_do_token, never in a file."
  type        = string
  sensitive   = true
}

variable "cluster_name" {
  description = "Kubernetes cluster name"
  type        = string
  default     = "devsu-cluster"
}

variable "region" {
  description = "DigitalOcean region"
  type        = string
  default     = "nyc1"
}

variable "kubernetes_version_prefix" {
  description = "Kubernetes minor version. The latest supported patch is used."
  type        = string
  default     = "1.34."
}

variable "node_size" {
  description = "Droplet size for the worker nodes"
  type        = string
  default     = "s-1vcpu-2gb"
}

variable "min_nodes" {
  description = "Fewest worker nodes"
  type        = number
  default     = 1
}

variable "max_nodes" {
  description = "Most worker nodes"
  type        = number
  default     = 3

  validation {
    condition     = var.max_nodes <= 5
    error_message = "Keep it at 5 or fewer to control the cost."
  }
}
