#!/usr/bin/env python3
"""Prepare an educator worksheet and validate recorded content approvals.

This verifies review records, not Filipino language accuracy. It never edits
stories, translates words, approves content, or invents reference sources.
"""
import argparse
import datetime
import hashlib
import json
import re
from pathlib import Path, PurePosixPath
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "mobile/flutter_app/assets/stories"
CHECKS = ("narrative", "vocabulary", "quiz", "reading_level", "artwork")


def content_digest(story):
    content = {key: value for key, value in story.items()
               if key not in ("review", "review_status")}
    data = json.dumps(content, ensure_ascii=False, sort_keys=True,
                      separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(data).hexdigest()


def asset_names(story):
    names = {story.get("cover")}
    for page in story.get("pages", []):
        names.update((page.get("illustration"), page.get("narration")))
    names.discard(None)
    names.discard("")
    for name in names:
        if not isinstance(name, str) or PurePosixPath(name).is_absolute() or \
                ".." in PurePosixPath(name).parts or urlparse(name).scheme:
            raise ValueError("Asset paths must stay inside the story package")
    return names


def asset_digests(story, package_dir):
    return {name: hashlib.sha256((package_dir / name).read_bytes()).hexdigest()
            for name in sorted(asset_names(story))}


def approval_errors(story, package_dir=None):
    if story.get("review_status") != "approved":
        return ["pending human language review"]
    record = story.get("review", {})
    if not isinstance(record, dict):
        return ["missing review record"]
    errors = []
    if not isinstance(record.get("reviewer"), str) or not record["reviewer"].strip():
        errors.append("missing reviewer")
    try:
        date = record.get("reviewed_on", "")
        if not isinstance(date, str) or re.fullmatch(r"\d{4}-\d{2}-\d{2}", date) is None:
            raise ValueError("Expected YYYY-MM-DD")
        datetime.date.fromisoformat(date)
    except (TypeError, ValueError):
        errors.append("missing or invalid review date")
    sources = record.get("sources", [])
    if not isinstance(sources, list) or not sources or not all(
            isinstance(source, str) and urlparse(source).scheme in ("http", "https")
            and urlparse(source).netloc for source in sources):
        errors.append("missing verified reference links")
    checks = record.get("checks", {})
    if not isinstance(checks, dict) or any(checks.get(check) is not True for check in CHECKS):
        errors.append("review checklist incomplete")
    if record.get("content_digest") != content_digest(story):
        errors.append("content changed after review")
    recorded_assets = record.get("asset_digests")
    if not isinstance(recorded_assets, dict) or set(recorded_assets) != asset_names(story):
        errors.append("asset review record incomplete")
    elif package_dir is not None:
        try:
            if recorded_assets != asset_digests(story, package_dir):
                errors.append("artwork or narration changed after review")
        except OSError:
            errors.append("reviewed asset missing")
    return errors


def review_template(story, package_dir=None):
    return {"reviewer": "", "reviewed_on": "", "sources": [],
            "content_digest": content_digest(story),
            "checks": {check: False for check in CHECKS},
            "asset_digests": asset_digests(story, package_dir) if package_dir else {}}


def write_audit(packages):
    lines = ["# Educator content worksheet", "",
             "Generated from bundled source packages. All quoted wording and answer keys are",
             "the current source, awaiting verification; this worksheet does not certify them.", "",
             "Review each narrative, word, answer, age range, duration, and illustration.",
             "Record approved edits in the package, then generate a review template for its final digest.", "",
             "Known wording to investigate in story_001: `bundan`, `sulayanin`, `namagisingat`.", ""]
    for package, story in packages:
        lines += [f"## {package}: {story['title']}", "",
                  f"Status: `{story.get('review_status')}`. Source digest: `{content_digest(story)}`.", "",
                  f"Current age range: {story.get('min_age')}–{story.get('max_age')}; "
                  f"level: {story.get('difficulty')}; duration: {story.get('reading_minutes')} minutes.", "",
                  f"![Current decorative artwork](../mobile/flutter_app/assets/stories/{package}/{story.get('cover')})", ""]
        for page in story["pages"]:
            lines += [f"### Page {page['page_number']}: {page.get('title', '')}", "",
                      page["content"], "", f"Illustration: `{page.get('illustration')}`.", ""]
        lines += ["### Vocabulary awaiting verification", ""]
        for word in story.get("vocabulary", []):
            lines += [f"- **{word['word']}** — current translation: {word.get('translation', '')}",
                      f"  Definition: {word.get('definition', '')}",
                      f"  Example: {word.get('example_sentence', '')}"]
        lines += ["", "### Quiz and answer key awaiting verification", ""]
        for question in (story.get("quiz") or {}).get("questions", []):
            lines += [f"- {question.get('prompt', question.get('question', ''))}"]
            for index, option in enumerate(question["options"]):
                marker = " [current answer key]" if index == question["correct_index"] else ""
                lines += [f"  {index + 1}. {option}{marker}"]
            lines += [f"  Current explanation: {question.get('explanation', '')}"]
        lines += [""]
    target = ROOT / "docs/CONTENT_AUDIT.md"
    target.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Wrote {target.relative_to(ROOT)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--require-approved", action="store_true")
    parser.add_argument("--write-audit", action="store_true")
    parser.add_argument("--template", metavar="PACKAGE")
    args = parser.parse_args()
    manifest = json.loads((ASSETS / "manifest.json").read_text(encoding="utf-8"))
    packages = [(package, json.loads((ASSETS / package / "story.json").read_text(encoding="utf-8")))
                for package in manifest["stories"]]
    if args.template:
        story = dict(packages).get(args.template)
        if story is None:
            parser.error("Unknown story package")
        print(json.dumps(review_template(story, ASSETS / args.template), ensure_ascii=False, indent=2))
        return 0
    if args.write_audit:
        write_audit(packages)
    blocked = False
    for package, story in packages:
        errors = approval_errors(story, ASSETS / package)
        print(f"{package}: {'; '.join(errors) if errors else 'recorded approval verified'}")
        if errors and (args.require_approved or story.get("review_status") == "approved"):
            blocked = True
    if args.require_approved and manifest.get("review_status") != "approved":
        print("Manifest is still awaiting human review.")
        blocked = True
    return 1 if blocked else 0


if __name__ == "__main__":
    raise SystemExit(main())
