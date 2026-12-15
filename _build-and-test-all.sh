#! /bin/bash

set -e

VARIANT=${1?"usage: $0 <variant> [gradle arguments...]"}
shift
# Capitalised without Bash 4's ${VARIANT^}, so that it works with macOS's Bash 3.2
VARIANT_TASK=test$(echo "${VARIANT:0:1}" | tr '[:lower:]' '[:upper:]')${VARIANT:1}

GRADLE_ARGS=("$@")


function compose() {
  ./gradlew "${VARIANT}Compose$1" "${@:2}"
}

# Removes the previous run's containers, which removeContainers=false keeps: an old Kafka holds the CDC service's
# binlog position in an old MySQL
compose Down -P removeContainers=true
compose Up

./gradlew ${GRADLE_ARGS[@]+"${GRADLE_ARGS[@]}"} build -x test "$VARIANT_TASK"

export USE_DB_ID=true
export EVENTUATE_OUTBOX_ID=1

compose Down