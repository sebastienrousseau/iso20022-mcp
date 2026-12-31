# SPDX-FileCopyrightText: 2023-2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT

"""The command line every server in the suite shares.

``serve`` is the body of each ``main()``: it parses ``--transport``,
``--host``, ``--port``, ``--ssl-certfile``, ``--ssl-keyfile`` and
``--version`` and hands the result to
:func:`_transports.run`. Flag names, defaults and help text live here and
nowhere else, so the suite is started and documented the same way.

Copied verbatim into every server of the suite.
"""

from __future__ import annotations

import argparse
from collections.abc import Sequence
from typing import Any

from iso20022_mcp._transports import (
    DEFAULT_HOST,
    DEFAULT_PORT,
    TRANSPORTS,
    run,
)


def add_arguments(parser: argparse.ArgumentParser) -> None:
    """Add the transport, bind and TLS flags to ``parser``."""
    group = parser.add_argument_group("transport")
    group.add_argument(
        "--transport",
        choices=TRANSPORTS,
        default="stdio",
        help=(
            "how to talk to the client: stdio (default; the client spawns "
            "this process), streamable-http (HTTP at --host:--port/mcp, "
            "protocol 2026-07-28 and 2025-11-25) or sse (the older HTTP+SSE "
            "transport at /sse and /messages/)"
        ),
    )
    group.add_argument(
        "--host",
        default=DEFAULT_HOST,
        help="interface to bind for the HTTP transports (default: 127.0.0.1)",
    )
    group.add_argument(
        "--port",
        type=int,
        default=DEFAULT_PORT,
        help="port to bind for the HTTP transports (default: 8000)",
    )
    group.add_argument(
        "--ssl-certfile",
        metavar="PATH",
        help="PEM certificate: serve the HTTP transports over HTTPS",
    )
    group.add_argument(
        "--ssl-keyfile",
        metavar="PATH",
        help="PEM private key for --ssl-certfile",
    )


def build_parser(prog: str, version: str) -> argparse.ArgumentParser:
    """The parser behind ``--help``, and the source of the manual page."""
    parser = argparse.ArgumentParser(
        prog=prog,
        description=f"{prog} {version}: an MCP server. Speaks stdio by default.",
    )
    parser.add_argument(
        "--version", action="version", version=f"{prog} {version}"
    )
    add_arguments(parser)
    return parser


def serve(
    server: Any, argv: Sequence[str] | None, prog: str, version: str
) -> None:
    """Parse ``argv`` and run ``server``: the body of every ``main()``."""
    parser = build_parser(prog, version)
    args = parser.parse_args(argv)
    run(
        server,
        args.transport,
        args.host,
        args.port,
        certfile=args.ssl_certfile,
        keyfile=args.ssl_keyfile,
    )
