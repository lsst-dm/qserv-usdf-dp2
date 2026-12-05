#!/usr/bin/env python3

import argparse
import json as json
import sys

from ingest_api import ingest_api
from ingest_util import fatal, argument_parser

def parseArguments():
    parser = argument_parser(
        "Change worker's status in the configuration of the Replication System")
    parser.add_argument(
        "worker",
        "The unique identifier of a worker affected by the change.")
    parser.add_argument(
        "--is-enabled",
        """The worker is enabled for the replica management operations. Note the complementary
        status --is-read-only which may further restrict the worker's role in the replica management.
        Allowed values: 0 - to disable the worker, any other number - to enable the worker.
        If the option is omitted then the status won't be changed.""")
    parser.add_argument(
        "--is-read-only",
        """The status applies to the enabled workers only. Allowed values: 0 - lift the read-only
        status of the enabled worker, any other number - turn the enabled worker into
        te read-only state. If the option is omitted then the status won't be changed.""")

    args = parser.parse_args()
    if args.worker == "":
        fatal("The worker can't be empty.")
    if args.is_enabled is None or args.is_enabled == "":
        args.is_enabled = None
    else:
        try:
            args.is_enabled = int(args.is_enabled)
        except:
            fatal("The --is-enabled is not a number.")
    if args.is_read_only is None or args.is_read_only == "":
        args.is_read_only = None
    else:
        try:
            args.is_read_only = int(args.is_read_only)
        except:
            fatal("The --is-read-only is not a number.")

    return args

if __name__ == '__main__':
    args = parseArguments()
    api = ingest_api(args.qserv_config, args.debug)
    res = api.set_worker_status(args.worker, args.is_enabled, args.is_read_only)
    if args.verbose:
        print(res)
