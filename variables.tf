variable "argocd_namespace" {
  description = "Namespace for ArgoCD"
  type        = string
  default     = "argocd"
}

variable "argocd_release_name" {
  description = "Helm release name for ArgoCD"
  type        = string
  default     = "argocd"
}

variable "argocd_chart_version" {
  description = "ArgoCD Helm chart version"
  type        = string
  default     = "6.0.0"
}

variable "argocd_hostname" {
  description = "ArgoCD hostname for ingress"
  type        = string
  default     = "argocd.thanhtamhcmut.site"
}