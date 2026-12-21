@experiment(try)
package kube

import (
	"strings"

	apps_v1 "cue.dev/x/k8s.io/api/apps/v1"
	batch_v1 "cue.dev/x/k8s.io/api/batch/v1"
	core_v1 "cue.dev/x/k8s.io/api/core/v1"
	discovery_v1 "cue.dev/x/k8s.io/api/discovery/v1"
	meta_v1 "cue.dev/x/k8s.io/apimachinery/pkg/apis/meta/v1"
	networking_v1 "cue.dev/x/k8s.io/api/networking/v1"
	node_v1 "cue.dev/x/k8s.io/api/node/v1"
	policy_v1 "cue.dev/x/k8s.io/api/policy/v1"
	rbac_v1 "cue.dev/x/k8s.io/api/rbac/v1"
	storage_v1 "cue.dev/x/k8s.io/api/storage/v1"
	apiextensions_v1 "cue.dev/x/k8s.io/apiextensions-apiserver/pkg/apis/apiextensions/v1"
	apiregistration_v1 "cue.dev/x/k8s.io/kube-aggregator/pkg/apis/apiregistration/v1"

	flux_source_v1 "cue.dev/x/crd/fluxcd.io/source/v1"
	flux_notification_v1 "cue.dev/x/crd/fluxcd.io/notification/v1"
	flux_notification_v1beta3 "cue.dev/x/crd/fluxcd.io/notification/v1beta3"
	flux_kustomize_v1 "cue.dev/x/crd/fluxcd.io/kustomize/v1"
	flux_helm_v2 "cue.dev/x/crd/fluxcd.io/helm/v2"
	cue_v1 "cue.toolkit.fluxcd.io/v1"

	sealed_secrets_v1alpha1 "cue.dev/x/crd/bitnami.com/sealed-secrets/v1alpha1"

	certmanager_v1 "cue.dev/x/crd/cert-manager.io/v1"
	monitoring_v1 "cue.dev/x/crd/monitoring.coreos.com/v1"
	monitoring_v1alpha1 "cue.dev/x/crd/monitoring.coreos.com/v1alpha1"

	cilium_v2 "cilium.io/v2"
	cilium_v2alpha1 "cilium.io/v2alpha1"

	grafana_v1beta1 "grafana.integreatly.org/v1beta1"
	vm_v1beta1 "operator.victoriametrics.com/v1beta1"
	vm_v1 "operator.victoriametrics.com/v1"
	hydra_v1alpha1 "hydra.ory.sh/v1alpha1"
	cni_v1 "k8s.cni.cncf.io/v1"

	longhorn_v1beta2 "longhorn.io/v1beta2"
	cnpg_v1 "postgresql.cnpg.io/v1"
	barmancloud_v1 "barmancloud.cnpg.io/v1"

	gateway_v1 "gateway.networking.k8s.io/v1"
)

let resourceSchemas = [
	core_v1.#Namespace,
	core_v1.#ConfigMap,
	core_v1.#Endpoints,
	core_v1.#Secret,
	core_v1.#Service,
	core_v1.#ServiceAccount,
	core_v1.#Pod,
	core_v1.#PersistentVolume,
	core_v1.#PersistentVolumeClaim,
	core_v1.#LimitRange,
	core_v1.#ResourceQuota,

	apps_v1.#DaemonSet,
	apps_v1.#Deployment,
	apps_v1.#StatefulSet,

	batch_v1.#Job,
	batch_v1.#CronJob,

	discovery_v1.#EndpointSlice,

	networking_v1.#Ingress,
	networking_v1.#IngressClass,
	networking_v1.#NetworkPolicy,

	gateway_v1.#GatewayClass,
	gateway_v1.#Gateway,
	gateway_v1.#ListenerSet,
	gateway_v1.#HTTPRoute,
	gateway_v1.#GRPCRoute,
	gateway_v1.#TLSRoute,
	gateway_v1.#BackendTLSPolicy,
	gateway_v1.#ReferenceGrant,

	policy_v1.#PodDisruptionBudget,

	node_v1.#RuntimeClass,

	rbac_v1.#Role,
	rbac_v1.#RoleBinding,
	rbac_v1.#ClusterRole,
	rbac_v1.#ClusterRoleBinding,

	storage_v1.#CSIDriver,
	storage_v1.#StorageClass,

	apiextensions_v1.#CustomResourceDefinition,

	apiregistration_v1.#APIService,

	flux_source_v1.#GitRepository,
	flux_source_v1.#HelmRepository,

	flux_notification_v1beta3.#Alert,
	flux_notification_v1beta3.#Provider,
	flux_notification_v1.#Receiver,

	flux_kustomize_v1.#Kustomization,

	flux_helm_v2.#HelmRelease,

	cue_v1.#CueExport,

	sealed_secrets_v1alpha1.#SealedSecret,

	certmanager_v1.#Certificate,
	certmanager_v1.#ClusterIssuer,
	certmanager_v1.#Issuer,

	monitoring_v1.#Alertmanager,
	monitoring_v1alpha1.#AlertmanagerConfig,
	monitoring_v1.#Probe,
	monitoring_v1.#PodMonitor,
	monitoring_v1.#ServiceMonitor,
	monitoring_v1.#Prometheus,
	monitoring_v1.#PrometheusRule,

	vm_v1beta1.#VMSingle,
	vm_v1beta1.#VMAgent,
	vm_v1beta1.#VMAlert,
	vm_v1beta1.#VMAlertmanager,
	vm_v1beta1.#VMRule,
	vm_v1beta1.#VMNodeScrape,
	vm_v1beta1.#VMAuth,
	vm_v1beta1.#VMServiceScrape,
	vm_v1beta1.#VMPodScrape,
	vm_v1.#VLAgent,
	vm_v1.#VLSingle,

	grafana_v1beta1.#Grafana,
	grafana_v1beta1.#GrafanaDashboard,
	grafana_v1beta1.#GrafanaDatasource,

	cni_v1.#NetworkAttachmentDefinition,

	cilium_v2.#CiliumClusterwideNetworkPolicy,
	cilium_v2.#CiliumNetworkPolicy,
	cilium_v2.#CiliumNode,
	cilium_v2.#CiliumLoadBalancerIPPool,
	cilium_v2.#CiliumBGPClusterConfig,
	cilium_v2.#CiliumBGPPeerConfig,
	cilium_v2.#CiliumBGPAdvertisement,
	cilium_v2.#CiliumEgressGatewayPolicy,

	cilium_v2alpha1.#CiliumEgressNATPolicy,
	cilium_v2alpha1.#CiliumL2AnnouncementPolicy,
	cilium_v2alpha1.#CiliumNodeConfig,
	cilium_v2alpha1.#CiliumGatewayClassConfig,

	hydra_v1alpha1.#OAuth2Client,

]

let prefixSchemas = {
	Longhorn: [
		longhorn_v1beta2.#BackupTarget,
		longhorn_v1beta2.#Node,
		longhorn_v1beta2.#RecurringJob,
	]
	Postgres: [
		// cnpg_v1.#Backup,
		// cnpg_v1.#ClusterImageCatalog,
		cnpg_v1.#Cluster,
		cnpg_v1.#Database,
		// cnpg_v1.#FailoverQuorum,
		// cnpg_v1.#ImageCatalog,
		// cnpg_v1.#Pooler,
		// cnpg_v1.#Publication,
		cnpg_v1.#ScheduledBackup,
		// cnpg_v1.#Subscription,
		barmancloud_v1.#ObjectStore,
	]
}

let metaName = {
	$name: _

	out: {
		metadata: meta_v1.#ObjectMeta & {
			if strings.Contains($name, "/") {
				let splitName = strings.Split($name, "/")
				namespace: _ | *splitName[0]
				// NOTE(cue-fix): the spread operator below may not be needed: it only matters
				// if the value is a closed struct, or closes a nested struct at a path which
				// the enclosing struct also declares.
				name: (_ | *splitName[1])...
			}
			if !strings.Contains($name, "/") {
				// NOTE(cue-fix): the spread operator below may not be needed: it only matters
				// if the value is a closed struct, or closes a nested struct at a path which
				// the enclosing struct also declares.
				name: (_ | *$name)...
			}
		}

	}
}

k: close({
	for resource in resourceSchemas {
		(resource.kind): {
			// NOTE(cue-fix): the spread operator below may not be needed: it only matters
			// if the value is a closed struct, or closes a nested struct at a path which
			// the enclosing struct also declares.
			[string]~(name,_): (resource & (metaName & {
				// NOTE(cue-fix): the spread operator below may not be needed: it only matters
				// if the value is a closed struct, or closes a nested struct at a path which
				// the enclosing struct also declares.
				$name: name...
			}).out)...
		}
	}

	for prefix, resources in prefixSchemas
	for resource in resources {
		(prefix + resource.kind): {
			// NOTE(cue-fix): the spread operator below may not be needed: it only matters
			// if the value is a closed struct, or closes a nested struct at a path which
			// the enclosing struct also declares.
			[string]~(name,_): (resource & (metaName & {
				// NOTE(cue-fix): the spread operator below may not be needed: it only matters
				// if the value is a closed struct, or closes a nested struct at a path which
				// the enclosing struct also declares.
				$name: name...
			}).out)...
		}
	}
})

_kindfilter: string | *".*" @tag(kind)
_namefilter: string | *".*" @tag(name)

_list: {
	apiVersion: "v1"
	kind:       "List"
	items: [
		for kind, resources in k
		for resource in resources if resource.kind =~ _kindfilter && resource.metadata.name =~ _namefilter {
			// TODO(cue-fix): under the old semantics the embedding below closed the
			// enclosing struct when the comprehension fired; it no longer does.
			resource...
		},
	]
}
