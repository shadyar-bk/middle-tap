"""Generate compile-time declarations. Droppy supplies the runtime framework."""
from pathlib import Path
import re
import subprocess
import sys

sdk, out = map(Path, sys.argv[1:])
out.mkdir(parents=True)
files = []
for src in sorted((sdk / "Sources/DroppyKit").rglob("*.swift")):
    if ".docc" in str(src):
        continue
    # The command line toolchain lacks the Xcode SwiftUI macro plugins.
    source = src.read_text().replace("@State ", "@CompatState ")
    source = re.sub(
        r"@Entry var (\w+): Bool = false",
        r"private struct Key_\1: ContainerValueKey { static let defaultValue = false }\n"
        r"    var \1: Bool { get { self[Key_\1.self] } set { self[Key_\1.self] = newValue } }",
        source,
    )
    dest = out / src.name
    if dest.exists():
        raise ValueError(f"Duplicate SDK source filename: {src.name}")
    dest.write_text(source)
    files.append(dest)

alias = out / "Compat.swift"
alias.write_text("import SwiftUI\npublic typealias CompatState<T> = SwiftUI.State<T>\n")
subprocess.run([
    "swiftc", "-swift-version", "5", "-emit-module", "-enable-library-evolution",
    "-module-name", "DroppyKit", "-emit-module-path", out / "DroppyKit.swiftmodule",
    alias, *files,
], check=True)
