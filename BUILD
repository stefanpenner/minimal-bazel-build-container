sh_binary(
    name = "hello",
    srcs = ["scripts/hello.sh"],
)

cc_binary(
    name = "hello_cc",
    srcs = ["hello.cc"],
)

sh_test(
    name = "hello_test",
    srcs = ["scripts/test.sh"],
    args = ["$(location :hello)"],
    data = [":hello"],
)
