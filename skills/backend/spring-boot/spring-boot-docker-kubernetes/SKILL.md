---
name: spring-boot-docker-kubernetes
description: Containerize and deploy Spring Boot services to Kubernetes with health probes, configuration separation, and rollout safety. Use when preparing Spring Boot workloads for cloud-native runtime environments.
context: fork
agent: general-purpose
allowed-tools: Read, Grep, Glob, Write, Edit
---

# Spring Boot Docker and Kubernetes

Containerize and deploy Spring Boot 3.x services for reliable Kubernetes operation: small reproducible images (jlink/buildpacks), non-root user, layered image caching, accurate K8s probes mapped to actuator, container-aware JVM flags, ConfigMap/Secret separation, and progressive rollouts with rollback.

## Context

You are taking a Spring Boot service from CI to production on Kubernetes. Output must boot fast, expose accurate health signals, respect container limits, fail safely on rollout, and ship logs/metrics/traces with clean labels.

## When to Use This Skill

- First-time Docker packaging of a Spring Boot service.
- Moving VM-hosted services to Kubernetes.
- Stabilizing crash loops, OOMKills, or failed rollouts.
- Standardizing deployment manifests across teams.

## Prerequisites

- Service builds in CI with pinned dependencies.
- Configuration externalized (see foundation module).
- Container registry + image signing strategy (Cosign / Notation).
- K8s cluster + namespace policy decided (PodSecurityStandards `restricted` recommended).

## Instructions

### 1. Image Build: Pick One, Be Consistent

| Approach | Pros | Cons |
| --- | --- | --- |
| **Spring Boot buildpacks** (`mvn spring-boot:build-image`) | Zero Dockerfile, secure defaults, layered, CNB ecosystem | Less control over base image; build needs Docker daemon |
| **Multi-stage Dockerfile + jlink** | Smallest image, full control | More to maintain |
| **GraalVM native image** | ~50ms cold start, low memory | Long build, fewer features, CPU peak lower |

#### Buildpacks (recommended for most teams)

```xml
<plugin>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-maven-plugin</artifactId>
  <configuration>
    <image>
      <name>registry.acme.com/orders:${project.version}</name>
      <env><BP_JVM_VERSION>21</BP_JVM_VERSION></env>
      <publish>true</publish>
    </image>
  </configuration>
</plugin>
```

#### Multi-stage Dockerfile (full control)

```dockerfile
# syntax=docker/dockerfile:1.7
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /src
COPY .mvn .mvn
COPY mvnw pom.xml ./
RUN --mount=type=cache,target=/root/.m2 ./mvnw -B -ntp dependency:go-offline
COPY src src
RUN --mount=type=cache,target=/root/.m2 ./mvnw -B -ntp -DskipTests package \
 && java -Djarmode=layertools -jar target/*.jar extract --destination /build

FROM eclipse-temurin:21-jre-alpine
RUN addgroup -S app && adduser -S app -G app
USER app
WORKDIR /app
COPY --from=build /build/dependencies/         ./
COPY --from=build /build/spring-boot-loader/   ./
COPY --from=build /build/snapshot-dependencies/ ./
COPY --from=build /build/application/          ./
EXPOSE 8080
ENTRYPOINT ["java", "org.springframework.boot.loader.launch.JarLauncher"]
```

Key principles:

- Layered jar (`layertools extract`) - dependencies, snapshots, application as separate Docker layers; only `application` rebuilds on most code changes.
- **Non-root user**.
- Pin base image by digest in production (`eclipse-temurin:21-jre-alpine@sha256:...`).
- No `LATEST`. No `curl | sh` in build.
- Use BuildKit cache mounts for Maven repo.
- Multi-arch (`linux/amd64,linux/arm64`) via `docker buildx`.

### 2. Image Hardening Checklist

- Non-root user, read-only filesystem if possible (`securityContext.readOnlyRootFilesystem: true`).
- No shell, package manager, or compiler in runtime layer (use distroless / `-jre`).
- Drop all Linux capabilities; add only required.
- Vulnerability scan in CI (Trivy, Grype) - fail on `HIGH`/`CRITICAL` unless waived.
- Sign images with Cosign; verify on admission (Sigstore policy controller / Kyverno).
- SBOM (CycloneDX/SPDX) generated and stored.

### 3. Configuration: ConfigMap + Secret, Never Baked In

```yaml
apiVersion: v1
kind: ConfigMap
metadata: { name: orders-config }
data:
  application.yml: |
    spring:
      datasource:
        url: jdbc:postgresql://postgres:5432/orders
    management:
      endpoints:
        web:
          exposure:
            include: health,info,prometheus
---
apiVersion: v1
kind: Secret
metadata: { name: orders-secret }
type: Opaque
stringData:
  SPRING_DATASOURCE_USERNAME: orders
  SPRING_DATASOURCE_PASSWORD: change-me
```

Mount the ConfigMap as a file and import via `spring.config.import`:

```yaml
SPRING_CONFIG_IMPORT: optional:configtree:/etc/config/
```

For real secret management, prefer external operators: External Secrets Operator pulling from Vault / AWS Secrets Manager / GCP Secret Manager.

### 4. Probes Mapped to Actuator

Spring Boot Actuator ships dedicated probe endpoints; use them.

```yaml
ports:
- containerPort: 8080
  name: http
- containerPort: 8081
  name: management        # bind actuator to a separate port not in the Service

startupProbe:
  httpGet: { path: /actuator/health/liveness, port: management }
  failureThreshold: 30
  periodSeconds: 5        # 30 * 5s = 150s budget for cold start
livenessProbe:
  httpGet: { path: /actuator/health/liveness, port: management }
  periodSeconds: 10
  failureThreshold: 3
readinessProbe:
  httpGet: { path: /actuator/health/readiness, port: management }
  periodSeconds: 5
  failureThreshold: 3
```

Rules:

- `liveness` checks process only - DO NOT include DB. A flaky DB must not restart pods.
- `readiness` includes critical deps so traffic stops while DB is down.
- Use `startupProbe` so liveness doesn't fail during slow boots.
- Bind actuator to a separate port (`management.server.port=8081`) and do NOT expose it in the `Service`.

### 5. Resources: Requests, Limits, JVM Alignment

```yaml
resources:
  requests: { cpu: "500m", memory: "512Mi" }
  limits:   { cpu: "2",    memory: "1Gi" }
env:
- name: JAVA_TOOL_OPTIONS
  value: >-
    -XX:MaxRAMPercentage=75.0
    -XX:InitialRAMPercentage=50.0
    -XX:+ExitOnOutOfMemoryError
    -Djava.security.egd=file:/dev/./urandom
```

- JDK 17+ is container-aware - no need for `-Xmx` if you set `MaxRAMPercentage`.
- Memory limit covers heap + metaspace + thread stacks + native + direct buffers. Leave 25% non-heap.
- Avoid CPU **limits** if you can - they cause throttling that masks as latency. Use requests for scheduling, no limit (or generous limit). Discuss with platform team; this is a tradeoff.
- `ExitOnOutOfMemoryError` lets K8s restart on OOM rather than running degraded.

### 6. Graceful Shutdown Aligned to K8s

```yaml
spring:
  lifecycle:
    timeout-per-shutdown-phase: 25s
server:
  shutdown: graceful
```

K8s side:

```yaml
terminationGracePeriodSeconds: 30
lifecycle:
  preStop:
    exec: { command: ["sh","-c","sleep 5"] }   # let endpoint removal propagate
```

Shutdown sequence:

1. K8s sends SIGTERM, removes pod from Service endpoints.
2. `preStop` sleeps 5s so in-flight load balancers stop routing.
3. Spring Boot waits for in-flight requests up to `timeout-per-shutdown-phase`.
4. Process exits; K8s waits up to `terminationGracePeriodSeconds`, then SIGKILL.

### 7. Pod Security and Networking

```yaml
spec:
  automountServiceAccountToken: false   # if app doesn't call K8s API
  securityContext:
    runAsNonRoot: true
    runAsUser: 10001
    fsGroup: 10001
    seccompProfile: { type: RuntimeDefault }
  containers:
  - name: app
    securityContext:
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true
      capabilities: { drop: ["ALL"] }
```

NetworkPolicy: deny-by-default ingress/egress in the namespace; allow only required peers (DB, Redis, broker, OTel collector, IdP).

### 8. Rollout Strategy

```yaml
strategy:
  type: RollingUpdate
  rollingUpdate: { maxUnavailable: 0, maxSurge: 1 }
minReadySeconds: 15           # wait after Ready before routing more
revisionHistoryLimit: 5
```

For higher-risk services use **Argo Rollouts** or **Flagger** for canary / blue-green with metric-based promotion (success rate, latency from Prometheus). Define automatic rollback triggers (5xx > 1%, P99 > SLO).

PodDisruptionBudget keeps minimum availability during voluntary disruptions:

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata: { name: orders }
spec:
  minAvailable: 2
  selector: { matchLabels: { app: orders } }
```

### 9. Horizontal Scaling

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: { name: orders }
spec:
  scaleTargetRef: { apiVersion: apps/v1, kind: Deployment, name: orders }
  minReplicas: 2
  maxReplicas: 20
  metrics:
  - type: Resource
    resource: { name: cpu, target: { type: Utilization, averageUtilization: 70 } }
```

Better: scale on a leading indicator (request rate, queue depth) via custom/external metrics + KEDA. CPU lags.

### 10. Observability Hooks Before Cutover

- Logs: stdout JSON, scraped by Loki / Fluent Bit -> Elasticsearch.
- Metrics: `/actuator/prometheus` scraped by Prometheus.
- Traces: OTLP -> OpenTelemetry Collector.
- Labels: `app.kubernetes.io/name`, `app.kubernetes.io/version`, `environment`, `region` consistent on Pod and metric.

### 11. Validate Failure Modes in Pre-Prod

Drill before going live:

- Cold start: P95 startup time vs `startupProbe` budget.
- Dependency outage: kill DB; verify readiness flips to `false` and pod isn't killed.
- Rolling update interruption: trigger another deploy mid-rollout.
- OOM: synthetic load forcing OOM; verify K8s restarts.
- Node loss: drain a node; verify PDB respected and rollout completes.

## Common Pitfalls

| Anti-pattern | Fix |
| --- | --- |
| Running as root in container | `USER app`, K8s `runAsNonRoot: true` |
| `latest` tag in production | Pin tag + digest |
| Liveness probe queries DB | Liveness = ping, readiness = deps |
| `-Xmx512m` hardcoded | `-XX:MaxRAMPercentage=75` + container limits |
| No `startupProbe` for slow boot | Add startup probe with budget |
| CPU limit causing throttling | Request only, or generous limit, monitor `container_cpu_cfs_throttled_seconds_total` |
| Single Dockerfile layer for everything | Layered jar (`layertools`) for cache reuse |
| Secrets in ConfigMap or env in YAML | `Secret` + ESO; never check secrets into git |
| Actuator on `Service` port | Separate `management.server.port`, exclude from Service |
| No PodDisruptionBudget | Add PDB for stateful or critical services |
| `imagePullPolicy: Always` + mutable tag | Pin by digest for immutability |

## Output Format

When applying this skill, deliver:

1. Image build choice + Dockerfile or buildpacks config.
2. Image hardening checklist signed off (non-root, scan, sign, SBOM).
3. ConfigMap + Secret strategy (with ESO if applicable).
4. Probe spec with reasoning for timing values.
5. Resource requests/limits + JVM env vars.
6. Graceful shutdown + preStop config.
7. Rollout strategy + PDB + HPA.
8. Failure-mode drill plan with results.

## Authoritative References

- Spring Boot container images: https://docs.spring.io/spring-boot/reference/packaging/container-images/index.html
- Spring Boot Cloud Native Buildpacks: https://docs.spring.io/spring-boot/reference/packaging/container-images/cloud-native-buildpacks.html
- Spring Boot Actuator (probes): https://docs.spring.io/spring-boot/reference/actuator/endpoints.html#actuator.endpoints.kubernetes-probes
- Kubernetes probes: https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/
- Kubernetes resource management: https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/
- Pod Security Standards: https://kubernetes.io/docs/concepts/security/pod-security-standards/
- External Secrets Operator: https://external-secrets.io/
- Argo Rollouts: https://argo-rollouts.readthedocs.io/
- KEDA: https://keda.sh/
- Cosign / Sigstore: https://docs.sigstore.dev/cosign/overview/
- Trivy: https://aquasecurity.github.io/trivy/
- 12-Factor App: https://12factor.net/
- Container best practices (Google): https://cloud.google.com/architecture/best-practices-for-building-containers
