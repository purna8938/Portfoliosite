ARG JAVA_RUNTIME_IMAGE=docker.io/library/eclipse-temurin:21-jre
FROM ${JAVA_RUNTIME_IMAGE}

# Build arguments matching Adobe AEM Runtime setup:
#   /opt/aem/author/aem-author-p4502.jar
#   /opt/aem/publish/aem-publish-p4503.jar
ARG AEM_HEAP_MB=4096
ARG AEM_ROLE=author
ARG AEM_PORT=4502
ARG AEM_DEBUG_PORT=5005

WORKDIR /opt/aem/${AEM_ROLE}

# Copy the role-specific Quickstart JAR from ./runtime/<role>/aem-<role>-p<port>.jar
COPY runtime/${AEM_ROLE}/aem-${AEM_ROLE}-p${AEM_PORT}.jar /opt/aem/${AEM_ROLE}/aem-${AEM_ROLE}-p${AEM_PORT}.jar

# Copy the start script
COPY docker/aem/start-aem.sh /usr/local/bin/start-aem

RUN chmod 0755 /usr/local/bin/start-aem

ENV JAVA_HEAP_MB=${AEM_HEAP_MB} \
    AEM_ROLE=${AEM_ROLE} \
    AEM_PORT=${AEM_PORT} \
    AEM_JAR=/opt/aem/${AEM_ROLE}/aem-${AEM_ROLE}-p${AEM_PORT}.jar

EXPOSE ${AEM_PORT} ${AEM_DEBUG_PORT}
ENTRYPOINT ["/usr/local/bin/start-aem"]
