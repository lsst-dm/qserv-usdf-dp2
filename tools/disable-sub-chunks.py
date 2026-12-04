#!/usr/bin/env python3

import argparse
import json as json
import sys

from ingest_api import ingest_api
from ingest_util import fatal, argument_parser

def parseArguments():
    parser = argument_parser(
        "Removed materialized sub-chunks from the specified director table")
    parser.add_argument(
        "--database",
        """The required name of a database where the table will be registered.
        The database should exist and it should not be published.""")
    parser.add_argument(
        "--table",
        """The required name of a table affected by the operation.
        The table should exist.""")

    args = parser.parse_args()
    if args.database is None or args.database == "":
        fatal("The database name is required.")
    if args.table is None or args.table == "":
        fatal("The table name is required.")

    return args

if __name__ == '__main__':
    args = parseArguments()
    api = ingest_api(args.qserv_config, args.debug)
    api.persist_sub_chunks(args.database, args.table, False)

