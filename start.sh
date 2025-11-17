#!/usr/bin/env bash

# Source ROS environment
source /opt/ros/jazzy/setup.bash

# Array to store all zenoh bridge PIDs
ZENOH_PIDS=()

# Function to cleanup all zenoh bridges
cleanup() {
    echo "Cleaning up zenoh-bridge-ros2dds processes..."
    for pid in "${ZENOH_PIDS[@]}"; do
        kill -TERM $pid 2>/dev/null
    done
    for pid in "${ZENOH_PIDS[@]}"; do
        wait $pid 2>/dev/null
    done
    exit 0
}

# Trap SIGTERM and SIGINT to gracefully shutdown all processes
trap cleanup TERM INT

# Check if PROXY_CONFIG_PATH environment variable is set
if [ -n "$PROXY_CONFIG_PATH" ]; then
    echo "PROXY_CONFIG_PATH is set to: $PROXY_CONFIG_PATH"
    echo "Starting zenoh-bridge-ros2dds instances..."

    # Split PROXY_CONFIG_PATH by comma and start a bridge for each config
    IFS=',' read -ra CONFIG_FILES <<< "$PROXY_CONFIG_PATH"

    for config_file in "${CONFIG_FILES[@]}"; do
        # Trim whitespace
        config_file=$(echo "$config_file" | xargs)

        if [ -f "$config_file" ]; then
            echo "Starting zenoh-bridge-ros2dds with config: $config_file"
            ./zenoh-bridge-ros2dds -c "$config_file" &
            pid=$!
            ZENOH_PIDS+=($pid)
            echo "Started zenoh-bridge-ros2dds with PID: $pid"
        else
            echo "Warning: Config file not found: $config_file"
        fi
    done

    echo "Starting rosboard..."

    # Start rosboard in the foreground
    ./run

    # If run exits, cleanup all zenoh bridges
    cleanup
else
    echo "PROXY_CONFIG_PATH is not set, skipping zenoh-bridge-ros2dds"
    echo "Starting rosboard only..."

    # Start rosboard in the foreground
    ./run
fi