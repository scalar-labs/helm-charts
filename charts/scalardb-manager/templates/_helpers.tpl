{{/*
Expand the name of the chart.
*/}}
{{- define "scalardb-manager.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
This name is not used as a resource name directly. Each component appends its own suffix to it.
*/}}
{{- define "scalardb-manager.fullname" -}}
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
Fully qualified app name of the frontend component.
The base name is truncated at 54 chars so that the "-frontend" suffix (9 chars) always fits in 63 chars.
The same truncation length is used for the backend so that both components keep an identical base name.
*/}}
{{- define "scalardb-manager.frontend.fullname" -}}
{{- printf "%s-frontend" (include "scalardb-manager.fullname" . | trunc 54 | trimSuffix "-") }}
{{- end }}

{{/*
Fully qualified app name of the backend component.
*/}}
{{- define "scalardb-manager.backend.fullname" -}}
{{- printf "%s-backend" (include "scalardb-manager.fullname" . | trunc 54 | trimSuffix "-") }}
{{- end }}

{{/*
Name of the ClusterRole and the ClusterRoleBinding of the backend component.
These resources are cluster-scoped, but a release name is unique only within a namespace. The namespace is a part of the name so that the same release name can be installed in more than one namespace.
The name is not truncated. The backend fullname and the namespace are at most 63 chars each, and the name of these resources can be up to 253 chars.
*/}}
{{- define "scalardb-manager.backend.clusterRoleName" -}}
{{- printf "%s-%s" (include "scalardb-manager.backend.fullname" .) .Release.Namespace }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "scalardb-manager.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Selector labels of the frontend component.
These labels are immutable once the Deployment is created. Do not change them.
*/}}
{{- define "scalardb-manager.frontend.selectorLabels" -}}
app.kubernetes.io/name: {{ include "scalardb-manager.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: frontend
{{- end }}

{{/*
Pod labels of the frontend component.
These are the labels of the frontend component without "helm.sh/chart". That label describes the chart that packaged
the release and not the pod itself, and its value changes with every chart version, so it must
not be a part of the pod template.
The optional "app.kubernetes.io/version" label is not set on any resource on purpose. The chart
appVersion is not the version that runs when "image.tag" is overridden, and an image tag is not
always a valid label value. The version that runs is available from the image of the pod.
*/}}
{{- define "scalardb-manager.frontend.podLabels" -}}
{{ include "scalardb-manager.frontend.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Labels of the frontend component.
*/}}
{{- define "scalardb-manager.frontend.labels" -}}
helm.sh/chart: {{ include "scalardb-manager.chart" . }}
{{ include "scalardb-manager.frontend.podLabels" . }}
{{- end }}

{{/*
Selector labels of the backend component.
These labels are immutable once the Deployment is created. Do not change them.
*/}}
{{- define "scalardb-manager.backend.selectorLabels" -}}
app.kubernetes.io/name: {{ include "scalardb-manager.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: backend
{{- end }}

{{/*
Pod labels of the backend component.
See the comment of "scalardb-manager.frontend.podLabels" for the labels that are left out on purpose.
*/}}
{{- define "scalardb-manager.backend.podLabels" -}}
{{ include "scalardb-manager.backend.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Labels of the backend component.
*/}}
{{- define "scalardb-manager.backend.labels" -}}
helm.sh/chart: {{ include "scalardb-manager.chart" . }}
{{ include "scalardb-manager.backend.podLabels" . }}
{{- end }}

{{/*
Content of the application.yaml file of the backend component.
This is the single place that renders it, so that the ConfigMap and the config checksum of the pod template cannot disagree.
*/}}
{{- define "scalardb-manager.backend.properties" -}}
{{- toYaml .Values.scalarDbManager.backend.properties -}}
{{- end }}

{{/*
Create the name of the service account to use for the frontend component.
*/}}
{{- define "scalardb-manager.frontend.serviceAccountName" -}}
{{- if .Values.scalarDbManager.frontend.serviceAccount.create }}
{{- default (include "scalardb-manager.frontend.fullname" .) .Values.scalarDbManager.frontend.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.scalarDbManager.frontend.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Create the name of the service account to use for the backend component.
Unlike the frontend, this does not fall back to the "default" service account when the chart does not create one.
The chart binds a ClusterRole to this service account, so "validate-values.yaml" requires the name in that case.
*/}}
{{- define "scalardb-manager.backend.serviceAccountName" -}}
{{- if .Values.scalarDbManager.backend.serviceAccount.create }}
{{- default (include "scalardb-manager.backend.fullname" .) .Values.scalarDbManager.backend.serviceAccount.name }}
{{- else }}
{{- .Values.scalarDbManager.backend.serviceAccount.name }}
{{- end }}
{{- end }}
