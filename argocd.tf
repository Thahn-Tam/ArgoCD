terraform {
  required_version = ">= 1.0"
  
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.24"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
  }
}

# Parse kubeconfig file
locals {
  kubeconfig = yamldecode(file("${path.module}/kubeconfig.yaml"))
  
  cluster_ca   = local.kubeconfig.clusters[0].cluster.certificate-authority-data
  cluster_host = local.kubeconfig.clusters[0].cluster.server
  user_token   = local.kubeconfig.users[0].user.token
}

# Configure Kubernetes provider
provider "kubernetes" {
  host                   = local.cluster_host
  cluster_ca_certificate = base64decode(local.cluster_ca)
  token                  = local.user_token
}

# Configure Helm provider
provider "helm" {
  kubernetes {
    host                   = local.cluster_host
    cluster_ca_certificate = base64decode(local.cluster_ca)
    token                  = local.user_token
  }
}

# Create ArgoCD namespace
resource "kubernetes_namespace" "argocd" {
  metadata {
    name = var.argocd_namespace
    
    labels = {
      name        = var.argocd_namespace
      managed-by  = "terraform"
    }
  }
}

# Install ArgoCD via Helm
resource "helm_release" "argocd" {
  name       = var.argocd_release_name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  namespace  = kubernetes_namespace.argocd.metadata[0].name
  version    = var.argocd_chart_version

  values = [
    file("${path.module}/argocd-values.yaml")
  ]

  # Override values if needed
  set {
    name  = "server.ingress.hostname"
    value = var.argocd_hostname
  }

  set {
    name  = "server.ingress.extraTls[0].hosts[0]"
    value = var.argocd_hostname
  }

  depends_on = [kubernetes_namespace.argocd]
}

# Output ArgoCD URL
output "argocd_url" {
  value       = "https://${var.argocd_hostname}"
  description = "ArgoCD URL"
}

# Output command to get admin password
output "argocd_admin_password_command" {
  value       = "kubectl -n ${var.argocd_namespace} get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
  description = "Command to retrieve ArgoCD admin password"
}

# Output namespace
output "argocd_namespace" {
  value       = kubernetes_namespace.argocd.metadata[0].name
  description = "ArgoCD namespace"
}