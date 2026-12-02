{{/*
Fail early with a clear message instead of a half-deployed queue manager.
*/}}
{{- define "mq-is2-qm.validate" -}}
{{- if not .Values.license.accept -}}
{{- fail "license.accept must be true to deploy an MQ queue manager" -}}
{{- end -}}
{{- end -}}

{{- define "mq-is2-qm.labels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | quote }}
{{- end -}}
