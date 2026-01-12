

bazel() {
    local cmd=${1:-help}
    [ $# -gt 0 ] && shift
    
    docker run --rm \
        --network host \
        -v $(pwd):/home/builder/workspace \
        -v minimal-bazel-cache:/home/builder/.cache \
        minimal-bazel-container "$cmd" --config=minimal-bazel-container "$@"
}

console() {
    docker run -it --rm --entrypoint /bin/bash \
        --network host \
        -v $(pwd):/home/builder/workspace \
        -v minimal-bazel-cache:/home/builder/.cache \
        minimal-bazel-container
}

help() {
    echo "Usage: ./run.sh <command>"
    echo ""
    echo "Commands:"
    echo "  bazel <args> - Run a Bazel command (e.g., ./run.sh bazel build //...)"
    echo "  console      - Open an interactive console in the container"
    echo "  cache-start  - Start a local remote cache container"
    echo "  cache-stop   - Stop the local remote cache container"
    echo "  clean        - Remove the Bazel cache volume and stop the cache container"
    echo "  help         - Show this help message"
}

cache_start() {
    # Start bazel-remote cache if not already running
    if ! docker ps --filter "name=bazel-cache" --format '{{.Names}}' | grep -q "bazel-cache"; then
        # Check if it exists but is stopped
        if docker ps -a --filter "name=bazel-cache" --format '{{.Names}}' | grep -q "bazel-cache"; then
            echo "Starting existing bazel-remote cache..."
            docker start bazel-cache > /dev/null
        else
            echo "Starting new bazel-remote cache..."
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
    docker stop bazel-cache || true
    docker rm bazel-cache || true
}

main() {
    # Automatically start cache for most commands
    case "${1:-help}" in
        help|cache-stop|clean)
            # Don't start cache for these
            ;;
        *)
            cache_start
            ;;
    esac

    case "${1:-help}" in
        bazel)
            shift
            bazel "$@"
            ;;
        console)
            console
            ;;
        cache-start)
            cache_start
            ;;
        cache-stop)
            cache_stop
            ;;
        clean)
            cache_stop
            docker volume rm minimal-bazel-cache || true
            docker volume rm minimal-bazel-remote-cache || true
            ;;
        run)
            shift
            bazel run "$@"
            ;;
        test)
            shift
            bazel test "$@"
            ;;
        build)
            shift
            bazel build "$@"
            ;;
        help)
            help
            ;;
        *)
            # Default to running bazel if command is unknown
            bazel "$@"
            ;;
    esac
}

# run only if the file is executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi