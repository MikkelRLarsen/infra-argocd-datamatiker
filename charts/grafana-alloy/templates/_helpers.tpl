{{/*
Expand the name of the chart.
*/}}
{{- define "grafana-alloy.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "grafana-alloy.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "grafana-alloy.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "grafana-alloy.labels" -}}
helm.sh/chart: {{ include "grafana-alloy.chart" . }}
{{ include "grafana-alloy.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "grafana-alloy.selectorLabels" -}}
app.kubernetes.io/name: {{ include "grafana-alloy.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Metrics-agent identity.

A DISTINCT app.kubernetes.io/name, not the shared selectorLabels, and that is load
bearing: the logs DaemonSet's selector is exactly {name, instance} with no component
label, so a Deployment reusing those labels has its pods matched by the DaemonSet
controller and deleted as surplus on every sync. Narrowing the DaemonSet's own
selector instead is not an option — selectors are immutable, so it would have to be
recreated, taking log collection down to fix a naming problem.

Side effect, and a wanted one: the existing Service (selector = the DaemonSet's
labels) does not pick up the metrics pod. It does not need to — the metrics pod is
scraped through its own prometheus.io/scrape annotation like any other workload.
*/}}
{{- define "grafana-alloy.metricsName" -}}
{{- printf "%s-metrics" (include "grafana-alloy.name" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "grafana-alloy.metricsFullname" -}}
{{- printf "%s-metrics" (include "grafana-alloy.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "grafana-alloy.metricsSelectorLabels" -}}
app.kubernetes.io/name: {{ include "grafana-alloy.metricsName" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "grafana-alloy.metricsLabels" -}}
helm.sh/chart: {{ include "grafana-alloy.chart" . }}
{{ include "grafana-alloy.metricsSelectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "grafana-alloy.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "grafana-alloy.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}
