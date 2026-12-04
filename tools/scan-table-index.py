#!/usr/bin/env python3
  
import argparse
import json as json
import sys

from ingest_api import ingest_api
from ingest_util import fatal, argument_parser

def parseArguments():
    parser = argument_parser(
        "Scan, analyze and report table index on the specified table in a scope of a database")
    parser.add_argument_bool(
        "--overlap",
        "Specifis if the index is in the overlap table")
    parser.add_argument(
        "--database",
        """The required name of a database where the table is registered.
        The database should exist and it should be published.""")
    parser.add_argument(
        "--table",
        """The required name of a table where the index will be scanned.
        The table should exist and it should be published.""")

    args = parser.parse_args()
    if args.database is None or args.database == "":
        fatal("The database name is required.")
    if args.table is None or args.table == "":
        fatal("The table name is required.")

    return args

if __name__ == '__main__':

    args = parseArguments()

    api = ingest_api(args.qserv_config, args.debug)
    info = api.scan_table_index(args.database, args.table, 1 if args.overlap else 0)
    print("success:  ", info["success"])
    print("warning:  ", info["warning"])
    print("error:    ", info["error"])
    print("error_ext:", info["error_ext"])
    print("status:   ")
    print("  database:", info["status"]["database"])
    print("  table:   ", info["status"]["table"])
    print("  indexes: ")
    for index in info["status"]["indexes"]:
        print("    {}".format(index["name"]))
        print("        type:    {}".format(index["type"]))
        print("        unique:  {}".format("Yes" if index["unique"] else "No"))
        print("        status:  {} [{}/{}]".format(index["status"], index["num_replicas"], index["num_replicas_total"]))
        print("        comment: {}".format(index["comment"]))
