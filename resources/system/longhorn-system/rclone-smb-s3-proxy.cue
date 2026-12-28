package kube

k: Deployment: "rclone-smb-s3-proxy": spec: template: spec: {
	containers: [{
		image: "nixery.dev/rclone"
		command: [
			"rclone",
			"serve",
			"s3",
			"--addr=:8080",
			"--auth-key=$(AWS_ACCESS_KEY_ID),$(AWS_SECRET_ACCESS_KEY)",
			"remote:/Backups",
		]
		ports: [{
			name:          "http"
			containerPort: 8080
		}]
		envFrom: [{
			secretRef: name: "longhorn-backup-creds"
		}]
		env: [{
			name:  "HOME"
			value: "/home/rclone"
		}]
		livenessProbe: {
			exec: command: ["rclone", "lsf", "--max-depth", "1", "--s3-provider", "Other", "--s3-endpoint", "http://127.0.0.1:8080", "--s3-env-auth", "--s3-no-check-bucket", "--s3-force-path-style", ":s3:longhorn/backupstore/volumes"]
			initialDelaySeconds: 15
			periodSeconds:       30
			timeoutSeconds:      10
			failureThreshold:    3
		}
		volumeMounts: [{
			name:      "config"
			mountPath: "/home/rclone/.config/rclone"
		}]
	}]
	volumes: [{
		name: "config"
		secret: secretName: "rclone-config"
	}]
}

k: Service: "rclone-smb-s3-proxy": {}
