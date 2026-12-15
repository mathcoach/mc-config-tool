#!/usr/bin/env bash
set -Eeuo pipefail

# Terminal colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Colored messages
info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

ok() {
    echo -e "${GREEN}[OK]${NC} $1"
}

fail() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
    exit 1
}

PROJECTS=(
    "mc-config-tool-jar-test"
    "mc-config-tool-jar-jar-test"
)

SERVICE_FILE="META-INF/services/de.htwsaar.config.ConfigEntries"

for project in "${PROJECTS[@]}"; do
    echo
    echo -e "${BLUE}=========================================="
    echo "Building: $project"
    echo -e "==========================================${NC}"

    # Check project
    [[ -f "$project/pom.xml" ]] || fail "$project/pom.xml not found"

    # Build project
    info "Running Maven package for $project..."
    mvn -f "$project/pom.xml" clean package \
        || fail "Maven build failed for $project"

    ok "Maven build completed for $project"

    # Expected assembly JAR
    JAR_FILE="$project/target/${project}-jar-with-dependencies.jar"

    [[ -f "$JAR_FILE" ]] || fail "Assembly JAR not found: $JAR_FILE"

    ok "Assembly JAR found: $JAR_FILE"

    # Verify service registration
    info "Checking $SERVICE_FILE..."

    if jar tf "$JAR_FILE" | grep -Fxq "$SERVICE_FILE"; then
        ok "Service registration found in $JAR_FILE"
    else
        fail "$SERVICE_FILE not found in $JAR_FILE"
    fi

    # Run generated assembly JAR
    info "Running $JAR_FILE..."

    java -jar "$JAR_FILE" \
        || fail "Java application failed: $JAR_FILE"

    ok "Application executed successfully: $project"
done

echo
ok "All projects built, verified and executed successfully!"
