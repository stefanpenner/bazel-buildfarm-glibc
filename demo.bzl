"""A single-action C rule to expose both sides of toolchain resolution."""

def _compiler(ctx):
    return [platform_common.ToolchainInfo(
        path = ctx.attr.path,
        sysroot = ctx.files.sysroot,
    )]

compiler = rule(
    implementation = _compiler,
    attrs = {
        "path": attr.string(mandatory = True),
        "sysroot": attr.label_list(allow_files = True),
    },
)

def _program(ctx):
    cc = ctx.toolchains["//:c"]
    binary = ctx.actions.declare_file(ctx.label.name)
    report = ctx.actions.declare_file(ctx.label.name + ".worker")
    ctx.actions.run(
        mnemonic = "BuildHello",
        executable = "/bin/bash",
        arguments = [
            ctx.file._script.path,
            cc.path,
            ctx.file.src.path,
            binary.path,
            report.path,
        ] + [f.path for f in cc.sysroot],
        inputs = [ctx.file.src, ctx.file._script] + cc.sysroot,
        outputs = [binary, report],
        env = {"PATH": "/usr/bin:/bin"},
        toolchain = "//:c",
    )
    return [DefaultInfo(files = depset([binary, report]))]

c_program = rule(
    implementation = _program,
    attrs = {
        "src": attr.label(allow_single_file = [".c"], mandatory = True),
        "_script": attr.label(default = "//:compile.sh", allow_single_file = True),
    },
    toolchains = ["//:c"],
)
