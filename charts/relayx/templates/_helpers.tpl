{{- define "relayx.configMapName" -}}
{{- default (printf "%s-pebble-options" .Values.name) .Values.pebbleOptions.configMapName -}}
{{- end -}}

{{/* On the pod template, so that changing the Pebble options restarts relayx.
The ConfigMap keeps one name: Argo CD then has no old one to prune. */}}
{{- define "relayx.checksum" -}}
checksum/pebble-options: {{ .Values.pebbleOptions.content | sha256sum }}
{{- end -}}

{{/* Object metadata only. Never add these to the selector (immutable) or the
pod template (a change there restarts relayx). */}}
{{- define "relayx.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/* The env map as a container's env list, sorted by name. A value is a string,
a number, a boolean, or a map such as valueFrom. Fails if a name in requiredEnv
has no value. */}}
{{- define "relayx.env" -}}
{{- $env := default dict .Values.env -}}
{{- range .Values.requiredEnv -}}
{{- if not (get $env .) -}}
{{- fail (printf "env.%s is required" .) -}}
{{- end -}}
{{- end -}}
{{- range $name, $value := $env }}
{{- if kindIs "map" $value }}
- name: {{ $name }}
  {{- toYaml $value | nindent 2 }}
{{- else if kindIs "string" $value }}
- name: {{ $name }}
  value: {{ $value | quote }}
{{- else if not (kindIs "invalid" $value) }}
- name: {{ $name }}
  value: {{ $value | toJson | quote }}
{{- end }}
{{- end }}
{{- end -}}
