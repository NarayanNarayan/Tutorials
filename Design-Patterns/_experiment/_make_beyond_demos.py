#!/usr/bin/env python3
"""Build _beyond_demo_data.py — 57 beyond-GoF demos (Repository excluded)."""

from __future__ import annotations

import json
from pathlib import Path

OUT = Path(__file__).with_name("_beyond_demo_data.py")


def q(s: str) -> str:
    return json.dumps(s, ensure_ascii=False)


def wrap_py(name: str, core: str) -> str:
    return (
        "from __future__ import annotations\n\n"
        + core.strip()
        + "\n\ndef main() -> None:\n"
        + f'    print("=== {name} Demo ===")\n'
        + "    _run()\n"
        + '    print("=== Done ===")\n\n'
        + 'if __name__ == "__main__":\n    main()\n'
    )


def wrap_java(name: str, core: str) -> str:
    return (
        f"public class {name} {{\n"
        + core.strip()
        + "\n    public static void main(String[] args) {\n"
        + f'        System.out.println("=== {name} Demo ===");\n'
        + "        run();\n"
        + '        System.out.println("=== Done ===");\n'
        + "    }\n}\n"
    )


def wrap_js(name: str, core: str) -> str:
    return (
        core.strip()
        + "\nfunction main() {\n"
        + f'  console.log("=== {name} Demo ===");\n'
        + "  run();\n"
        + '  console.log("=== Done ===");\n'
        + "}\nmain();\n"
    )


def wrap_ts(name: str, core: str) -> str:
    c = core.strip()
    if "function run()" in c and "function run():" not in c:
        c = c.replace("function run()", "function run(): void")
    return wrap_js(name, c)


def wrap_cpp(name: str, core: str) -> str:
    hdr = (
        "#include <iostream>\n#include <string>\n#include <vector>\n"
        "#include <map>\n#include <memory>\n#include <optional>\n"
        "#include <functional>\n#include <queue>\n#include <thread>\n"
        "#include <mutex>\n#include <condition_variable>\n#include <chrono>\n"
        "#include <set>\n#include <sstream>\n#include <atomic>\n#include <future>\n"
        "#include <algorithm>\n#include <numeric>\n"
    )
    return (
        hdr
        + core.strip()
        + "\nint main() {\n"
        + f'    std::cout << "=== {name} Demo ===\\n";\n'
        + "    run();\n"
        + '    std::cout << "=== Done ===\\n";\n'
        + "    return 0;\n}\n"
    )


def wrap_cs(name: str, core: str) -> str:
    return (
        "using System;\nusing System.Collections.Generic;\nusing System.Linq;\n"
        "using System.Threading;\nusing System.Threading.Tasks;\n"
        + core.strip()
        + "\n"
        + f'Console.WriteLine("=== {name} Demo ===");\n'
        + "Run();\n"
        + 'Console.WriteLine("=== Done ===");\n'
    )


def wrap_go(name: str, core: str) -> str:
    return (
        "package main\n\nimport (\n\t\"fmt\"\n\t\"sync\"\n\t\"time\"\n)\n\n"
        + core.strip()
        + "\n\nfunc main() {\n"
        + f'\tfmt.Println("=== {name} Demo ===")\n'
        + "\trun()\n"
        + '\tfmt.Println("=== Done ===")\n'
        + "}\n"
    )


def D(name: str, cat: str, py: str, java: str, js: str, ts: str, cpp: str, cs: str, go: str) -> dict:
    return {
        "cat": cat,
        "py": wrap_py(name, py),
        "java": wrap_java(name, java),
        "js": wrap_js(name, js),
        "ts": wrap_ts(name, ts or js),
        "cpp": wrap_cpp(name, cpp),
        "cs": wrap_cs(name, cs),
        "go": wrap_go(name, go),
    }


# Load pattern bodies from companion module (keeps this file small)
from _beyond_pattern_bodies import PATTERN_BODIES  # noqa: E402

DEMOS: dict[str, dict] = {name: D(name, cat, *bodies) for name, cat, *bodies in PATTERN_BODIES}


def main() -> None:
    lines = [
        '"""Beyond-GoF demo bodies (57 patterns; Repository in _create_beyond_builders.py)."""',
        "",
        "from __future__ import annotations",
        "",
        "DEMOS: dict[str, dict] = {",
    ]
    for name in sorted(DEMOS.keys()):
        d = DEMOS[name]
        lines.append(f'    "{name}": {{')
        lines.append(f'        "cat": "{d["cat"]}",')
        for lang in ("py", "java", "js", "ts", "cpp", "cs", "go"):
            lines.append(f'        "{lang}": {q(d[lang])},')
        lines.append("    },")
    lines.append("}")
    lines.append("")
    OUT.write_text("\n".join(lines), encoding="utf-8")
    print(f"Wrote {OUT} ({OUT.stat().st_size} bytes, {len(DEMOS)} patterns)")


if __name__ == "__main__":
    main()
