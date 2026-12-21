package v1beta1

import (
	"strings"
	"time"
)

#VMServiceScrape: {
	// NOTE(cue-fix): the spread operator below may not be needed: it only matters
	// if the value is a closed struct, or closes a nested struct at a path which
	// the enclosing struct also declares.
	_embeddedResource...

	// APIVersion defines the versioned schema of this representation of an object.
	// Servers should convert recognized schemas to the latest internal value, and
	// may reject unrecognized values.
	// More info:
	// https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources
	apiVersion?: string

	// Kind is a string value representing the REST resource this object represents.
	// Servers may infer this from the endpoint the client submits requests to.
	// Cannot be updated.
	// In CamelCase.
	// More info:
	// https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds
	kind?:     string
	metadata?: {}

	// VMServiceScrapeSpec defines the desired state of VMServiceScrape
	spec!: {
		// AttachMetadata configures metadata attaching from service discovery
		attach_metadata?: {
			// Namespace instructs vmagent or vmsingle to add namespace specific metadata from service discovery
			// Valid for roles: pod, service, endpoints, endpointslice, ingress.
			namespace?: bool

			// Node instructs vmagent or vmsingle to add node specific metadata from service discovery
			// Valid for roles: pod, endpoints, endpointslice.
			node?: bool
		}

		// DiscoveryRole - defines kubernetes_sd role for objects discovery.
		// by default, its endpoints.
		// can be changed to service or endpointslices.
		// note, that with service setting, you have to use port: "name"
		// and cannot use targetPort for endpoints.
		discoveryRole?: "endpoints" | "service" | "endpointslices" | "endpointslice"

		// A list of endpoints allowed as part of this ServiceScrape.
		endpoints!: [...{
			// AttachMetadata configures metadata attaching from service discovery
			attach_metadata?: {
				// Namespace instructs vmagent or vmsingle to add namespace specific metadata from service discovery
				// Valid for roles: pod, service, endpoints, endpointslice, ingress.
				namespace?: bool

				// Node instructs vmagent or vmsingle to add node specific metadata from service discovery
				// Valid for roles: pod, endpoints, endpointslice.
				node?: bool
			}

			// Authorization with http header Authorization
			authorization?: {
				// Reference to the secret with value for authorization
				credentials?: {
					// The key of the secret to select from. Must be a valid secret key.
					key!: string

					// Name of the referent.
					// This field is effectively required, but due to backwards compatibility is
					// allowed to be empty. Instances of this type with an empty value here are
					// almost certainly wrong.
					// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
					name?: string

					// Specify whether the Secret or its key must be defined
					optional?: bool
				}

				// File with value for authorization
				credentialsFile?: string

				// Type of authorization, default to bearer
				type?: string
			}

			// BasicAuth allow an endpoint to authenticate over basic authentication
			basicAuth?: {
				// Password defines reference for secret with password value
				// The secret needs to be in the same namespace as scrape object
				password?: {
					// The key of the secret to select from. Must be a valid secret key.
					key!: string

					// Name of the referent.
					// This field is effectively required, but due to backwards compatibility is
					// allowed to be empty. Instances of this type with an empty value here are
					// almost certainly wrong.
					// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
					name?: string

					// Specify whether the Secret or its key must be defined
					optional?: bool
				}

				// PasswordFile defines path to password file at disk
				// must be pre-mounted
				password_file?: string

				// Username defines reference for secret with username value
				// The secret needs to be in the same namespace as scrape object
				username?: {
					// The key of the secret to select from. Must be a valid secret key.
					key!: string

					// Name of the referent.
					// This field is effectively required, but due to backwards compatibility is
					// allowed to be empty. Instances of this type with an empty value here are
					// almost certainly wrong.
					// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
					name?: string

					// Specify whether the Secret or its key must be defined
					optional?: bool
				}
			}

			// File to read bearer token for scraping targets.
			bearerTokenFile?: string

			// Secret to mount to read bearer token for scraping targets. The secret
			// needs to be in the same namespace as the scrape object and accessible by
			// the victoria-metrics operator.
			bearerTokenSecret?:
				null | {
					// The key of the secret to select from. Must be a valid secret key.
					key!: string

					// Name of the referent.
					// This field is effectively required, but due to backwards compatibility is
					// allowed to be empty. Instances of this type with an empty value here are
					// almost certainly wrong.
					// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
					name?: string

					// Specify whether the Secret or its key must be defined
					optional?: bool
				}

			// FollowRedirects controls redirects for scraping.
			follow_redirects?: bool

			// HonorLabels chooses the metric's labels on collisions with target labels.
			honorLabels?: bool

			// HonorTimestamps controls whether vmagent or vmsingle respects the timestamps
			// present in scraped data.
			honorTimestamps?: bool

			// Interval at which metrics should be scraped
			interval?: string

			// MaxScrapeSize defines a maximum size of scraped data for a job
			max_scrape_size?: string

			// MetricRelabelConfigs to apply to samples after scrapping.
			metricRelabelConfigs?: [...{
				// Action to perform based on regex matching. Default is 'replace'
				action?: string

				// If represents metricsQL match expression (or list of expressions): '{__name__=~"foo_.*"}'
				if?: null | bool | number | string | [...] | {
					...
				}

				// Labels is used together with Match for `action: graphite`
				labels?: [string]: string

				// Match is used together with Labels for `action: graphite`
				match?: string

				// Modulus to take of the hash of the source label values.
				modulus?: int64 & int

				// Regular expression against which the extracted value is matched. Default is '(.*)'
				// victoriaMetrics supports multiline regex joined with |
				// https://docs.victoriametrics.com/victoriametrics/vmagent/#relabeling-enhancements
				regex?: null | bool | number | string | [...] | {
					...
				}

				// Replacement value against which a regex replace is performed if the
				// regular expression matches. Regex capture groups are available. Default is '$1'
				replacement?: string

				// Separator placed between concatenated source label values. default is ';'.
				separator?: string

				// UnderScoreSourceLabels - additional form of source labels source_labels
				// for compatibility with original relabel config.
				// if set both sourceLabels and source_labels, sourceLabels has priority.
				// for details https://github.com/VictoriaMetrics/operator/issues/131
				source_labels?: [...string]

				// The source labels select values from existing labels. Their content is concatenated
				// using the configured separator and matched against the configured regular expression
				// for the replace, keep, and drop actions.
				sourceLabels?: [...string]

				// UnderScoreTargetLabel - additional form of target label - target_label
				// for compatibility with original relabel config.
				// if set both targetLabel and target_label, targetLabel has priority.
				// for details https://github.com/VictoriaMetrics/operator/issues/131
				target_label?: string

				// Label to which the resulting value is written in a replace action.
				// It is mandatory for replace actions. Regex capture groups are available.
				targetLabel?: string
			}]

			// OAuth2 defines auth configuration
			oauth2?: {
				// The secret or configmap containing the OAuth2 client id
				client_id!: {
					// ConfigMap containing data to use for the targets.
					configMap?: {
						// The key to select from the ConfigMap's Data field.
						// Keys in the BinaryData field are not currently propagated to container env vars.
						key!: string

						// Name of the referent.
						// This field is effectively required, but due to backwards compatibility is
						// allowed to be empty. Instances of this type with an empty value here are
						// almost certainly wrong.
						// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
						name?: string

						// Specify whether the ConfigMap or its key must be defined
						optional?: bool
					}

					// Secret containing data to use for the targets.
					secret?: {
						// The key of the secret to select from. Must be a valid secret key.
						key!: string

						// Name of the referent.
						// This field is effectively required, but due to backwards compatibility is
						// allowed to be empty. Instances of this type with an empty value here are
						// almost certainly wrong.
						// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
						name?: string

						// Specify whether the Secret or its key must be defined
						optional?: bool
					}
				}

				// The secret containing the OAuth2 client secret
				client_secret?: {
					// The key of the secret to select from. Must be a valid secret key.
					key!: string

					// Name of the referent.
					// This field is effectively required, but due to backwards compatibility is
					// allowed to be empty. Instances of this type with an empty value here are
					// almost certainly wrong.
					// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
					name?: string

					// Specify whether the Secret or its key must be defined
					optional?: bool
				}

				// ClientSecretFile defines path for client secret file.
				client_secret_file?: string

				// Parameters to append to the token URL
				endpoint_params?: [string]: string

				// The proxy URL for token_url connection
				// Is only supported by Scrape objects family
				proxy_url?: string

				// OAuth2 scopes used for the token request
				scopes?: [...string]

				// TLSConfig for token_url connection
				// Is only supported by Scrape objects family
				tls_config?: null | bool | number | string | [...] | {
					...
				}

				// The URL to fetch the token from
				token_url!: strings.MinRunes(
					1,
				)
			}

			// Optional HTTP URL parameters
			params?: [string]: [...string]

			// HTTP path to scrape for metrics.
			path?: string

			// Name of the port exposed at Service.
			port?: string

			// ProxyURL eg http://proxyserver:2195 Directs scrapes to proxy through this endpoint.
			proxyURL?: string

			// RelabelConfigs to apply to samples during service discovery.
			relabelConfigs?: [...{
				// Action to perform based on regex matching. Default is 'replace'
				action?: string

				// If represents metricsQL match expression (or list of expressions): '{__name__=~"foo_.*"}'
				if?: null | bool | number | string | [...] | {
					...
				}

				// Labels is used together with Match for `action: graphite`
				labels?: [string]: string

				// Match is used together with Labels for `action: graphite`
				match?: string

				// Modulus to take of the hash of the source label values.
				modulus?: int64 & int

				// Regular expression against which the extracted value is matched. Default is '(.*)'
				// victoriaMetrics supports multiline regex joined with |
				// https://docs.victoriametrics.com/victoriametrics/vmagent/#relabeling-enhancements
				regex?: null | bool | number | string | [...] | {
					...
				}

				// Replacement value against which a regex replace is performed if the
				// regular expression matches. Regex capture groups are available. Default is '$1'
				replacement?: string

				// Separator placed between concatenated source label values. default is ';'.
				separator?: string

				// UnderScoreSourceLabels - additional form of source labels source_labels
				// for compatibility with original relabel config.
				// if set both sourceLabels and source_labels, sourceLabels has priority.
				// for details https://github.com/VictoriaMetrics/operator/issues/131
				source_labels?: [...string]

				// The source labels select values from existing labels. Their content is concatenated
				// using the configured separator and matched against the configured regular expression
				// for the replace, keep, and drop actions.
				sourceLabels?: [...string]

				// UnderScoreTargetLabel - additional form of target label - target_label
				// for compatibility with original relabel config.
				// if set both targetLabel and target_label, targetLabel has priority.
				// for details https://github.com/VictoriaMetrics/operator/issues/131
				target_label?: string

				// Label to which the resulting value is written in a replace action.
				// It is mandatory for replace actions. Regex capture groups are available.
				targetLabel?: string
			}]

			// SampleLimit defines per-scrape limit on number of scraped samples that will be accepted.
			sampleLimit?: int

			// HTTP scheme to use for scraping.
			scheme?: "http" | "https" | "HTTPS" | "HTTP"

			// ScrapeInterval is the same as Interval and has priority over it.
			// one of scrape_interval or interval can be used
			scrape_interval?: string

			// Timeout after which the scrape is ended
			scrapeTimeout?: string

			// SeriesLimit defines per-scrape limit on number of unique time series
			// a single target can expose during all the scrapes on the time window of 24h.
			seriesLimit?: int

			// TargetPort
			// Name or number of the pod port this endpoint refers to. Mutually exclusive with port.
			targetPort?: matchN(>=1, [int, string]) & (int | string)

			// TLSConfig configuration to use when scraping the endpoint
			tlsConfig?: {
				// Struct containing the CA cert to use for the targets.
				ca?: {
					// ConfigMap containing data to use for the targets.
					configMap?: {
						// The key to select from the ConfigMap's Data field.
						// Keys in the BinaryData field are not currently propagated to container env vars.
						key!: string

						// Name of the referent.
						// This field is effectively required, but due to backwards compatibility is
						// allowed to be empty. Instances of this type with an empty value here are
						// almost certainly wrong.
						// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
						name?: string

						// Specify whether the ConfigMap or its key must be defined
						optional?: bool
					}

					// Secret containing data to use for the targets.
					secret?: {
						// The key of the secret to select from. Must be a valid secret key.
						key!: string

						// Name of the referent.
						// This field is effectively required, but due to backwards compatibility is
						// allowed to be empty. Instances of this type with an empty value here are
						// almost certainly wrong.
						// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
						name?: string

						// Specify whether the Secret or its key must be defined
						optional?: bool
					}
				}

				// Path to the CA cert in the container to use for the targets.
				caFile?: string

				// Struct containing the client cert file for the targets.
				cert?: {
					// ConfigMap containing data to use for the targets.
					configMap?: {
						// The key to select from the ConfigMap's Data field.
						// Keys in the BinaryData field are not currently propagated to container env vars.
						key!: string

						// Name of the referent.
						// This field is effectively required, but due to backwards compatibility is
						// allowed to be empty. Instances of this type with an empty value here are
						// almost certainly wrong.
						// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
						name?: string

						// Specify whether the ConfigMap or its key must be defined
						optional?: bool
					}

					// Secret containing data to use for the targets.
					secret?: {
						// The key of the secret to select from. Must be a valid secret key.
						key!: string

						// Name of the referent.
						// This field is effectively required, but due to backwards compatibility is
						// allowed to be empty. Instances of this type with an empty value here are
						// almost certainly wrong.
						// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
						name?: string

						// Specify whether the Secret or its key must be defined
						optional?: bool
					}
				}

				// Path to the client cert file in the container for the targets.
				certFile?: string

				// Disable target certificate validation.
				insecureSkipVerify?: bool

				// Path to the client key file in the container for the targets.
				keyFile?: string

				// Secret containing the client key file for the targets.
				keySecret?: {
					// The key of the secret to select from. Must be a valid secret key.
					key!: string

					// Name of the referent.
					// This field is effectively required, but due to backwards compatibility is
					// allowed to be empty. Instances of this type with an empty value here are
					// almost certainly wrong.
					// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
					name?: string

					// Specify whether the Secret or its key must be defined
					optional?: bool
				}

				// Used to verify the hostname for the targets.
				serverName?: string
			}

			// VMScrapeParams defines VictoriaMetrics specific scrape parameters
			vm_scrape_params?: {
				// DisableCompression
				disable_compression?: bool

				// disable_keepalive allows disabling HTTP keep-alive when scraping targets.
				// By default, HTTP keep-alive is enabled, so TCP connections to scrape targets
				// could be reused.
				// See https://docs.victoriametrics.com/victoriametrics/vmagent/#scrape_config-enhancements
				disable_keep_alive?: bool

				// Headers allows sending custom headers to scrape targets
				// must be in of semicolon separated header with it's value
				// eg:
				// headerName: headerValue
				// vmagent and vmsingle support since 1.79.0 version
				headers?:          [...string]
				no_stale_markers?: bool

				// ProxyClientConfig configures proxy auth settings for scraping
				// See feature description
				// https://docs.victoriametrics.com/victoriametrics/vmagent/#scraping-targets-via-a-proxy
				proxy_client_config?: {
					// Authorization with http header Authorization
					authorization?: {
						// Reference to the secret with value for authorization
						credentials?: {
							// The key of the secret to select from. Must be a valid secret key.
							key!: string

							// Name of the referent.
							// This field is effectively required, but due to backwards compatibility is
							// allowed to be empty. Instances of this type with an empty value here are
							// almost certainly wrong.
							// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
							name?: string

							// Specify whether the Secret or its key must be defined
							optional?: bool
						}

						// File with value for authorization
						credentialsFile?: string

						// Type of authorization, default to bearer
						type?: string
					}

					// BasicAuth allows proxy to authenticate over basic authentication
					basic_auth?: {
						// Password defines reference for secret with password value
						// The secret needs to be in the same namespace as scrape object
						password?: {
							// The key of the secret to select from. Must be a valid secret key.
							key!: string

							// Name of the referent.
							// This field is effectively required, but due to backwards compatibility is
							// allowed to be empty. Instances of this type with an empty value here are
							// almost certainly wrong.
							// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
							name?: string

							// Specify whether the Secret or its key must be defined
							optional?: bool
						}

						// PasswordFile defines path to password file at disk
						// must be pre-mounted
						password_file?: string

						// Username defines reference for secret with username value
						// The secret needs to be in the same namespace as scrape object
						username?: {
							// The key of the secret to select from. Must be a valid secret key.
							key!: string

							// Name of the referent.
							// This field is effectively required, but due to backwards compatibility is
							// allowed to be empty. Instances of this type with an empty value here are
							// almost certainly wrong.
							// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
							name?: string

							// Specify whether the Secret or its key must be defined
							optional?: bool
						}
					}

					// Secret to mount to read bearer token for scraping targets proxy auth. The secret
					// needs to be in the same namespace as the scrape object and accessible by
					// the victoria-metrics operator.
					bearer_token?:
						null | {
							// The key of the secret to select from. Must be a valid secret key.
							key!: string

							// Name of the referent.
							// This field is effectively required, but due to backwards compatibility is
							// allowed to be empty. Instances of this type with an empty value here are
							// almost certainly wrong.
							// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
							name?: string

							// Specify whether the Secret or its key must be defined
							optional?: bool
						}

					// BearerTokenFile defines file to read bearer token from for proxy auth.
					bearer_token_file?: string

					// OAuth2 defines auth configuration
					oauth2?: {
						// The secret or configmap containing the OAuth2 client id
						client_id!: {
							// ConfigMap containing data to use for the targets.
							configMap?: {
								// The key to select from the ConfigMap's Data field.
								// Keys in the BinaryData field are not currently propagated to container env vars.
								key!: string

								// Name of the referent.
								// This field is effectively required, but due to backwards compatibility is
								// allowed to be empty. Instances of this type with an empty value here are
								// almost certainly wrong.
								// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
								name?: string

								// Specify whether the ConfigMap or its key must be defined
								optional?: bool
							}

							// Secret containing data to use for the targets.
							secret?: {
								// The key of the secret to select from. Must be a valid secret key.
								key!: string

								// Name of the referent.
								// This field is effectively required, but due to backwards compatibility is
								// allowed to be empty. Instances of this type with an empty value here are
								// almost certainly wrong.
								// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
								name?: string

								// Specify whether the Secret or its key must be defined
								optional?: bool
							}
						}

						// The secret containing the OAuth2 client secret
						client_secret?: {
							// The key of the secret to select from. Must be a valid secret key.
							key!: string

							// Name of the referent.
							// This field is effectively required, but due to backwards compatibility is
							// allowed to be empty. Instances of this type with an empty value here are
							// almost certainly wrong.
							// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
							name?: string

							// Specify whether the Secret or its key must be defined
							optional?: bool
						}

						// ClientSecretFile defines path for client secret file.
						client_secret_file?: string

						// Parameters to append to the token URL
						endpoint_params?: [string]: string

						// The proxy URL for token_url connection
						// Is only supported by Scrape objects family
						proxy_url?: string

						// OAuth2 scopes used for the token request
						scopes?: [...string]

						// TLSConfig for token_url connection
						// Is only supported by Scrape objects family
						tls_config?: null | bool | number | string | [...] | {
							...
						}

						// The URL to fetch the token from
						token_url!: strings.MinRunes(
							1,
						)
					}

					// TLSConfig configuration to use when scraping the endpoint
					tls_config?: null | bool | number | string | [...] | {
						...
					}
				}
				scrape_align_interval?: string
				scrape_offset?:         string
				stream_parse?:          bool
			}
		}]

		// The label to use to retrieve the job name from.
		jobLabel?: string

		// Selector to select which namespaces the Endpoints objects are discovered from.
		namespaceSelector?: {
			// Boolean describing whether all namespaces are selected in contrast to a
			// list restricting them.
			any?: bool

			// List of namespace names.
			matchNames?: [...string]
		}

		// PodTargetLabels transfers labels on the Kubernetes Pod onto the target.
		podTargetLabels?: [...string]

		// SampleLimit defines per-scrape limit on number of scraped samples that will be accepted.
		sampleLimit?: int

		// ScrapeClass defined scrape class to apply
		scrapeClass?: string

		// Selector to select Endpoints objects by corresponding Service labels.
		selector?: {
			// matchExpressions is a list of label selector requirements. The requirements are ANDed.
			matchExpressions?: [...{
				// key is the label key that the selector applies to.
				key!: string

				// operator represents a key's relationship to a set of values.
				// Valid operators are In, NotIn, Exists and DoesNotExist.
				operator!: string

				// values is an array of string values. If the operator is In or NotIn,
				// the values array must be non-empty. If the operator is Exists or DoesNotExist,
				// the values array must be empty. This array is replaced during a strategic
				// merge patch.
				values?: [...string]
			}]

			// matchLabels is a map of {key,value} pairs. A single {key,value} in the matchLabels
			// map is equivalent to an element of matchExpressions, whose key field is "key", the
			// operator is "In", and the values array contains only "value". The requirements are ANDed.
			matchLabels?: [string]: string
		}

		// SeriesLimit defines per-scrape limit on number of unique time series
		// a single target can expose during all the scrapes on the time window of 24h.
		seriesLimit?: int

		// TargetLabels transfers labels on the Kubernetes Service onto the target.
		targetLabels?: [...string]
	}

	// ScrapeObjectStatus defines the observed state of ScrapeObjects
	//
	// `updateStatus` is set to `operational` unless the operator cannot parse the spec,
	// in which case it is set to `failed`. It never reports whether the applications
	// selecting this object accepted its content - `conditions` carries that.
	// See https://github.com/VictoriaMetrics/operator/issues/2649
	status?: {
		// Known .status.conditions.type are: "Available", "Progressing", and "Degraded"
		conditions?: [...{
			// lastTransitionTime is the last time the condition transitioned from one status to another.
			lastTransitionTime!: time.Time

			// LastUpdateTime is the last time of given type update.
			// This value is used for status TTL update and removal
			lastUpdateTime!: time.Time

			// message is a human readable message indicating details about the transition.
			// This may be an empty string.
			message?: strings.MaxRunes(
				32768,
			)

			// observedGeneration represents the .metadata.generation that the condition was set based upon.
			// For instance, if .metadata.generation is currently 12, but the
			// .status.conditions[x].observedGeneration is 9, the condition is out of date
			// with respect to the current state of the instance.
			observedGeneration?: int64 & int & >=0

			// reason contains a programmatic identifier indicating the reason for the
			// condition's last transition.
			// Producers of specific condition types may define expected values and meanings for this field,
			// and whether the values are considered a guaranteed API.
			// The value should be a CamelCase string.
			// This field may not be empty.
			reason!: strings.MaxRunes(
				1024,
			) & strings.MinRunes(
				1,
			)

			// status of the condition, one of True, False, Unknown.
			status!: "True" | "False" | "Unknown"

			// Type of condition in CamelCase or in name.namespace.resource.victoriametrics.com/CamelCase.
			type!: strings.MaxRunes(
				316,
			)
		}]

		// ObservedGeneration defines current generation picked by operator for the
		// reconcile
		observedGeneration?: int64 & int

		// Reason defines human readable error reason
		reason?: string

		// UpdateStatus defines a status for update rollout
		updateStatus?: string
	}

	_embeddedResource: {
		apiVersion!: string
		kind!:       string
		metadata?: {
			...
		}
	}
	apiVersion: "operator.victoriametrics.com/v1beta1"
	kind:       "VMServiceScrape"
	metadata!: {
		name!:      string
		namespace!: string
		labels?: [string]:      string
		annotations?: [string]: string
		...
	}
}
