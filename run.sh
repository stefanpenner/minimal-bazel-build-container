

bazel() {
    local cmd=${1:-help}
    [ $# -gt 0 ] && shift
    docker run --rm \
        -v $(pwd):/home/builder/workspace \
        -v minimal-bazel-cache:/home/builder/.cache \
        minimal-bazel-container "$cmd" --config=minimal-bazel-container "$@"
}

console() {
    docker run -it --rm --entrypoint /bin/bash \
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
    echo "  clean        - Remove the Bazel cache volume"
    echo "  help         - Show this help message"
}

main() {
    case "${1:-help}" in
        bazel)
            shift
            bazel "$@"
            ;;
        console)
            console
            ;;
        clean)
            docker volume rm minimal-bazel-cache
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