# Flux keeps the namespaces in step with deploy/envs on the main branch.
resource "helm_release" "flux" {
  name             = "flux"
  namespace        = "flux-system"
  create_namespace = true
  repository       = "https://fluxcd-community.github.io/helm-charts"
  chart            = "flux2"
  version          = "2.20.0"

  # Only what this system uses; image automation is replaced by the release workflow.
  values = [yamlencode({
    imageAutomationController = { create = false }
    imageReflectionController = { create = false }
    notificationController    = { create = false }
    # Signature verification caches the Sigstore trust root in the home directory, which the
    # chart leaves on the read-only root file system.
    sourceController = { extraEnv = [{ name = "HOME", value = "/tmp" }] }
  })]
}

resource "helm_release" "flux_sync" {
  name       = "flux-sync"
  namespace  = "flux-system"
  repository = "https://fluxcd-community.github.io/helm-charts"
  chart      = "flux2-sync"
  version    = "1.16.0"

  values = [yamlencode({
    gitRepository = {
      spec = {
        url      = var.git_url
        ref      = { branch = var.git_branch }
        interval = "1m"
        # Only the desired state is downloaded.
        ignore = "/*\n!/deploy/envs/\n"
      }
    }
    kustomization = {
      spec = {
        path     = "./deploy/envs"
        interval = "5m"
        prune    = true
        wait     = false
      }
    }
  })]

  depends_on = [helm_release.flux, kubernetes_namespace_v1.environment]
}
