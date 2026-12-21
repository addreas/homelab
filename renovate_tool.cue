package kube

import (
	"encoding/json"
	"regexp"
	"strings"

	"tool/exec"
	"tool/os"
)

_versions: [string]: {datasource: string, depName: string, currentValue: string | null}

let podSpecs = [
	for name, r in k.Deployment {
		// TODO(cue-fix): under the old semantics the embedding below closed the
		// enclosing struct when the comprehension fired; it no longer does.
		r.spec.template.spec...
	}
	for name, r in k.StatefulSet {
		// TODO(cue-fix): under the old semantics the embedding below closed the
		// enclosing struct when the comprehension fired; it no longer does.
		r.spec.template.spec...
	}
	for name, r in k.DaemonSet {
		// TODO(cue-fix): under the old semantics the embedding below closed the
		// enclosing struct when the comprehension fired; it no longer does.
		r.spec.template.spec...
	}
	for name, r in k.Job {
		// TODO(cue-fix): under the old semantics the embedding below closed the
		// enclosing struct when the comprehension fired; it no longer does.
		r.spec.template.spec...
	}
	for name, r in k.CronJob {
		// TODO(cue-fix): under the old semantics the embedding below closed the
		// enclosing struct when the comprehension fired; it no longer does.
		r.spec.jobTemplate.spec.template.spec...
	}
	for name, r in k.Pod {
		// TODO(cue-fix): under the old semantics the embedding below closed the
		// enclosing struct when the comprehension fired; it no longer does.
		r.spec...
	}
]

let imageDep = {
	image: string
	out: [string]: _

	// [registry/repo][:tag][@digest]
	let match = regexp.FindSubmatch("^([^@]+?)(?::([^@/:]+))?(?:@(sha256:[0-9a-f]+))?$", image)

	let dep = {
		datasource:   "docker"
		depName:      match[1]
		currentValue: string | null
		if match[3] != "" {
			// NOTE(cue-fix): the spread operator below may not be needed: it only matters
			// if the value is a closed struct, or closes a nested struct at a path which
			// the enclosing struct also declares.
			currentValue: match[3]...
		}
		if match[3] == "" && match[2] != "" {
			// NOTE(cue-fix): the spread operator below may not be needed: it only matters
			// if the value is a closed struct, or closes a nested struct at a path which
			// the enclosing struct also declares.
			currentValue: match[2]...
		}
		if match[3] == "" && match[2] == "" {currentValue: null}
	}

	_key: *"docker\t\(dep.depName)\t\(dep.currentValue)" | "docker\t\(dep.depName)"
	out: (_key): dep
}

_versions: {
	for spec in podSpecs {
		for c in spec.containers {
			// TODO(cue-fix): under the old semantics the embedding below closed the
			// enclosing struct when the comprehension fired; it no longer does.
			(imageDep & {
				// NOTE(cue-fix): the spread operator below may not be needed: it only matters
				// if the value is a closed struct, or closes a nested struct at a path which
				// the enclosing struct also declares.
				image: c.image...
			}).out...
		}
		if spec.initContainers != _|_ {
			for c in spec.initContainers {
				// TODO(cue-fix): under the old semantics the embedding below closed the
				// enclosing struct when the comprehension fired; it no longer does.
				(imageDep & {
					// NOTE(cue-fix): the spread operator below may not be needed: it only matters
					// if the value is a closed struct, or closes a nested struct at a path which
					// the enclosing struct also declares.
					image: c.image...
				}).out...
			}
		}
	}
}

_versions: {for r in k.GitRepository if r.spec.ref != _|_ && r.spec.ref.tag != _|_ {
	"git\t\(r.spec.url)\t\(r.spec.ref.tag)": {
		datasource: "git-tags"
		// NOTE(cue-fix): the spread operator below may not be needed: it only matters
		// if the value is a closed struct, or closes a nested struct at a path which
		// the enclosing struct also declares.
		depName: r.spec.url...
		// NOTE(cue-fix): the spread operator below may not be needed: it only matters
		// if the value is a closed struct, or closes a nested struct at a path which
		// the enclosing struct also declares.
		currentValue: r.spec.ref.tag...
	}
}}

_versions: {for r in k.HelmRelease if r.spec.chart.spec.version != _|_ {
	"helm\t\(r.spec.chart.spec.chart)\t\(r.spec.chart.spec.version)": {
		datasource: "helm"
		// NOTE(cue-fix): the spread operator below may not be needed: it only matters
		// if the value is a closed struct, or closes a nested struct at a path which
		// the enclosing struct also declares.
		depName: r.spec.chart.spec.chart...
		// NOTE(cue-fix): the spread operator below may not be needed: it only matters
		// if the value is a closed struct, or closes a nested struct at a path which
		// the enclosing struct also declares.
		currentValue: r.spec.chart.spec.version...
	}
}}

osenv: os.Environ

command: lintrenovate: {
	// renovate's extract log: JSON records on stdout
	renovate: exec.Run & {
		cmd: ["renovate", "--platform", "local", "--dry-run=extract"]
		env: {
			for key, value in osenv
			if key != "$id" && key != "LOG_LEVEL" && key != "LOG_FORMAT" {
				// NOTE(cue-fix): the spread operator below may not be needed: it only matters
				// if the value is a closed struct, or closes a nested struct at a path which
				// the enclosing struct also declares.
				(key): value...
			}
			LOG_LEVEL:  "info"
			LOG_FORMAT: "json"
		}
		stdout: string
	}

	// renovate's regex-manager deps, as-is. go.mod and Dockerfile deps are
	// managed by renovate too, but not rendered by this repo's k.
	_extracted: [
		for r in json.UnmarshalStream(renovate.stdout)
		if r.msg == "Extracted dependencies"
		for f in r.packageFiles.regex
		for d in f.deps {
			// TODO(cue-fix): under the old semantics the embedding below closed the
			// enclosing struct when the comprehension fired; it no longer does.
			d...
		}
	]

	_ignorePrefixes: ["nixery.dev/"]

	_violations: {
		if len(_versions) == 0 {
			"no rendered versions — run: cue cmd lintrenovate ./resources/...": true
		}

		for _, dep in _versions
		if len([for p in _ignorePrefixes if strings.HasPrefix(dep.depName, p) {
			// TODO(cue-fix): under the old semantics the embedding below closed the
			// enclosing struct when the comprehension fired; it no longer does.
			p...
		}]) == 0 {
			if dep.datasource == "git-tags" {
				if len([for d in _extracted if (d & dep) != _|_ {
					// TODO(cue-fix): under the old semantics the embedding below closed the
					// enclosing struct when the comprehension fired; it no longer does.
					d...
				}]) == 0 {"untracked git repo \(dep.depName)": true}
			}
			if dep.datasource == "helm" {
				if len([for d in _extracted if (d & dep) != _|_ {
					// TODO(cue-fix): under the old semantics the embedding below closed the
					// enclosing struct when the comprehension fired; it no longer does.
					d...
				}]) == 0 {"untracked helm chart \(dep.depName)": true}
			}
			if dep.datasource == "docker" {
				if dep.currentValue == null {
					"untagged image \(dep.depName)": true
				}
				if dep.currentValue != null
				if !strings.HasPrefix(dep.currentValue, "sha256:")
				if len([for d in _extracted
				if d.datasource == "docker"
				if d.depName == dep.depName
				if strings.HasPrefix(dep.currentValue, d.currentValue) {
					// TODO(cue-fix): under the old semantics the embedding below closed the
					// enclosing struct when the comprehension fired; it no longer does.
					d...
				}]) == 0 {
					"untracked image \(dep.depName):\(dep.currentValue)": true
				}
			}
		}
	}

	// "" unifies with "" and passes; any violation conflicts and the joined
	// message is the error
	status: ""
	status: strings.Join([for m, _ in _violations {
		// TODO(cue-fix): under the old semantics the embedding below closed the
		// enclosing struct when the comprehension fired; it no longer does.
		m...
	}], "; ")
}
