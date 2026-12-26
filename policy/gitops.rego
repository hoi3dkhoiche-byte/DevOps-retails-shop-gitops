package main

import rego.v1

# 1. Require immutable @sha256 digests on all Retail application workloads (Deployment & Rollout)
deny contains msg if {
	input.kind in {"Deployment", "Rollout"}
	some container in input.spec.template.spec.containers
	not regex.match(`^.+@sha256:[0-9a-f]{64}$`, container.image)
	msg := sprintf("%s/%s container %q must pin an immutable @sha256 digest (got %q)", [input.kind, input.metadata.name, container.name, container.image])
}

# 2. Forbid :latest on any container image across all workloads
deny contains msg if {
	input.kind in {"Deployment", "Rollout", "StatefulSet", "DaemonSet", "Job"}
	some container in input.spec.template.spec.containers
	endswith(container.image, ":latest")
	msg := sprintf("%s/%s container %q must not use :latest", [input.kind, input.metadata.name, container.name])
}

# 3. Require ALB target-type=ip and inbound-cidrs (when hostless) on Ingress
deny contains msg if {
	input.kind == "Ingress"
	input.metadata.annotations["alb.ingress.kubernetes.io/target-type"] != "ip"
	msg := sprintf("Ingress/%s must set alb.ingress.kubernetes.io/target-type=ip", [input.metadata.name])
}

deny contains msg if {
	input.kind == "Ingress"
	some rule in input.spec.rules
	not rule.host
	cidrs := object.get(input.metadata.annotations, "alb.ingress.kubernetes.io/inbound-cidrs", "")
	cidrs == ""
	msg := sprintf("Hostless Ingress/%s must restrict alb.ingress.kubernetes.io/inbound-cidrs", [input.metadata.name])
}

# 4. Require namespace-scoped SecretStore (never ClusterSecretStore) on ExternalSecret
deny contains msg if {
	input.kind == "ExternalSecret"
	input.spec.secretStoreRef.kind != "SecretStore"
	msg := sprintf("ExternalSecret/%s must reference a namespace-scoped SecretStore, not %q", [input.metadata.name, input.spec.secretStoreRef.kind])
}

# 5. Enforce manual sync on retail-prod service Applications
deny contains msg if {
	input.kind == "Application"
	startswith(input.metadata.name, "retail-prod-")
	input.metadata.name != "retail-prod-configuration"
	input.spec.syncPolicy.automated
	msg := sprintf("Production Application/%s must not enable automated sync", [input.metadata.name])
}

# 6. Require valid Sync-Wave annotations on Argo CD bootstrap Applications
deny contains msg if {
	input.kind == "Application"
	input.metadata.name in {"retail-argocd-secrets", "retail-platform-resources", "external-secrets", "argo-rollouts", "aws-load-balancer-controller", "kube-prometheus-stack", "loki", "alloy"}
	wave := object.get(input.metadata.annotations, "argocd.argoproj.io/sync-wave", "")
	not regex.match(`^-?[0-9]+$`, wave)
	msg := sprintf("Application/%s must declare an integer argocd.argoproj.io/sync-wave", [input.metadata.name])
}

# 7. Require immutable commit SHA and digest parameters on retail-{dev,prod}-* Applications
deny contains msg if {
	input.kind == "Application"
	regex.match(`^retail-(dev|prod)-(ui|catalog|cart|checkout|orders)$`, input.metadata.name)
	src := input.spec.sources[0]
	not regex.match(`^[0-9a-f]{40}$`, src.targetRevision)
	msg := sprintf("Application/%s source targetRevision must be a 40-char commit SHA", [input.metadata.name])
}

# 8. Require default-deny NetworkPolicy to cover both Ingress and Egress
deny contains msg if {
	input.kind == "NetworkPolicy"
	input.metadata.name == "default-deny"
	types := {t | some t in input.spec.policyTypes}
	types != {"Ingress", "Egress"}
	msg := "NetworkPolicy/default-deny must enforce both Ingress and Egress"
}
