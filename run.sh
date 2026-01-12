

minimal() {
    docker run --rm -v $(pwd):/home/builder/workspace minimal-bazel run //:hello
}

help() {
    echo "Usage: ./run.sh <command>"
    echo ""
    echo "Commands:"
    echo "  minimal - Run the minimal Bazel build container"
    echo "  help    - Show this help message"
}

main() {
    case "${1:-help}" in
        minimal)
            minimal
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