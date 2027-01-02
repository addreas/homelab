package kube

k: HelmRepository: longhorn: spec: url: "https://charts.longhorn.io"

k: HelmRelease: longhorn: spec: {
	chart: spec: {
		chart:   "longhorn"
		version: "1.13.0"
	}
	values: {
		csi: kubeletRootDir: "/var/lib/kubelet"
		global: tolerations: [{
			key:    "node-role.kubernetes.io/control-plane"
			effect: "NoSchedule"
		}]
		longhornManager: nodeSelector: "node-role.kubernetes.io/longhorn": ""
		defaultSettings: {
			defaultReplicaCount: 2
			replicaAutoBalance:  "best-effort"
			autoSalvage:         true

			allowNodeDrainWithLastHealthyReplica: true

			backupTarget:                 "s3://longhorn@us-east-1/"
			backupTargetCredentialSecret: "longhorn-backup-creds"
			failedBackupTTL:              2160

			createDefaultDiskLabeledNodes: true
			v2DataEngine:                  true
			dataEngineInterruptModeEnabled: v2: "true"
			defaultDataLocality: "best-effort"

			replicaReplenishmentWaitInterval: 3600
			snapshotDataIntegrityImmediateCheckAfterSnapshotCreation: {
				v1: "false"
				v2: "true"
			}
		}
		persistence: {
			dataEngine:               "v2"
			defaultClassReplicaCount: 2
			defaultDataLocality:      "best-effort"
		}
	}
}

k: LonghornBackupTarget: "default": spec: {
	backupTargetURL:  "s3://longhorn@us-east-1/"
	credentialSecret: "longhorn-backup-creds"
	pollInterval:     "5m0s"
}

k: GitRepository: "external-snapshotter": spec: {
	ref: branch: "master"
	url: "https://github.com/kubernetes-csi/external-snapshotter"
	ignore: """
		/*
		!/client/config/
		"""
}

k: Kustomization: "external-snapshotter": spec: path: "./client/config/crd"
