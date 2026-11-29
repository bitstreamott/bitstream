{{- define "bs.name" -}}{{ .Release.Name }}-bitstream-control{{- end -}}
{{- define "bs.labels" -}}
app.kubernetes.io/name: bitstream-control
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}
{{- define "bs.secret" -}}{{ .Values.existingSecret | default (include "bs.name" .) }}{{- end -}}
