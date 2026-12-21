# Which worker builds hello?

Build one C program on glibc 2.35. Run it on glibc 2.31.

## Run the example

Use Linux x86-64 with Bazelisk and Docker Compose v2.
Make sure that port 8980 is free.

```sh
./demo
```

The script starts Buildfarm and two workers. It clears the local Bazel
outputs for this project. It builds `//:hello` and runs
the program in Debian 11. It then stops the services.

```text
jammy: glibc 2.35
hello from glibc 2.31 headers
```

The first line comes from the worker. The second line shows the version
of the headers that GCC used.

## Follow one build

1. The [rule](demo.bzl) requests a C toolchain for `hello.c`.
2. The [target platform](.bazelrc) selects Bullseye. Its glibc constraint is `2.31`.
3. The [toolchain](BUILD.bazel) supports this target. It selects glibc `2.35` for GCC.
4. Bazel selects Jammy as the execution platform. Its `exec_properties` send
   `glibc=2.35` to Buildfarm.
5. Buildfarm puts the action in the [Jammy queue](farm/config.yml).
   Each [worker](farm/worker.sh) reports its glibc version. Jammy matches.
   Noble has 2.39.
6. [GCC](compile.sh) uses the [two pinned Debian packages](MODULE.bazel)
   as the sysroot. They supply the target headers and libraries.

## Check the handoff

Run `bazel aquery //:hello`. Find these lines in the output.

```text
Execution platform: //:jammy
ExecutionInfo: {glibc: 2.35}
```

Bazel compares constraint labels. Buildfarm compares property values.
Both use exact matches in this example.

The worker supplies GCC. This small rule only builds one C file.
