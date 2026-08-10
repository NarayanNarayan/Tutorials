"""
Deliberately flawed Python, used as the tutorial's third analysis target.

Section 14 imports this to compare frontends. Python's CPG is less complete
than C's — the tutorial says so plainly rather than pretending otherwise.

This code exists to be analysed. Do not run it.
"""

import os
import subprocess
import sqlite3


def run_report(name):
    """Command injection: `name` is interpolated into a shell command."""
    os.system("generate_report --for " + name)


def run_report_safe(name):
    """The safe counterpart: no shell, arguments passed as a list."""
    subprocess.run(["generate_report", "--for", name], check=False)


def lookup(conn, username):
    """SQL injection: string-built query."""
    cur = conn.cursor()
    cur.execute("SELECT * FROM users WHERE name = '%s'" % username)
    return cur.fetchall()


def lookup_safe(conn, username):
    """Parameterised query."""
    cur = conn.cursor()
    cur.execute("SELECT * FROM users WHERE name = ?", (username,))
    return cur.fetchall()


def evaluate(expr):
    """Arbitrary code execution via eval."""
    return eval(expr)


def main():
    import sys

    if len(sys.argv) > 1:
        arg = sys.argv[1]
        run_report(arg)
        evaluate(arg)
        conn = sqlite3.connect(":memory:")
        lookup(conn, arg)


if __name__ == "__main__":
    main()
