#!/usr/bin/env bash

bazel() {
    local cmd=${1:-help}
    [ $# -gt 0 ] && shift
    
    local tty_arg=""
    [ -t 1 ] && tty_arg="-it"

    # Ensure the builder container is running
    container_start > /dev/null

    # Run the command via docker exec for maximum speed (warm Bazel server)
    docker exec $tty_arg minimal-bazel-builder bazel "$cmd" --config=minimal-bazel-container "$@"
}

console() {
    local tty_arg=""
    [ -t 1 ] && tty_arg="-it"
    container_start > /dev/null
    docker exec $tty_arg minimal-bazel-builder /bin/bash
}

help() {
    echo "Usage: ./run.sh <command>"
    echo ""
    echo "Commands:"
    echo "  bazel <args> - Run a Bazel command (e.g., ./run.sh bazel build //...)"
    echo "  console      - Open an interactive console in the container"
    echo "  stop         - Stop the persistent build container and cache"
    echo "  clean        - Remove all volumes and containers"
    echo "  help         - Show this help message"
}

container_start() {
    # 1. Ensure the remote cache is running
    cache_start > /dev/null

    # 2. Ensure the builder container is running
    if ! docker ps --filter "name=^minimal-bazel-builder$" --format '{{.Names}}' | grep -q "minimal-bazel-builder"; then
        # If it exists but is stopped, remove it (to ensure fresh volume mount if needed)
        docker rm -f minimal-bazel-builder > /dev/null 2>&1 || true
        
        # Start a new persistent container with overridden entrypoint
        docker run -d --name minimal-bazel-builder \
            --entrypoint /bin/bash \
            --network host \
            -v $(pwd):/home/builder/workspace \
            -v minimal-bazel-cache:/home/builder/.cache \
            minimal-bazel-container -c "sleep infinity" > /dev/null
    fi
}

container_stop() {
    echo "Stopping persistent builder container..."
    docker stop minimal-bazel-builder > /dev/null 2>&1 || true
    docker rm minimal-bazel-builder > /dev/null 2>&1 || true
}

cache_start() {
    if ! docker ps --filter "name=^bazel-cache$" --format '{{.Names}}' | grep -q "bazel-cache"; then
        if docker ps -a --filter "name=^bazel-cache$" --format '{{.Names}}' | grep -q "bazel-cache"; then
            docker start bazel-cache > /dev/null
        else
            docker run -d --name bazel-cache \
                --restart always \
                -p 9092:9092 \
                -v minimal-bazel-remote-cache:/data \
                buchgr/bazel-remote-cache --max_size 10 > /dev/null
        fi
    fi
}

cache_stop() {
    echo "Stopping bazel-remote cache..."
    docker stop bazel-cache > /dev/null 2>&1 || true
    docker rm bazel-cache > /dev/null 2>&1 || true
}

main() {
    case "${1:-help}" in
        stop)
            container_stop
            cache_stop
            ;;
        clean)
            container_stop
            cache_stop
            docker volume rm minimal-bazel-cache || true
            docker volume rm minimal-bazel-remote-cache || true
            ;;
        help)
            help
            ;;
        bazel|console|run|test|build)
            # These commands use the builder
            bazel "$@"
            ;;
        *)
            # Default to running bazel
            bazel "$@"
            ;;
    esac
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
