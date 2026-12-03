# Metrics of both environments, with the SLO rules and the dashboard kept in observability/.
resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name = "monitoring"
    labels = {
      "pod-security.kubernetes.io/enforce" = "baseline"
      "pod-security.kubernetes.io/warn"    = "restricted"
    }
  }
}

resource "helm_release" "prometheus" {
  name       = "prometheus"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "prometheus"
  version    = "31.0.0"

  values = [yamlencode({
    # Only the application's own metrics are needed; the cluster-wide exporters cost memory.
    alertmanager               = { enabled = false }
    "kube-state-metrics"       = { enabled = false }
    "prometheus-node-exporter" = { enabled = false }
    "prometheus-pushgateway"   = { enabled = false }
    configmapReload            = { prometheus = { enabled = false } }
    server = {
      retention        = "7d"
      global           = { scrape_interval = "15s", evaluation_interval = "30s" }
      persistentVolume = { size = "2Gi" }
      resources = {
        requests = { cpu = "50m", memory = "200Mi" }
        limits   = { memory = "512Mi" }
      }
    }
    scrapeConfigs = { for job in local.unused_scrape_jobs : job => { enabled = false } }
    serverFiles = {
      "recording_rules.yml" = yamldecode(file("${path.module}/../../observability/rules/recording.yml"))
      "alerting_rules.yml"  = yamldecode(file("${path.module}/../../observability/rules/alerts.yml"))
    }
  })]
}

locals {
  unused_scrape_jobs = [
    "kubernetes-api-servers", "kubernetes-nodes", "kubernetes-nodes-cadvisor",
    "kubernetes-service-endpoints", "kubernetes-service-endpoints-slow",
    "prometheus-pushgateway", "kubernetes-services", "kubernetes-pods-slow",
  ]
}

ephemeral "random_password" "grafana" {
  length  = 24
  special = false
}

resource "kubernetes_secret_v1" "grafana" {
  metadata {
    name      = "grafana-admin"
    namespace = kubernetes_namespace_v1.monitoring.metadata[0].name
  }
  data_wo = {
    "admin-user"     = "admin"
    "admin-password" = ephemeral.random_password.grafana.result
  }
  data_wo_revision = var.secret_revision
}

resource "kubernetes_secret_v1" "monitoring_tls" {
  metadata {
    name      = "open-notebook-tls"
    namespace = kubernetes_namespace_v1.monitoring.metadata[0].name
  }
  type = "kubernetes.io/tls"
  data_wo = {
    "tls.crt" = file("${var.tls_dir}/tls.crt")
    "tls.key" = file("${var.tls_dir}/tls.key")
  }
  data_wo_revision = local.tls_revision
}

resource "helm_release" "grafana" {
  name       = "grafana"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  repository = "https://grafana-community.github.io/helm-charts"
  chart      = "grafana"
  version    = "14.6.1"
  # On a fresh cluster the first start takes longer than the default five minutes.
  timeout = 900

  values = [yamlencode({
    admin = { existingSecret = kubernetes_secret_v1.grafana.metadata[0].name }
    # Dashboards and data sources come from code, so nothing needs to be stored.
    persistence = { enabled = false }
    resources = {
      # Grafana 13 needs about 300 MiB while starting; 256 MiB was killed (measured).
      requests = { cpu = "20m", memory = "200Mi" }
      limits   = { memory = "400Mi" }
    }
    ingress = {
      enabled = true
      hosts   = ["grafana.open-notebook.localhost"]
      tls     = [{ secretName = "open-notebook-tls", hosts = ["grafana.open-notebook.localhost"] }]
    }
    datasources = {
      "datasources.yaml" = {
        apiVersion = 1
        datasources = [{
          name      = "Prometheus"
          uid       = "prometheus"
          type      = "prometheus"
          url       = "http://prometheus-server.monitoring.svc"
          isDefault = true
        }]
      }
    }
    dashboardProviders = {
      "dashboardproviders.yaml" = {
        apiVersion = 1
        providers = [{
          name    = "open-notebook"
          folder  = "Open Notebook"
          type    = "file"
          options = { path = "/var/lib/grafana/dashboards/open-notebook" }
        }]
      }
    }
    dashboards = {
      "open-notebook" = {
        overview = { json = file("${path.module}/../../observability/dashboards/overview.json") }
      }
    }
  })]
}
