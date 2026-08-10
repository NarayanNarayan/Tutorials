"""
TerminusDB Python client — a tour of the API.

    python -m venv .venv
    .venv/Scripts/activate        # Windows;  source .venv/bin/activate elsewhere
    pip install terminusdb-client requests
    python example.py

Requires the seeded `admin/example` database (see ../../00-setup).

Version note: on Python 3.12+ pip installs terminusdb-client 10.2.4, because
10.2.6 pins python_requires <3.12. 10.2.4 works against server 12.0.6 for
everything below — this file was run against exactly that combination.
"""

import requests
from terminusdb_client import Client, WOQLQuery

SERVER = "http://localhost:6363"
AUTH = ("admin", "root")


def main() -> None:
    client = Client(SERVER)
    # `team` is the v10 client's name for what the server calls the organization.
    client.connect(user="admin", password="root", team="admin", db="example")

    # ---- server -------------------------------------------------------
    info = client.info()
    print("server:", info["api:info"]["terminusdb"]["version"])

    # ---- read documents -----------------------------------------------
    films = list(client.get_documents_by_type("Film"))
    print("films:", ", ".join(sorted(f["title"] for f in films)))

    ireland = client.get_document("Country/Ireland")
    print("one document:", ireland)

    # ---- WOQL ----------------------------------------------------------
    query = (
        WOQLQuery()
        .triple("v:F", "@schema:title", "v:Title")
        .triple("v:F", "@schema:year", "v:Year")
    )
    result = client.query(query)
    print("woql rows:", len(result["bindings"]))
    for row in sorted(result["bindings"], key=lambda r: -r["Year"]["@value"]):
        print(f'   {row["Year"]["@value"]}  {row["Title"]["@value"]}')

    # ---- branches -------------------------------------------------------
    print("branches:", client.get_all_branches())

    # ---- GraphQL (no client support — plain requests) -------------------
    response = requests.post(
        f"{SERVER}/api/graphql/admin/example",
        auth=AUTH,
        json={
            "query": """
                query {
                  Film(orderBy: { year: DESC }, limit: 2) {
                    title
                    year
                    cast { name }
                  }
                }
            """
        },
        timeout=30,
    )
    print("graphql:", response.json()["data"])

    # ---- write, then undo ----------------------------------------------
    ids = client.insert_document(
        {"@type": "Country", "name": "Portugal"},
        commit_msg="python example insert",
    )
    print("inserted:", ids)

    client.delete_document("Country/Portugal", commit_msg="python example cleanup")
    # Plain ASCII here: the default Windows console codepage mangles non-ASCII.
    print("deleted Country/Portugal - dataset unchanged")


if __name__ == "__main__":
    main()
