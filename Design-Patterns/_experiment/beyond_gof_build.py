#!/usr/bin/env python3
"""Build beyond_gof_impls.py with IMPLEMENTATIONS for 58 beyond-GoF patterns."""

from __future__ import annotations

from pathlib import Path

from _beyond_builders import BUILDERS
from beyond_gof_meta import BEYOND_PATTERNS

OUT = Path(__file__).resolve().parent / "beyond_gof_impls.py"
LANGS = ("java", "js", "ts", "cpp", "cs", "go", "py")


def all_pattern_names() -> list[str]:
    return [name for patterns in BEYOND_PATTERNS.values() for name in patterns]


def build_all_implementations() -> dict[str, dict[str, str]]:
    expected = all_pattern_names()
    missing = [name for name in expected if name not in BUILDERS]
    extra = [name for name in BUILDERS if name not in expected]
    if missing:
        raise RuntimeError(f"Missing pattern builders: {missing}")
    if extra:
        raise RuntimeError(f"Unexpected builders not in BEYOND_PATTERNS: {extra}")
    return {name: BUILDERS[name]() for name in expected}


def write_beyond_gof_impls(path: Path | None = None) -> Path:
    path = path or OUT
    implementations = build_all_implementations()
    lines = [
        '"""Beyond-GoF design pattern implementations for all tutorial languages."""',
        "",
        "from __future__ import annotations",
        "",
        "IMPLEMENTATIONS: dict[str, dict[str, str]] = {",
    ]
    for name, langs in implementations.items():
        lines.append(f'    "{name}": {{')
        for lang in LANGS:
            lines.append(f'        "{lang}": {repr(langs[lang])},')
        lines.append("    },")
    lines.append("}")
    lines.append("")
    path.write_text("\n".join(lines), encoding="utf-8")
    return path


if __name__ == "__main__":
    out = write_beyond_gof_impls()
    count = len(build_all_implementations())
    print(f"Wrote {out} with {count} patterns x 7 languages")
