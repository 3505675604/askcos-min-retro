#!/usr/bin/env python3

"""
Minimal Mongo bootstrap placeholder for the all-in-one prototype.

Intended responsibilities in later iterations:
- create required collections
- seed minimal user/result collections
- import minimal retro_templates
- import minimal buyables
"""

from pymongo import MongoClient


def main() -> None:
    client = MongoClient(
        host="127.0.0.1",
        port=27017,
        serverSelectionTimeoutMS=1000,
    )
    db = client["askcos"]
    for name in [
        "users",
        "banned_chemicals",
        "banned_reactions",
        "retro_templates",
        "buyables",
    ]:
        db[name].create_index("_id")

    results_db = client["results"]
    results_db["results"].create_index("_id")


if __name__ == "__main__":
    main()
