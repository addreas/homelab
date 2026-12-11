package kube

k: HelmRepository: grafana: spec: url: "https://grafana.github.io/helm-charts/"

k: HelmRelease: "grafana-operator": spec: {
	chart: spec: {
		chart:   "grafana-operator"
		version: "5.26.0"
		sourceRef: name: "grafana"
	}
	values: defaultResyncPeriod: "1m"
}
