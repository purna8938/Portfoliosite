#!/bin/sh
set -eu

: "${AEM_RUN_MODES:?AEM_RUN_MODES must be set}"
: "${AEM_PORT:?AEM_PORT must be set}"

# Use JAVA_HEAP_MB if set, otherwise default to 4096
JAVA_HEAP_MB="${JAVA_HEAP_MB:-4096}"
AEM_ROLE="${AEM_ROLE:-author}"
AEM_JAR="${AEM_JAR:-/opt/aem/${AEM_ROLE}/aem-${AEM_ROLE}-p${AEM_PORT}.jar}"

# Calculate JVM options
# -Xms = initial heap size
# -Xmx = maximum heap size
# Use G1GC for better performance with larger heaps
JVM_OPTS="-Xms${JAVA_HEAP_MB}m -Xmx${JAVA_HEAP_MB}m -XX:+UseG1GC -Djava.net.preferIPv4Stack=true"

# Enable remote JDWP debugging if AEM_DEBUG_PORT is set (and not 0/false)
if [ -n "${AEM_DEBUG_PORT:-}" ] && [ "${AEM_DEBUG_PORT}" != "0" ] && [ "${AEM_DEBUG_PORT}" != "false" ]; then
    JVM_OPTS="${JVM_OPTS} -agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:${AEM_DEBUG_PORT}"
fi

exec java ${JVM_OPTS} -jar "$AEM_JAR" -nofork -r "$AEM_RUN_MODES" -p "$AEM_PORT"
