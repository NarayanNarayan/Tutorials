#!/usr/bin/env python3
"""Generate beyond-GoF Design Patterns tutorial files (58 patterns × 7 languages)."""

from __future__ import annotations

from pathlib import Path

from beyond_gof_meta import BEYOND_META, BEYOND_PATTERNS, CATEGORY_TITLES

ROOT = Path(__file__).resolve().parent.parent


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def display_name(name: str) -> str:
    import re

    spaced = re.sub(r"([a-z])([A-Z])", r"\1 \2", name)
    spaced = spaced.replace("Of", " of ").replace("And", " and ")
    return re.sub(r"\s+", " ", spaced).strip()


def gen_readme(category: str, name: str) -> str:
    m = BEYOND_META[name]
    display = display_name(name)
    libs = "\n".join(f"- **{lang}**: {ref}" for lang, ref in m["libraries"])
    return f"""# {display} Pattern

## Intent

{m['intent']}

## Problem / Solution

**Problem:** {m['problem']}

**Solution:** {m['solution']}

## Structure

```mermaid
classDiagram
    class Client
    class {name}
    Client --> {name}
```

## When to Use

{m['when_use']}

## When Not to Use

{m['when_not']}

## Relation to GoF

{m['gof_relation']}

## Trade-offs

{m['tradeoffs']}

## In the Wild

{libs}

## Run Examples

```bash
# Java
javac {name}.java && java {name}

# JavaScript
node {name}.js

# TypeScript
npx tsx {name}.ts

# C++
g++ -std=c++17 -o demo {name}.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile={category}/{name}/{name}.cs

# Go
go run {name}.go

# Python
python3 {name}.py
```

## Language Comparison

{m['compare']}
"""


def gen_category_readme(category: str, patterns: list[str]) -> str:
    title = CATEGORY_TITLES[category]
    lines = [f"# {title}", ""]
    for name in patterns:
        lines.append(f"- [{display_name(name)}]({name}/README.md)")
    lines.append("")
    return "\n".join(lines)


def gen_beyond_gof_index() -> str:
    lines = [
        "# Beyond GoF Patterns — Master Index",
        "",
        "Patterns outside the classic Gang of Four catalog. Runnable examples live in `04-enterprise/` through `11-posa/`.",
        "",
        "| Pattern | Category | GoF relation | Key libraries |",
        "|---------|----------|--------------|---------------|",
    ]
    for category, patterns in BEYOND_PATTERNS.items():
        cat_label = CATEGORY_TITLES[category]
        for name in patterns:
            m = BEYOND_META[name]
            libs = "; ".join(ref for _, ref in m["libraries"][:2])
            rel = m["gof_relation"].split(".")[0].replace("\n", " ")
            lines.append(
                f"| [{display_name(name)}](../{category}/{name}/) | {cat_label} | {rel} | {libs} |"
            )
    lines.extend(["", "See also: [real-world-usage.md](real-world-usage.md)", ""])
    return "\n".join(lines)


if __name__ == "__main__":
    from beyond_gof_impls import IMPLEMENTATIONS

    total_patterns = 0
    for category, patterns in BEYOND_PATTERNS.items():
        write(ROOT / category / "README.md", gen_category_readme(category, patterns))

        for name in patterns:
            folder = ROOT / category / name
            write(folder / "README.md", gen_readme(category, name))
            impl = IMPLEMENTATIONS[name]
            write(folder / f"{name}.java", impl["java"])
            write(folder / f"{name}.js", impl["js"])
            write(folder / f"{name}.ts", impl["ts"])
            write(folder / f"{name}.cpp", impl["cpp"])
            write(folder / f"{name}.cs", impl["cs"])
            write(folder / f"{name}.go", impl["go"])
            write(folder / f"{name}.py", impl["py"])
            total_patterns += 1

    write(ROOT / "docs" / "beyond-gof-index.md", gen_beyond_gof_index())
    print(f"Generated {total_patterns} patterns × 7 languages + docs/beyond-gof-index.md")
