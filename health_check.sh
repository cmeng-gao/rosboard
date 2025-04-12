#!/bin/sh
if [ -z "${HEALTH_CHECK_URL}" ]; then
  echo "ERROR: HEALTH_CHECK_URL environment variable is not set" >&2
  kill 1
  exit 1
fi

if ! curl -fsS --max-time 5 "${HEALTH_CHECK_URL}"; then
  echo "Health check failed: Web service not responding (URL: ${HEALTH_CHECK_URL})" >&2
  kill 1
  exit 1
fi

exit 0