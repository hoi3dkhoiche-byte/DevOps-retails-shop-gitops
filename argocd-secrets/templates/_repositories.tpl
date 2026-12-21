{{/* Restrict the optional credential template to the configured GitHub owner. */}}
{{- define "retail.repositoryCredentialsEnabled" -}}
{{- $credentials := .Values.repositoryCredentials | default dict -}}
{{- if not (kindIs "bool" $credentials.enabled) -}}
{{- fail "repositoryCredentials.enabled must be a boolean" -}}
{{- end -}}
{{- range $key, $value := $credentials -}}
{{- if not (has $key (list "enabled" "urlPrefix")) -}}
{{- fail "repositoryCredentials accepts metadata only; store username/password in Secrets Manager" -}}
{{- end -}}
{{- end -}}
{{- if $credentials.enabled -}}
{{- $prefix := toString ($credentials.urlPrefix | default "") -}}
{{- if not (regexMatch "^https://github\\.com/[A-Za-z0-9][A-Za-z0-9-]*/$" $prefix) -}}
{{- fail "Repository credential URL prefix must be an HTTPS GitHub owner URL including the trailing slash" -}}
{{- end -}}
{{- $owners := list -}}
{{- range $key := list "sourceRepo" "gitopsRepo" -}}
{{- $url := toString (index $.Values $key | default "") -}}
{{- if not (regexMatch "^https://github\\.com/[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9][A-Za-z0-9_.-]*\\.git$" $url) -}}
{{- fail (printf "Repository credentials must cover the HTTPS .git URL in %s" $key) -}}
{{- end -}}
{{- $owners = append $owners (index (splitList "/" $url) 3) -}}
{{- end -}}
{{- if ne (index $owners 0) (index $owners 1) -}}
{{- fail "Repository credentials must cover the HTTPS .git URL in sourceRepo and gitopsRepo under the same GitHub owner" -}}
{{- end -}}
{{- $expected := printf "https://github.com/%s/" (index $owners 0) -}}
{{- if ne $prefix $expected -}}
{{- fail (printf "Repository credential URL prefix must be %s including the trailing slash" $expected) -}}
{{- end -}}
true
{{- end -}}
{{- end -}}
