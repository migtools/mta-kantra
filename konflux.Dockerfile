FROM registry.redhat.io/ubi10/go-toolset:1.26 AS builder
COPY --chown=1001:0 . /workspace
WORKDIR /workspace

RUN CGO_ENABLED=0 GOOS=linux GOEXPERIMENT=strictfipsruntime go build -tags strictfipsruntime \
--ldflags="-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.Version=$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.RunnerImage=registry.redhat.io/mta/mta-cli-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/pkg/provider.ContainerJavaBundlePath=/jdtls/java-analyzer-bundle/java-analyzer-bundle.core/target/java-analyzer-bundle.core.jar' \
-X 'github.com/konveyor-ecosystem/kantra/pkg/provider.LocalJavaBundlePath=jdtls/java-analyzer-bundle/java-analyzer-bundle.core/target/java-analyzer-bundle.core.jar' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.JavaProviderImage=registry.redhat.io/mta/mta-java-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.CsharpProviderImage=registry.redhat.io/mta/mta-dotnet-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.GoProviderImage=registry.redhat.io/mta/mta-go-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.PythonProviderImage=registry.redhat.io/mta/mta-python-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.NodeJSProviderImage=registry.redhat.io/mta/mta-nodejs-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.RootCommandName=mta-cli' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.BuildCommit=$SOURCE_GIT_COMMIT'" \
 -a -o mta-cli main.go
RUN CGO_ENABLED=0 GOOS=darwin go build \
--ldflags="-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.Version=$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.RunnerImage=registry.redhat.io/mta/mta-cli-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/pkg/provider.ContainerJavaBundlePath=/jdtls/java-analyzer-bundle/java-analyzer-bundle.core/target/java-analyzer-bundle.core.jar' \
-X 'github.com/konveyor-ecosystem/kantra/pkg/provider.LocalJavaBundlePath=jdtls/java-analyzer-bundle/java-analyzer-bundle.core/target/java-analyzer-bundle.core.jar' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.JavaProviderImage=registry.redhat.io/mta/mta-java-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.CsharpProviderImage=registry.redhat.io/mta/mta-dotnet-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.GoProviderImage=registry.redhat.io/mta/mta-go-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.PythonProviderImage=registry.redhat.io/mta/mta-python-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.NodeJSProviderImage=registry.redhat.io/mta/mta-nodejs-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.RootCommandName=mta-cli' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.BuildCommit=$SOURCE_GIT_COMMIT'" \
 -a -o darwin-mta-cli main.go
RUN CGO_ENABLED=0 GOOS=windows go build \
--ldflags="-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.Version=$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.RunnerImage=registry.redhat.io/mta/mta-cli-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/pkg/provider.ContainerJavaBundlePath=/jdtls/java-analyzer-bundle/java-analyzer-bundle.core/target/java-analyzer-bundle.core.jar' \
-X 'github.com/konveyor-ecosystem/kantra/pkg/provider.LocalJavaBundlePath=jdtls/java-analyzer-bundle/java-analyzer-bundle.core/target/java-analyzer-bundle.core.jar' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.JavaProviderImage=registry.redhat.io/mta/mta-java-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.CsharpProviderImage=registry.redhat.io/mta/mta-dotnet-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.GoProviderImage=registry.redhat.io/mta/mta-go-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.PythonProviderImage=registry.redhat.io/mta/mta-python-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.NodeJSProviderImage=registry.redhat.io/mta/mta-nodejs-external-provider-rhel9:v$BUILD_VERSION' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.RootCommandName=mta-cli' \
-X 'github.com/konveyor-ecosystem/kantra/cmd/internal/settings.BuildCommit=$SOURCE_GIT_COMMIT'" \
 -a -o windows-mta-cli.exe main.go

FROM registry.redhat.io/ubi10:latest AS rulesets
COPY --chown=1001:0 . /workspace

# Need to import from all of these
FROM brew.registry.redhat.io/rh-osbs/mta-mta-static-report-rhel9:8.0.1 as static-report
FROM brew.registry.redhat.io/rh-osbs/mta-mta-analyzer-lsp-rhel9:8.0.1 as analyzer
FROM brew.registry.redhat.io/rh-osbs/mta-mta-go-external-provider-rhel9:8.0.1 as go-provider
FROM brew.registry.redhat.io/rh-osbs/mta-mta-python-external-provider-rhel9:8.0.1 as python-provider
FROM brew.registry.redhat.io/rh-osbs/mta-mta-nodejs-external-provider-rhel9:8.0.1 as nodejs-provider

FROM brew.registry.redhat.io/rh-osbs/mta-mta-java-external-provider-rhel9:8.0.1

USER 0

RUN dnf -y install podman && dnf -y clean all

RUN echo mta:x:1001:0:1001 user:/home/mta:/sbin/nologin > /etc/passwd
RUN echo mta:10000:5000 > /etc/subuid
RUN echo mta:10000:5000 > /etc/subgid
RUN mkdir -p /home/mta/.config/containers/
RUN cp /etc/containers/storage.conf /home/mta/.config/containers/storage.conf
RUN sed -i "s/^driver.*/driver = \"vfs\"/g" /home/mta/.config/containers/storage.conf
RUN echo -ne '[containers]\nvolumes = ["/proc:/proc",]\ndefault_sysctls = []' > /home/mta/.config/containers/containers.conf
RUN chown -R 1001:1001 /home/mta

RUN mkdir -p /opt/rulesets /opt/rulesets/input /opt/rulesets/convert /opt/openrewrite /opt/input /opt/input/rules /opt/input/rules/custom /opt/output /tmp/source-app /tmp/source-app/input /usr/local/static-report
RUN chown -R 0:1001 /usr/local/static-report

COPY --from=builder /workspace/mta-cli /usr/local/bin/mta-cli
COPY --from=builder /workspace/darwin-mta-cli /usr/local/bin/darwin-mta-cli
COPY --from=builder /workspace/windows-mta-cli.exe /usr/local/bin/windows-mta-cli.exe
COPY --from=rulesets /workspace/hack/build/seed/resources/rulesets /opt/rulesets
COPY --from=rulesets /workspace/hack/build/windup-rulesets/rules/rules-reviewed/openrewrite /opt/openrewrite
COPY --from=static-report /usr/local/static-report /usr/local/static-report
COPY --from=go-provider /usr/local/bin/go-external-provider /usr/local/bin/go-external-provider
COPY --from=python-provider /usr/local/bin/python-external-provider /usr/local/bin/python-external-provider
COPY --from=nodejs-provider /usr/local/bin/nodejs-external-provider /usr/local/bin/nodejs-external-provider
COPY --from=analyzer /usr/local/bin/konveyor-analyzer /usr/local/bin/konveyor-analyzer
COPY --from=analyzer /usr/local/bin/konveyor-analyzer-dep /usr/local/bin/konveyor-analyzer-dep
COPY --from=builder --chmod=755 /workspace/hack/entrypoint.sh /usr/bin/entrypoint.sh
COPY --from=builder --chmod=755 /workspace/hack/openrewrite_entrypoint.sh /usr/bin/openrewrite_entrypoint.sh
COPY --from=builder /workspace/LICENSE /licenses/

# Only do this downstream
RUN find /opt/rulesets -type f -exec sed -i '/konveyor.io\/target=azure-aks/d' {} +
RUN find /opt/rulesets -type f -exec sed -i '/konveyor.io\/target=azure-container-apps/d' {} +

USER 1001

ENTRYPOINT ["mta-cli"]

LABEL \
        description="Migration Toolkit for Applications - CLI" \
        io.k8s.description="Migration Toolkit for Applications - CLI" \
        io.k8s.display-name="MTA - CLI" \
        io.openshift.maintainer.project="MTA" \
        io.openshift.tags="migration,modernization,mta,tackle,konveyor" \
        summary="Migration Toolkit for Applications - CLI"
