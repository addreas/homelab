package kube

k: StatefulSet: trilium: spec: {
	template: spec: containers: [{
		image:   "ghcr.io/triliumnext/trilium:v0.108.0"
		command: ["node", "./main.mjs"]
		env: [{
			name:  "TRILIUM_DATA_DIR"
			value: "/data"
		}, {
			name:  "TRILIUM_PORT"
			value: "8080"
		}]
		ports: [{
			containerPort: 8080
			name:          "http"
		}]
		volumeMounts: [{
			mountPath: "/data"
			name:      "data"
		}]
		resources: {
			limits: {
				cpu:    "2"
				memory: "1Gi"
			}
			requests: {
				cpu:    "100m"
				memory: "128Mi"
			}
		}
	}]
	volumeClaimTemplates: [{
		metadata: name: "data"
		spec: {
			accessModes: ["ReadWriteOnce"]
			resources: requests: storage: "10Gi"
		}
	}]
}

k: Service: trilium:   {}
k: HTTPRoute: trilium: {}

k: Probe: trilium: _path: "/api/health-check"
