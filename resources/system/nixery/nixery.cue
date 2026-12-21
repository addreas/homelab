package kube

k: Deployment: "nixery": spec: template: spec: {
	containers: [{
		image: "ghcr.io/addreas/nixery@sha256:50ddbb4c0bb88920a722926145b148461a6e54f59076be91b1ef1d9d205f7e0c"
		_env: {
			PORT: value:                   "8080"
			NIXERY_FLAKE: value:           "nixpkgs"
			NIXERY_STORAGE_BACKEND: value: "filesystem"
			NIXERY_STORAGE_PATH: value:    "/nixery/storage"
			NIXERY_CACHE_URL: value:       "file:///nixery/cache?trusted=true"
			NIXERY_TIMEOUT: value:         "300"
			NIXPKGS_ALLOW_INSECURE: value: "1"
		}
		env: [for key, value in _env {
			// TODO(cue-fix): under the old semantics the embedding below closed the
			// enclosing struct when the comprehension fired; it no longer does.
			(value & {
				// NOTE(cue-fix): the spread operator below may not be needed: it only matters
				// if the value is a closed struct, or closes a nested struct at a path which
				// the enclosing struct also declares.
				name: key...
			})...
		}]
		ports: [{
			name:          "http"
			containerPort: 8080
		}]
		resources: requests: memory: "1Gi"
		resources: limits: memory:   "7Gi"
		volumeMounts: [{
			name:      "storage"
			mountPath: "/nixery"
		}]
	}]
	volumes: [{
		name: "storage"
		persistentVolumeClaim: claimName: "sergio-nixery"
	}]
}

k: PersistentVolumeClaim: "sergio-nixery": spec: resources: requests: storage: "100Gi"
k: PersistentVolume: "sergio-nixery": spec: local: path: "/mnt/solid-data/nixery"

k: Service: "nixery": {}
