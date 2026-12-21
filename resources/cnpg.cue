package kube

k: PostgresCluster: [string]~(Name,_): {
	_backup?: string

	if _backup != _|_ {
		spec: plugins: [{
			name:          "barman-cloud.cloudnative-pg.io"
			isWALArchiver: true
			parameters: {
				barmanObjectName: "nas-s3"
				// NOTE(cue-fix): the spread operator below may not be needed: it only matters
				// if the value is a closed struct, or closes a nested struct at a path which
				// the enclosing struct also declares.
				serverName: Name...
			}
		}]
	}
}

for Name, cluster in k.PostgresCluster if cluster._backup != _|_ {
	let ns = cluster.metadata.namespace

	if _secrets.CNPG_ACCESS_KEY_ID != _|_ {
		k: Secret: "\(ns)/cnpg-s3": stringData: {
			// NOTE(cue-fix): the spread operator below may not be needed: it only matters
			// if the value is a closed struct, or closes a nested struct at a path which
			// the enclosing struct also declares.
			ACCESS_KEY_ID: _secrets.CNPG_ACCESS_KEY_ID...
			// NOTE(cue-fix): the spread operator below may not be needed: it only matters
			// if the value is a closed struct, or closes a nested struct at a path which
			// the enclosing struct also declares.
			ACCESS_SECRET_KEY: _secrets.CNPG_SECRET_ACCESS_KEY...
		}
	}

	k: PostgresObjectStore: "\(ns)/nas-s3": spec: {
		configuration: {
			destinationPath: "s3://cnpg-backups/\(ns)"
			endpointURL:     "http://rclone-cnpg-s3-proxy.cnpg-system.svc.cluster.local:8080"
			s3Credentials: {
				accessKeyId: {
					name: "cnpg-s3"
					key:  "ACCESS_KEY_ID"
				}
				secretAccessKey: {
					name: "cnpg-s3"
					key:  "ACCESS_SECRET_KEY"
				}
			}
			wal: compression: "gzip"
		}
		retentionPolicy: "14d"
		instanceSidecarConfiguration: retentionPolicyIntervalSeconds: 1800
	}

	k: PostgresScheduledBackup: "\(ns)/\(Name)-daily": spec: {
		// NOTE(cue-fix): the spread operator below may not be needed: it only matters
		// if the value is a closed struct, or closes a nested struct at a path which
		// the enclosing struct also declares.
		schedule:             k.PostgresCluster[Name]._backup...
		backupOwnerReference: "cluster"
		method:               "plugin"
		pluginConfiguration: name: "barman-cloud.cloudnative-pg.io"
		cluster: {
			// NOTE(cue-fix): the spread operator below may not be needed: it only matters
			// if the value is a closed struct, or closes a nested struct at a path which
			// the enclosing struct also declares.
			name: Name...
		}
	}
}
