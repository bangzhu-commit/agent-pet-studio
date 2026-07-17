from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from .brief import BriefAnswers, collect_interactive, render_brief
from .doctor import run_doctor
from .preview import render_previews
from .validate import validate_pet


def _print_doctor(report: dict) -> None:
    symbols = {"ok": "✓", "warning": "!", "error": "✗"}
    for check in report["checks"]:
        print(f"{symbols[check['status']]} {check['name']}: {check['detail']}")
    print(report["note"])


def _write_json(report: dict, output: str | None) -> None:
    serialized = json.dumps(report, ensure_ascii=False, indent=2)
    if output:
        path = Path(output).expanduser()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(serialized + "\n", encoding="utf-8")
        print(f"Wrote {path}")
    else:
        print(serialized)


def _brief_answers(args: argparse.Namespace) -> BriefAnswers:
    return BriefAnswers(
        name=args.name or "",
        species=args.species or "",
        personality=args.personality or "",
        style=args.style or "",
        identity_features=args.identity_features or "",
        movement=args.movement or "",
        photo_roles=args.photo_roles or "",
        exclusions=args.exclusions or "",
        anatomy_constraints=args.anatomy_constraints or "",
    )


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="agent-pet-studio",
        description="Species-neutral guide and QA toolkit for Codex desktop pets.",
    )
    subparsers = parser.add_subparsers(dest="command", required=True)

    doctor = subparsers.add_parser("doctor", help="Run read-only environment checks.")
    doctor.add_argument("--json", action="store_true", help="Print JSON output.")

    validate = subparsers.add_parser("validate", help="Validate one v2 pet package.")
    validate.add_argument("pet_directory")
    validate.add_argument(
        "--json",
        metavar="REPORT",
        nargs="?",
        const="",
        help="Print JSON, or write it to REPORT when a path is supplied.",
    )

    preview = subparsers.add_parser("preview", help="Render human-review QA media.")
    preview.add_argument("pet_directory")
    preview.add_argument("--out", required=True, help="Output directory.")

    brief = subparsers.add_parser(
        "brief", help="Create a species-neutral pet identity brief."
    )
    brief.add_argument("--lang", choices=("zh", "en"), default="zh")
    brief.add_argument("--out", help="Write the brief to this Markdown file.")
    brief.add_argument(
        "--non-interactive",
        action="store_true",
        help="Use supplied values and defaults without prompting.",
    )
    brief.add_argument("--name")
    brief.add_argument("--species")
    brief.add_argument("--personality")
    brief.add_argument("--style")
    brief.add_argument("--identity-features")
    brief.add_argument("--movement")
    brief.add_argument("--photo-roles")
    brief.add_argument("--exclusions")
    brief.add_argument("--anatomy-constraints")
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)

    if args.command == "doctor":
        report = run_doctor()
        if args.json:
            _write_json(report, None)
        else:
            _print_doctor(report)
        return 0 if report["ok"] else 1

    if args.command == "validate":
        report = validate_pet(args.pet_directory)
        if args.json is not None:
            _write_json(report, args.json or None)
        else:
            status = "PASS" if report["ok"] else "FAIL"
            print(f"{status}: {args.pet_directory}")
            for warning in report["warnings"]:
                print(f"warning: {warning}")
            for error in report["errors"]:
                print(f"error: {error}", file=sys.stderr)
        return 0 if report["ok"] else 1

    if args.command == "preview":
        try:
            outputs = render_previews(args.pet_directory, args.out)
        except ValueError as exc:
            print(str(exc), file=sys.stderr)
            return 1
        for output in outputs:
            print(output)
        return 0

    if args.command == "brief":
        answers = _brief_answers(args)
        if not args.non_interactive:
            answers = collect_interactive(answers, args.lang)
        rendered = render_brief(answers, args.lang)
        if args.out:
            path = Path(args.out).expanduser()
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(rendered, encoding="utf-8")
            print(f"Wrote {path}")
        else:
            print(rendered)
        return 0

    return 2
