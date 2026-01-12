

minimal() {
    docker run --rm \
        -v $(pwd):/home/builder/workspace \
        -v $(pwd)/.bazel-cache:/home/builder/.cache \
        minimal-bazel run //:hello
}

console() {
    docker run -it --rm --entrypoint /bin/bash \
        -v $(pwd):/home/builder/workspace \
        -v $(pwd)/.bazel-cache:/home/builder/.cache \
        minimal-bazel
}

help() {
    echo "Usage: ./run.sh <command>"
    echo ""
    echo "Commands:"
    echo "  minimal - Run the minimal Bazel build container"
    echo "  console - Open an interactive console in the container"
    echo "  help    - Show this help message"
}

main() {
    case "${1:-help}" in
        minimal)
            minimal
            ;;
        console)
            console
            ;;
        help)
           help
            ;;
        *)
            echo "Unknown command: $1"
            run help
            exit 1
            ;;
    esac
}

# run only if the file is executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi