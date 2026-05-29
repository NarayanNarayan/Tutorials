"""Shared helpers for beyond-GoF multi-language demo generation."""

from __future__ import annotations

LANGS = ("java", "js", "ts", "cpp", "cs", "go", "py")

CATEGORY_THEMES: dict[str, str] = {
    "04-enterprise": "Orders, users, and persistence",
    "05-architecture": "System structure and boundaries",
    "06-concurrency": "Parallel tasks and coordination",
    "07-integration": "Legacy and distributed integration",
    "08-frontend": "UI state and data flow",
    "09-grasp-and-oop": "Responsibility and composition",
    "10-security": "Auth, claims, and secrets",
    "11-posa": "Event loops and async dispatch",
}


def hdr(pattern: str, category: str, intent: str, lang: str) -> str:
    theme = CATEGORY_THEMES.get(category, "Beyond GoF demo")
    if lang == "py":
        return f'''"""
{pattern} Pattern ({category})
Theme: {theme}
{intent}
"""'''
    return f"""/*
 * {pattern} Pattern ({category})
 * Theme: {theme}
 * {intent}
 */"""


def wrap(pattern: str, category: str, intent: str, bodies: dict[str, str]) -> dict[str, str]:
    return {lang: hdr(pattern, category, intent, lang) + bodies[lang] for lang in LANGS}
