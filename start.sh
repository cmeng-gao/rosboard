#!/usr/bin/env bash

# Source ROS environment
source /opt/ros/jazzy/setup.bash

# Trap SIGTERM and SIGINT to gracefully shutdown both processes
trap 'kill -TERM $ZENOH_PID 2>/dev/null; wait $ZENOH_PID 2>/dev/null; exit 0' TERM INT

# Check if PROXY_CONFIG_PATH environment variable is set
if [ -n "$PROXY_CONFIG_PATH" ]; then
    echo "PROXY_CONFIG_PATH is set to: $PROXY_CONFIG_PATH"
    echo "Starting zenoh-bridge-ros2dds..."

    # Start zenoh bridge in the background
    ./zenoh-bridge-ros2dds -c ${PROXY_CONFIG_PATH} &
    ZENOH_PID=$!

    echo "Started zenoh-bridge-ros2dds with PID: $ZENOH_PID"
    echo "Starting rosboard..."

    # Start rosboard in the foreground
    ./run

    # If run exits, kill zenoh bridge
    kill -TERM $ZENOH_PID 2>/dev/null
    wait $ZENOH_PID 2>/dev/null
else
    echo "PROXY_CONFIG_PATH is not set, skipping zenoh-bridge-ros2dds"
    echo "Starting rosboard only..."

    # Start rosboard in the foreground
    ./run
fi