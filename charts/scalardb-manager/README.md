# scalardb-manager

![Version: 0.0.0-SNAPSHOT](https://img.shields.io/badge/Version-0.0.0--SNAPSHOT-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 3.20.0](https://img.shields.io/badge/AppVersion-3.20.0-informational?style=flat-square)

A Helm chart for ScalarDB Manager

**Homepage:** <https://scalar-labs.com/>

## Maintainers

| Name | Email | URL |
| ---- | ------ | --- |
| Takanori Yokoyama | <takanori.yokoyama@scalar-labs.com> |  |
| Masaru Nomura | <masaru.nomura@scalar-labs.com> |  |
| Hiroyuki Yamada | <hiroyuki.yamada@scalar-labs.com> |  |

## Source Code

* <https://github.com/scalar-labs/scalardb-manager-frontend>
* <https://github.com/scalar-labs/scalardb-manager-backend>

## Requirements

Kubernetes: `>= 1.31.0-0`

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| fullnameOverride | string | `""` | Replaces the whole generated resource name, ignoring the release name and the chart name. |
| nameOverride | string | `""` | Replaces the chart name in the generated resource names, keeping the release name. |
| scalarDbManager.backend.affinity | object | `{}` | Affinity rules of the backend pod. |
| scalarDbManager.backend.deploymentAnnotations | object | `{}` | Annotations to add to the Deployment. |
| scalarDbManager.backend.deploymentLabels | object | `{}` | Labels to add to the Deployment. A key that the chart already sets, such as `app.kubernetes.io/name`, is managed by the chart and is rejected here. |
| scalarDbManager.backend.extraVolumeMounts | list | `[]` | Additional volumeMounts on the output Deployment definition. The name `config` is used by the chart and is rejected here. A `mountPath` that overlaps `/app/config/scalardb-manager`, where the chart mounts application.yaml, is also rejected. |
| scalarDbManager.backend.extraVolumes | list | `[]` | Additional volumes on the output Deployment definition. The name `config` is used by the chart for the volume that contains application.yaml and is rejected here. |
| scalarDbManager.backend.image.pullPolicy | string | `"IfNotPresent"` | Pull policy of the backend container image. |
| scalarDbManager.backend.image.repository | string | `"ghcr.io/scalar-labs/scalardb-manager-backend"` | Repository of the backend container image. |
| scalarDbManager.backend.image.tag | string | `""` | Tag of the backend container image. The default is the chart appVersion, because the frontend and the backend are released with the same version. |
| scalarDbManager.backend.imagePullSecrets | list | `[]` | Names of the secrets used to pull the backend container image from a private registry. Each entry has the form `name: <secret name>`. More information can be found here: https://kubernetes.io/docs/tasks/configure-pod-container/pull-image-private-registry/ |
| scalarDbManager.backend.nodeSelector | object | `{}` | Labels that a node must have for the backend pod to be scheduled on it. |
| scalarDbManager.backend.podAnnotations | object | `{}` | Annotations to add to the pod. The key `scalar-labs.com/config-checksum` is managed by the chart and is rejected here. |
| scalarDbManager.backend.podLabels | object | `{}` | Labels to add to the pod. A key that the chart already sets, such as `app.kubernetes.io/name`, is managed by the chart and is rejected here. |
| scalarDbManager.backend.podSecurityContext.seccompProfile.type | string | `"RuntimeDefault"` | Seccomp profile of the backend pod. |
| scalarDbManager.backend.properties | object | `{"scalardb-manager":{"slow-query":{"log":{"threshold-ms":1000}},"storage":{"retention":"7d"},"targets":[]},"spring":{"datasource":{"password":"${SPRING_DATASOURCE_PASSWORD}","url":"","username":"${SPRING_DATASOURCE_USERNAME}"},"flyway":{"baseline-on-migrate":false,"clean-disabled":true,"enabled":true},"task":{"scheduling":{"pool":{"size":5}}}}}` | Configuration of the backend. These values are passed to the backend pod as they are, and are mounted as the application.yaml file of Spring Boot. `spring.datasource.url` and at least one target in `scalardb-manager.targets` are required. The backend does not start without them, so the chart rejects the installation when either of them is not set. Write both in the nested form that the default values use. The dotted form, such as `scalardb-manager.targets: [...]`, is not accepted. Changing these values restarts the backend pod, because the backend reads application.yaml only at startup. The backend runs as a single replica, and the old pod is stopped before the new pod starts, so the backend is unavailable during the restart. We recommend that you do not write credentials in these values, because they are stored in a ConfigMap as they are. Refer to environment variables with the `${<NAME>}` syntax instead, as the defaults of `spring.datasource.username` and `spring.datasource.password` do. In that case, you must create a secret that contains the environment variables and set its name to `scalarDbManager.backend.secretNames`. For example, you can create the secret by running `kubectl create secret generic scalardb-manager-credentials --from-literal=SPRING_DATASOURCE_USERNAME=postgres --from-literal=SPRING_DATASOURCE_PASSWORD=postgres --from-literal=TARGET_A_PASSWORD=admin`. With the default values, the backend cannot connect to the database unless the environment variables `SPRING_DATASOURCE_USERNAME` and `SPRING_DATASOURCE_PASSWORD` are set. This is intended, and the chart does not check it. In a production environment, we recommend that you set them with `scalarDbManager.backend.secretNames`. In a test environment, you can also write the user name and the password in `spring.datasource.username` and `spring.datasource.password` directly. Limitation: the port that the backend listens on is fixed to 8080 and cannot be changed. The chart sets the `SERVER_PORT` environment variable, which takes precedence over this file, so `server.port` is ignored here. To change the port that clients connect to, set `scalarDbManager.backend.service.port` instead. |
| scalarDbManager.backend.resources | object | `{}` | Resource requests and limits of the backend container. The chart sets none by default, so the pod runs with the BestEffort quality of service and is the first to be evicted when a node runs out of resources. Set both for a production deployment. |
| scalarDbManager.backend.secretNames | list | `[]` | Names of the secrets whose keys are exposed to the backend as environment variables. Use this together with the `${<NAME>}` syntax in `scalarDbManager.backend.properties` to keep credentials out of that value. We recommend this way of passing credentials, such as the user name and the password of the database and the passwords of the targets. |
| scalarDbManager.backend.securityContext.allowPrivilegeEscalation | bool | `false` | Whether a process in the container can gain more privileges than its parent process. |
| scalarDbManager.backend.securityContext.capabilities | object | `{"drop":["ALL"]}` | Linux capabilities of the container. |
| scalarDbManager.backend.securityContext.runAsNonRoot | bool | `true` | Whether the container must run as a non-root user. |
| scalarDbManager.backend.securityContext.runAsUser | int | `201` | UID that the container runs as. This is the UID of the `scalardb` user of the image. It must be numeric because the image declares its user by name, and the kubelet cannot verify `runAsNonRoot` against a user name. A platform that requires a UID from its own range, such as OpenShift with the restricted-v2 SCC, may reject this fixed UID. This value is a temporary measure. It is planned to be removed when the image declares a numeric user. |
| scalarDbManager.backend.service.annotations | object | `{}` | Annotations to add to the Service. |
| scalarDbManager.backend.service.port | int | `8080` | The port of the Service. This does not change the port that the backend listens on inside the container, which is fixed to 8080 and cannot be changed. The chart sets the `SERVER_PORT` environment variable, so `scalarDbManager.backend.properties.server.port` is ignored. |
| scalarDbManager.backend.serviceAccount.annotations | object | `{}` | Annotations to add to the service account. |
| scalarDbManager.backend.serviceAccount.automount | bool | `true` | Whether the API credentials of the service account are mounted in the backend pod. The backend calls the Kubernetes API to read the status of the targets, so this must be true. This is applied to the pod, so it also takes effect when `create` is false. |
| scalarDbManager.backend.serviceAccount.create | bool | `true` | Whether the chart creates a service account for the backend. |
| scalarDbManager.backend.serviceAccount.name | string | `""` | The name of the service account to use. If not set and `create` is true, a name is generated using the fullname template. This is required when `create` is false, and it cannot be `default` regardless of `create`. The backend must not run with the `default` service account of the namespace. The chart binds a ClusterRole that grants read access to pods, pod logs, pod metrics, and deployments in all namespaces to the backend service account. If that service account were `default`, every pod in the namespace that uses the `default` service account would get the same access. Use a dedicated service account instead. |
| scalarDbManager.backend.tolerations | list | `[]` | Tolerations of the backend pod. |
| scalarDbManager.frontend.affinity | object | `{}` | Affinity rules of the frontend pods. |
| scalarDbManager.frontend.deploymentAnnotations | object | `{}` | Annotations to add to the Deployment. |
| scalarDbManager.frontend.deploymentLabels | object | `{}` | Labels to add to the Deployment. A key that the chart already sets, such as `app.kubernetes.io/name`, is managed by the chart and is rejected here. |
| scalarDbManager.frontend.extraVolumeMounts | list | `[]` | Additional volumeMounts on the output Deployment definition. |
| scalarDbManager.frontend.extraVolumes | list | `[]` | Additional volumes on the output Deployment definition. |
| scalarDbManager.frontend.httpRoute | object | See values.yaml | Configuration of the HTTPRoute for the frontend. ScalarDB Manager requires TLS termination with the Gateway API, so the chart always creates this HTTPRoute, and it is the only way to access the frontend from outside the cluster. This chart creates an HTTPRoute only. It does not create a Gateway. TLS is terminated by the Gateway, not by the HTTPRoute, so you must create a Gateway that meets the following requirements in advance, and specify it in `parentRefs`. The Gateway must have a listener whose `protocol` is `HTTPS` and whose `tls.mode` is `Terminate`, with the certificate set in `tls.certificateRefs`. The `allowedRoutes` of that listener must allow the namespace of this release if the Gateway is in another namespace. The chart cannot read the Gateway, so it cannot check that the listener is an HTTPS listener. Make sure that `sectionName` names the HTTPS listener. |
| scalarDbManager.frontend.httpRoute.annotations | object | `{}` | Annotations to add to the HTTPRoute. |
| scalarDbManager.frontend.httpRoute.hostnames | list | `[]` | Hostnames of the HTTPRoute. |
| scalarDbManager.frontend.httpRoute.parentRefs | list | `[]` | Gateways that the HTTPRoute attaches to. At least one entry is required. The Gateways must already exist, because this chart does not create them. Each entry must have `name` and `sectionName`. `sectionName` is the name of the HTTPS listener of the Gateway. It is required because an HTTPRoute without it attaches to every listener of the Gateway, including a plain HTTP listener. |
| scalarDbManager.frontend.image.pullPolicy | string | `"IfNotPresent"` | Pull policy of the frontend container image. |
| scalarDbManager.frontend.image.repository | string | `"ghcr.io/scalar-labs/scalardb-manager-frontend"` | Repository of the frontend container image. |
| scalarDbManager.frontend.image.tag | string | `""` | Tag of the frontend container image. The default is the chart appVersion, because the frontend and the backend are released with the same version. |
| scalarDbManager.frontend.imagePullSecrets | list | `[]` | Names of the secrets used to pull the frontend container image from a private registry. Each entry has the form `name: <secret name>`. More information can be found here: https://kubernetes.io/docs/tasks/configure-pod-container/pull-image-private-registry/ |
| scalarDbManager.frontend.nodeSelector | object | `{}` | Labels that a node must have for the frontend pods to be scheduled on it. |
| scalarDbManager.frontend.podAnnotations | object | `{}` | Annotations to add to the pods. |
| scalarDbManager.frontend.podLabels | object | `{}` | Labels to add to the pods. A key that the chart already sets, such as `app.kubernetes.io/name`, is managed by the chart and is rejected here. |
| scalarDbManager.frontend.podSecurityContext.seccompProfile.type | string | `"RuntimeDefault"` | Seccomp profile of the frontend pods. |
| scalarDbManager.frontend.resources | object | `{}` | Resource requests and limits of the frontend container. The chart sets none by default, so the pods run with the BestEffort quality of service and are the first to be evicted when a node runs out of resources. Set both for a production deployment. |
| scalarDbManager.frontend.securityContext.allowPrivilegeEscalation | bool | `false` | Whether a process in the container can gain more privileges than its parent process. |
| scalarDbManager.frontend.securityContext.capabilities | object | `{"drop":["ALL"]}` | Linux capabilities of the container. |
| scalarDbManager.frontend.securityContext.runAsNonRoot | bool | `true` | Whether the container must run as a non-root user. |
| scalarDbManager.frontend.securityContext.runAsUser | int | `201` | UID that the container runs as. This is the UID of the `scalardb` user of the image. It must be numeric because the image declares its user by name, and the kubelet cannot verify `runAsNonRoot` against a user name. A platform that requires a UID from its own range, such as OpenShift with the restricted-v2 SCC, may reject this fixed UID. This value is a temporary measure. It is planned to be removed when the image declares a numeric user. |
| scalarDbManager.frontend.service.annotations | object | `{}` | Annotations to add to the Service. |
| scalarDbManager.frontend.service.port | int | `13000` | The port of the Service. This does not change the port that the frontend listens on inside the container, which is fixed to 13000. |
| scalarDbManager.frontend.serviceAccount.annotations | object | `{}` | Annotations to add to the service account. |
| scalarDbManager.frontend.serviceAccount.automount | bool | `false` | Whether the API credentials of the service account are mounted in the frontend pods. The frontend does not call the Kubernetes API, so they are not mounted by default. This is applied to the pods, so it also takes effect when `create` is false. |
| scalarDbManager.frontend.serviceAccount.create | bool | `true` | Whether the chart creates a service account for the frontend. |
| scalarDbManager.frontend.serviceAccount.name | string | `""` | The name of the service account to use. If not set and `create` is true, a name is generated using the fullname template. If not set and `create` is false, the `default` service account of the namespace is used. |
| scalarDbManager.frontend.tolerations | list | `[]` | Tolerations of the frontend pods. |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.16.1](https://github.com/norwoodj/helm-docs/releases/v1.16.1)
