{{/*
Expand the name of the chart.
*/}}
{{- define "scalardb-saga-server.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "scalardb-saga-server.fullname" -}}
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
{{- define "scalardb-saga-server.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "scalardb-saga-server.labels" -}}
helm.sh/chart: {{ include "scalardb-saga-server.chart" . | quote }}
{{ include "scalardb-saga-server.podLabels" . }}
{{- end }}

{{/*
Pod labels
These are the common labels without "helm.sh/chart". That label describes the chart that packaged
the release and not the pod itself, and its value changes with every chart version, so it must
not be a part of the pod template.
The optional "app.kubernetes.io/version" label is not set on any resource on purpose. The chart
appVersion is not the version that runs when "image.tag" is overridden, and an image tag is not
always a valid label value. The version that runs is available from the image of the pod.
*/}}
{{- define "scalardb-saga-server.podLabels" -}}
{{ include "scalardb-saga-server.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service | quote }}
scalar-labs.com/app: scalardb-saga-server
{{- end }}

{{/*
Selector labels
The values are quoted because a label value must be a string. Without the quotes, a release name
such as "123" or a "nameOverride" such as "true" is rendered as a YAML number or boolean, which
the API server rejects.
*/}}
{{- define "scalardb-saga-server.selectorLabels" -}}
app.kubernetes.io/name: {{ include "scalardb-saga-server.name" . | quote }}
app.kubernetes.io/instance: {{ .Release.Name | quote }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "scalardb-saga-server.serviceAccountName" -}}
{{- if .Values.scalarDbSagaServer.serviceAccount.create }}
{{- default (include "scalardb-saga-server.fullname" .) .Values.scalarDbSagaServer.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.scalarDbSagaServer.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Convert a nested map into Java .properties lines ("a.b.c=value").
Keys are joined with ".", nested maps are walked recursively and
map keys are rendered in alphabetical order.

Every value is a string, because "validateNestedKeys" rejects any other kind. The "toString" below
only keeps this template from failing before that validation reports the actual problem.
A value is escaped so that java.util.Properties reads back exactly what the author wrote.
The server loads the file with Properties.load(InputStream), which reads it as ISO-8859-1 and
treats a backslash as an escape character. "printf %+q" produces an ASCII-only form whose escapes
("\\", "\t", "\"" and "\uXXXX") are the ones that Properties.load understands. The escapes that
it would not understand cannot appear, because "validateNestedKeys" rejects the characters that
produce them. A leading space is escaped separately, because Properties.load skips the white
space in front of a value.
Usage: include "scalardb-saga-server.toProperties" (dict "prefix" "" "values" .Values.scalarDbSagaServer.properties)
*/}}
{{- define "scalardb-saga-server.toProperties" -}}
{{- $prefix := .prefix -}}
{{- range $key, $value := .values -}}
{{- $name := $key -}}
{{- if $prefix -}}
{{- $name = printf "%s.%s" $prefix $key -}}
{{- end -}}
{{- if kindIs "map" $value -}}
{{- include "scalardb-saga-server.toProperties" (dict "prefix" $name "values" $value) -}}
{{- else -}}
{{- $escaped := printf "%+q" ($value | toString) | trimPrefix "\"" | trimSuffix "\"" -}}
{{ $name }}={{ regexReplaceAll "^ " $escaped "\\ " }}
{{ end -}}
{{- end -}}
{{- end }}

{{- define "scalardb-saga-server.properties" -}}
{{- include "scalardb-saga-server.toProperties" (dict "prefix" "" "values" .Values.scalarDbSagaServer.properties) -}}
{{- end }}

{{/*
Validate the shape of the properties tree before it is rendered by "toProperties".

Keys: fail if any key of a nested map contains a "." so that the properties are always
written in nested form. A dotted key is rendered as is, which makes it possible to
set the same property twice (once nested and once dotted) without any error, and
the chart itself reads settings such as the TLS flag only from the nested form.

Leaf values: fail on the values that cannot be written to server.properties in a way that
java.util.Properties reads back as what the author wrote. Each of them renders without any
error and produces a valid ConfigMap, so without this check the corruption is only visible
once the server reads the file.
Only a string is accepted, without any exception. The reason is on the Java side: a Java
properties file has only strings, and the server parses the text of each value by itself (for
example with Long.parseLong for a number), so the text must reach the file exactly as the author
wrote it. Helm converts a value that is not a string before the chart can read it, so the
original notation is lost: 1209600 is written as 1.2096e+06, 0123 as 83, and off as false.
A string is escaped by "toProperties", so a backslash or a non-ASCII character is not rejected.
The characters that are rejected are the ones for which "printf %+q" produces an escape that
java.util.Properties does not understand.
Usage: include "scalardb-saga-server.validateNestedKeys" (dict "prefix" "" "values" .Values.scalarDbSagaServer.properties)
*/}}
{{- define "scalardb-saga-server.validateNestedKeys" -}}
{{- $prefix := .prefix -}}
{{- range $key, $value := .values -}}
{{- $name := $key -}}
{{- if $prefix -}}
{{- $name = printf "%s.%s" $prefix $key -}}
{{- end -}}
{{- if contains "." $key -}}
{{- fail (printf "ScalarDB Saga Server: \"scalarDbSagaServer.properties\" must be written in nested form, but the key \"%s\" contains a \".\". Write \"scalar.db.storage: jdbc\" as \"scalar: {db: {storage: jdbc}}\" instead." $name) -}}
{{- end -}}
{{- if kindIs "map" $value -}}
{{- include "scalardb-saga-server.validateNestedKeys" (dict "prefix" $name "values" $value) -}}
{{- else -}}
{{- if not (kindIs "string" $value) -}}
{{- fail (printf "ScalarDB Saga Server: the value of \"scalarDbSagaServer.properties\" key \"%s\" must be a string, but it is %s. Helm converts a value that is not a string before the chart can read it, so it is not written to server.properties as you wrote it. For example, 1209600 is written as 1.2096e+06, 0123 as 83, and off as false. Quote the value, for example \"1209600\" or \"true\", or use \"--set-string\" instead of \"--set\"." $name (kindIs "invalid" $value | ternary "null" (printf "of the kind \"%s\"" (kindOf $value)))) -}}
{{- else -}}
{{- if contains "\n" $value -}}
{{- fail (printf "ScalarDB Saga Server: the value of \"scalarDbSagaServer.properties\" key \"%s\" contains a newline. A property value is expected to be a single line. If you wrote the value as a YAML block scalar, write it as a plain or quoted string instead." $name) -}}
{{- end -}}
{{- if regexMatch "[\\x00-\\x08\\x0b-\\x1f\\x7f]" $value -}}
{{- fail (printf "ScalarDB Saga Server: the value of \"scalarDbSagaServer.properties\" key \"%s\" contains a control character other than a tab, which cannot be written to server.properties in a form that the server reads back correctly." $name) -}}
{{- end -}}
{{- if regexMatch "[\\x{10000}-\\x{10FFFF}]" $value -}}
{{- fail (printf "ScalarDB Saga Server: the value of \"scalarDbSagaServer.properties\" key \"%s\" contains a character outside the Basic Multilingual Plane, such as an emoji, which cannot be written to server.properties in a form that the server reads back correctly." $name) -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- end }}

{{/*
Read the TLS flag of the server out of the properties tree. This is the single place that knows
where the flag lives, so that the probe scheme in the Deployment and the TLS validation cannot
disagree. "dig" is used so that an incomplete or explicitly nulled "properties" tree does not break
the templates.

IMPORTANT: a named template always returns a string, so a false flag comes back as the string
"false", which is NOT falsy in a template condition. Every caller must compare the result to "true":

  {{- $tlsEnabled := eq (include "scalardb-saga-server.tlsEnabled" .) "true" }}

Never pass the include itself to "if" or to "ternary". An "if" would always take the true branch,
and "ternary" needs a real bool and fails with "wrong type for value; expected bool; got string".
*/}}
{{- define "scalardb-saga-server.tlsEnabled" -}}
{{- dig "scalar" "db" "saga" "server" "tls" "enabled" "false" (.Values.scalarDbSagaServer.properties | default dict) -}}
{{- end }}
