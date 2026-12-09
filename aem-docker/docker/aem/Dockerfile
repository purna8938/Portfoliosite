ARG JAVA_RUNTIME_IMAGE=eclipse-temurin:21-jre
FROM ${JAVA_RUNTIME_IMAGE}

# Build arguments for AEM configuration
ARG AEM_HEAP_MB=4096
ARG AEM_SDK_PATH

WORKDIR /opt/aem

# Copy the AEM Quickstart JAR from the build context
# The SDK JAR should be placed at ./runtime/aem-sdk-quickstart.jar relative to the compose file
COPY runtime/aem-sdk-quickstart.jar /opt/aem/aem.jar

# Copy the start script
COPY docker/aem/start-aem.sh /usr/local/bin/start-aem

RUN chmod 0755 /usr/local/bin/start-aem

# Set JVM memory options based on build arg
ENV JAVA_HEAP_MB=${AEM_HEAP_MB}

EXPOSE 4502 4503
ENTRYPOINT ["/usr/local/bin/start-aem"]