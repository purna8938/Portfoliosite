#!/bin/sh
set -eu

: "${AEM_RUN_MODES:?AEM_RUN_MODES must be set}"
: "${AEM_PORT:?AEM_PORT must be set}"

# Use JAVA_HEAP_MB if set, otherwise default to 4096
JAVA_HEAP_MB="${JAVA_HEAP_MB:-4096}"

# Calculate JVM options
# -Xms = initial heap size
# -Xmx = maximum heap size
# Use G1GC for better performance with larger heaps
JVM_OPTS="-Xms${JAVA_HEAP_MB}m -Xmx${JAVA_HEAP_MB}m -XX:+UseG1GC"

exec java ${JVM_OPTS} -jar /opt/aem/aem.jar -r "$AEM_RUN_MODES" -p "$AEM_PORT"