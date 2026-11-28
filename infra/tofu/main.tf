locals {
  environments = merge(var.environments, var.preview_environment ? {
    preview = { memory_limit = "2Gi", cpu_limit = "4" }
  } : {})
  namespaces = { for name, _ in local.environments : name => "open-notebook-${name}" }
  # Changes whenever Ansible renews the certificate; the certificate itself is public.
  tls_revision = parseint(substr(filesha256("${var.tls_dir}/tls.crt"), 0, 12), 16)
}

resource "kubernetes_namespace_v1" "environment" {
  for_each = local.namespaces

  metadata {
    name = each.value
    labels = {
      "app.kubernetes.io/part-of"          = "open-notebook"
      "pod-security.kubernetes.io/enforce" = "restricted"
      "pod-security.kubernetes.io/audit"   = "restricted"
      "pod-security.kubernetes.io/warn"    = "restricted"
    }
  }
}

# One environment cannot starve the other of memory on the shared node.
resource "kubernetes_resource_quota_v1" "environment" {
  for_each = local.environments

  metadata {
    name      = "environment"
    namespace = kubernetes_namespace_v1.environment[each.key].metadata[0].name
  }
  spec {
    hard = {
      "limits.memory" = each.value.memory_limit
      "limits.cpu"    = each.value.cpu_limit
      pods            = "20"
    }
  }
}

resource "kubernetes_limit_range_v1" "environment" {
  for_each = local.environments

  metadata {
    name      = "defaults"
    namespace = kubernetes_namespace_v1.environment[each.key].metadata[0].name
  }
  spec {
    limit {
      type            = "Container"
      default         = { memory = "128Mi", cpu = "500m" }
      default_request = { memory = "32Mi", cpu = "10m" }
    }
  }
}

# Generated during the run and written only to the cluster: never in Git, plan or state.
ephemeral "random_password" "database" {
  for_each = local.environments

  length  = 32
  special = false
}

resource "kubernetes_secret_v1" "database" {
  for_each = local.environments

  metadata {
    name      = "open-notebook-database"
    namespace = kubernetes_namespace_v1.environment[each.key].metadata[0].name
  }
  data_wo = {
    password = ephemeral.random_password.database[each.key].result
  }
  data_wo_revision = var.secret_revision
}

resource "kubernetes_secret_v1" "tls" {
  for_each = local.environments

  metadata {
    name      = "open-notebook-tls"
    namespace = kubernetes_namespace_v1.environment[each.key].metadata[0].name
  }
  type = "kubernetes.io/tls"
  data_wo = {
    "tls.crt" = file("${var.tls_dir}/tls.crt")
    "tls.key" = file("${var.tls_dir}/tls.key")
  }
  data_wo_revision = local.tls_revision
}
