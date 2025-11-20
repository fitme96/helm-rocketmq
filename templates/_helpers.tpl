{{/*
Expand the name of the chart.
*/}}
{{- define "rocketmq.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "rocketmq.fullname" -}}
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
{{- define "rocketmq.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "rocketmq.labels" -}}
helm.sh/chart: {{ include "rocketmq.chart" . }}
{{ include "rocketmq.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "rocketmq.selectorLabels" -}}
app.kubernetes.io/name: {{ include "rocketmq.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "rocketmq.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "rocketmq.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Generate nameserver address list
*/}}
{{- define "rocketmq.nameserver.addr" -}}
{{- $fullname := include "rocketmq.fullname" . -}}
{{- $namespace := .Release.Namespace -}}
{{- $count := int .Values.nameserver.replicaCount -}}
{{- $port := .Values.nameserver.service.port -}}
{{- range $i := until $count -}}
{{- if $i }};{{ end -}}
{{- $fullname }}-nameserver-{{ $i }}.{{ $fullname }}-nameserver-headless.{{ $namespace }}.svc.cluster.local:{{ $port }}
{{- end -}}
{{- end }}

{{/*
Generate controller address list
*/}}
{{- define "rocketmq.controller.addr" -}}
{{- $fullname := include "rocketmq.fullname" . -}}
{{- $namespace := .Release.Namespace -}}
{{- $count := int .Values.controller.replicaCount -}}
{{- $port := .Values.controller.service.port -}}
{{- range $i := until $count -}}
{{- if $i }};{{ end -}}
{{- $fullname }}-controller-{{ $i }}.{{ $fullname }}-controller-headless.{{ $namespace }}.svc.cluster.local:{{ $port }}
{{- end -}}
{{- end }}

{{/*
Generate controller Peer list
*/}}
{{- define "rocketmq.controller.peer" -}}
{{- $fullname := include "rocketmq.fullname" . -}}
{{- $namespace := .Release.Namespace -}}
{{- $count := int .Values.controller.replicaCount -}}
{{- $port := .Values.controller.service.port -}}
{{- range $i := until $count -}}
{{- if $i }};{{ end -}}
n{{ $i }}-{{- $fullname }}-controller-{{ $i }}.{{ $fullname }}-controller-headless.{{ $namespace }}.svc.cluster.local:{{ $port }}
{{- end -}}
{{- end }}
