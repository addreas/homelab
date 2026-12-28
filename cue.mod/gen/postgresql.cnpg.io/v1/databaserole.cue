package v1

import (
	"strings"
	"time"
)

#DatabaseRole: {
	_embeddedResource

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
	metadata!: {}

	// Specification of the desired DatabaseRole.
	// More info:
	// https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#spec-and-status
	spec!: {
		// Whether a role bypasses every row-level security (RLS) policy.
		// Default is `false`.
		bypassrls?: bool

		// ClientCertificate configures the operator to generate and renew a TLS client
		// certificate for this role, signed by the cluster's client CA. The certificate
		// is stored in a Secret named `<databaserole-name>-client-cert`.
		// Requires login to be true.
		clientCertificate?: {
			// Duration is the lifetime of the generated client certificate, at least one
			// minute. Expressed in Go duration units, so a day has to be written as
			// hours: 90 days is `2160h`. Defaults to the operator's
			// `CERTIFICATE_DURATION` setting (90 days).
			duration?: string

			// Enabled turns on client certificate issuance for this role. When true,
			// the role must have login enabled. Defaults to true when the block is present.
			enabled?: bool

			// RenewBefore is how long before expiry the certificate is renewed, in Go
			// duration units, at most half of `duration` and only accepted together with
			// it. Defaults to the operator's `EXPIRING_CHECK_THRESHOLD` setting (7 days),
			// capped at half the lifetime. Renewal generates a new private key along with
			// the new certificate.
			renewBefore?: string
		}

		// The corresponding cluster
		cluster!: {
			// Name of the referent.
			// This field is effectively required, but due to backwards compatibility is
			// allowed to be empty. Instances of this type with an empty value here are
			// almost certainly wrong.
			// More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names
			name?: string
		}

		// Description of the role
		comment?: string

		// If the role can log in, this specifies how many concurrent
		// connections the role can make. `-1` (the default) means no limit.
		connectionLimit?: int64 & int

		// When set to `true`, the role being defined will be allowed to create
		// new databases. Specifying `false` (default) will deny a role the
		// ability to create databases.
		createdb?: bool

		// Whether the role will be permitted to create, alter, drop, comment
		// on, change the security label for, and grant or revoke membership in
		// other roles. Default is `false`.
		createrole?: bool

		// The policy for end-of-life maintenance of this role
		databaseRoleReclaimPolicy?: "delete" | "retain"

		// DisablePassword indicates that a role's password should be set to NULL in Postgres
		disablePassword?: bool

		// Ensure the role is `present` or `absent` - defaults to "present"
		ensure?: "present" | "absent"

		// List of one or more existing roles to which this role will be
		// immediately added as a new member. Default empty.
		// Changes to the list are applied to an existing role through
		// `GRANT` and `REVOKE` statements, not only at role creation.
		inRoles?: [...string]

		// Whether a role "inherits" the privileges of roles it is a member of.
		// Default is `true`.
		inherit?: bool

		// Whether the role is allowed to log in. A role having the `login`
		// attribute can be thought of as a user. Roles without this attribute
		// are useful for managing database privileges, but are not users in
		// the usual sense of the word. Default is `false`.
		login?: bool

		// Name of the role
		name!: string

		// Password configures how the operator manages the password of this role,
		// instead of requiring a pre-existing Secret through `passwordSecret` or
		// disabling it through `disablePassword`. Mutually exclusive with both.
		password?: {
			// Criteria constrains the generated password. Only meaningful when `mode`
			// is `generate`.
			criteria?: {
				// AllowRepeat allows the same character to appear more than once in the
				// generated password.
				allowRepeat?: bool

				// Digits is the number of digits in the generated password. Defaults to 25%
				// of its length, and never to more than 10: unless `allowRepeat` is set, the
				// generator cannot use the same digit twice.
				digits?: int & >=0

				// Length of the generated password.
				length?: int & <=1024 & >=8

				// NoUpper disables uppercase characters in the generated password.
				noUpper?: bool

				// SymbolCharacters is the set of symbols the generated password can draw
				// from. Defaults to the symbols of the generator (``~!@#$%^&*()_+`-={}|[]\:"<>?,./``).
				// Only ASCII punctuation is accepted: a letter or a digit here would collide
				// with the rest of the password when `allowRepeat` is not set, and whitespace
				// would be trimmed away before the password is applied to the role.
				symbolCharacters?: strings.MinRunes(
					1,
				) &
				=~"^[\\x21-\\x2F\\x3A-\\x40\\x5B-\\x60\\x7B-\\x7E]+$"

				// Symbols is the number of symbol characters in the generated password.
				// Defaults to 0.
				symbols?: int & >=0
			}

			// Duration is the lifetime of the generated password, at least one minute:
			// once it is reached, minus `renewBefore`, the operator generates a new
			// password and applies it to the role. When unset, the password is generated
			// once and never rotated. Only allowed when `mode` is `generate`, since
			// nothing else here rotates a password.
			duration?: string

			// Mode governs how the operator manages the password of this role, and is
			// required whenever the `password` stanza is present: `generate` generates
			// and rotates a password kept in a Secret the operator owns; `secret`
			// reads the password from an existing Secret named by `secret`, without
			// generating or owning one; `external` stops managing it, deleting any
			// Secret previously generated and setting the password it held to NULL,
			// while leaving a password it never generated untouched; `setNull` sets the
			// password of the role to NULL in PostgreSQL, disabling password
			// authentication for it. It has no default, since asking for a password
			// without saying how it is managed is ambiguous, and cannot be removed
			// once set: the mode always has to say what happens to the password.
			mode!: "generate" | "secret" | "external" | "setNull"

			// RenewBefore is how long before the end of its lifetime the password is
			// rotated. Only meaningful together with `duration`, and it must be at most
			// half of it, so that the password is not due for rotation as soon as it is
			// generated. Defaults to the operator's `EXPIRING_CHECK_THRESHOLD` setting
			// (7 days), capped at half of the lifetime. Only allowed when `mode` is
			// `generate`, since nothing else here rotates a password.
			renewBefore?: string

			// Secret is the name of the Secret holding the password of this role: the
			// one the operator generates into and never overwrites if it does not own
			// (when `mode` is `generate`, defaulting to `<databaserole-name>-password`),
			// or an existing one to read the password from, required and never written
			// to (when `mode` is `secret`). Only meaningful in those two modes.
			secret?: string
		}

		// Secret containing the password of the role (if present).
		// If null, the password will be ignored unless DisablePassword is set.
		// When set, the secret must follow the `kubernetes.io/basic-auth` format
		// and contain both a `username` and a `password` field.
		passwordSecret?: {
			// Name of the referent.
			name!: string
		}

		// Whether a role is a replication role. A role must have this
		// attribute (or be a superuser) in order to be able to connect to the
		// server in replication mode (physical or logical replication) and in
		// order to be able to create or drop replication slots. A role having
		// the `replication` attribute is a very highly privileged role, and
		// should only be used on roles actually used for replication. Default
		// is `false`.
		replication?: bool

		// Whether the role is a `superuser` who can override all access
		// restrictions within the database - superuser status is dangerous and
		// should be used only when really needed. You must yourself be a
		// superuser to create a new superuser. Defaults is `false`.
		superuser?: bool

		// Date and time after which the role's password is no longer valid.
		// When omitted, the password will never expire (default).
		// On a `DatabaseRole` whose password the operator generates with a
		// `password.duration`, this is controlled by the operator instead: the role
		// is valid until the generated password expires, and setting `validUntil`
		// explicitly is rejected.
		validUntil?: time.Time
	}

	// Most recently observed status of the DatabaseRole. This data may not be up
	// to date. Populated by the system. Read-only.
	// More info:
	// https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#spec-and-status
	status?: {
		// Applied is true if the role was reconciled correctly
		applied?: bool

		// ClientCertificate holds the observed state of the generated TLS client
		// certificate, when client certificate issuance is enabled.
		clientCertificate?: {
			// Expiration is the expiration time of the generated client certificate, in RFC3339 format.
			expiration?: string

			// Message contains a human-readable explanation of the current certificate status,
			// such as why issuance was skipped or why an existing Secret was left untouched.
			message?: string
		}

		// Conditions for the DatabaseRole object
		conditions?: [...{
			// lastTransitionTime is the last time the condition transitioned from one status to another.
			// This should be when the underlying condition changed. If that is not known,
			// then using the time when the API field changed is acceptable.
			lastTransitionTime!: time.Time

			// message is a human readable message indicating details about the transition.
			// This may be an empty string.
			message!: strings.MaxRunes(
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
			) &
			strings.MinRunes(
				1,
			) &
			=~"^[A-Za-z]([A-Za-z0-9_,:]*[A-Za-z0-9_])?$"

			// status of the condition, one of True, False, Unknown.
			status!: "True" | "False" | "Unknown"

			// type of condition in CamelCase or in foo.example.com/CamelCase.
			type!: strings.MaxRunes(
				316,
			) &
			=~"^([a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*/)?(([A-Za-z0-9][-A-Za-z0-9_.]*)?[A-Za-z0-9])$"
		}]

		// Message is the reconciliation error message
		message?: string

		// A sequence number representing the latest
		// desired state that was synchronized
		observedGeneration?: int64 & int

		// Password holds the observed state of the generated password, when password
		// generation is enabled.
		password?: {
			// AppliedExpiration is the expiration last applied to the role as its
			// VALID UNTIL, in RFC3339 format. Written by the instance manager, not the
			// operator, and used to tell whether the role still needs to be applied
			// after `expiration` moved without the password Secret changing.
			appliedExpiration?: string

			// Expiration is the time at which the generated password is considered
			// expired, in RFC3339 format: the operator rotates it `renewBefore` ahead of
			// that. It is empty when rotation is not enabled.
			expiration?: string

			// IssuedAt is the time the current generated password was issued, in RFC3339
			// format. The expiration and rotation deadline are derived from it and the
			// role's current duration/renewBefore, recomputed on every reconciliation.
			issuedAt?: string

			// Message contains a human-readable explanation of the current password
			// status, such as why generation was skipped or why an existing Secret was
			// left untouched.
			message?: string

			// PendingRevocation is set by the operator when it deleted the Secret
			// holding a password it had generated, and the role stopped managing the
			// password instead of replacing it: the password is still set on the role
			// in PostgreSQL and nothing can read it any more, so it has to be set to
			// NULL. The instance manager clears it once it has done so.
			pendingRevocation?: bool

			// SecretName is the name of the Secret the password was generated into. The
			// operator records it to recognize the Secret as its own once the role stops
			// generating a password, or starts generating it somewhere else, and delete
			// what it left behind.
			secretName?: string
		}

		// SecretResourceVersion is the resource version of the password secret
		// last applied to the role; a change to it triggers reconciliation.
		secretResourceVersion?: string
	}

	_embeddedResource: {
		apiVersion!: string
		kind!:       string
		metadata?:   {...}
	}
	apiVersion: "postgresql.cnpg.io/v1"
	kind:       "DatabaseRole"
	metadata!: {
		name!:      string
		namespace!: string
		labels?: [string]:      string
		annotations?: [string]: string
		...
	}
}
