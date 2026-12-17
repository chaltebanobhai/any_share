"""Prepare the English privacy screen for the official 2.2.4 Windows/ARM64 packages."""

import argparse
from pathlib import Path
from zipfile import ZipFile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("windows", type=Path, help="Extracted Windows app directory")
    parser.add_argument("apk", type=Path, help="Original Android APK")
    parser.add_argument("output", type=Path, help="New unsigned APK (align and sign before use)")
    args = parser.parse_args()
    if args.output.exists():
        parser.error("Choose a new output filename.")
    assets = Path(__file__).resolve().parents[1] / "assets"
    english = (assets / "privacy_policy.en.md").read_text(encoding="utf-8")
    guide = (
        "The left button (我不同意) means **I disagree**. "
        "The right button (同意继续) means **Agree and continue**. "
        "To switch the app menus later, open 设置 (Settings), "
        "choose 语言 (Language), then select English."
    )
    windows_asset = args.windows / "data/flutter_assets/assets/privacy_policy.md"
    apk_asset = "assets/flutter_assets/assets/privacy_policy.md"
    with ZipFile(args.apk) as source:
        original = source.read(apk_asset).decode("utf-8")
        contents = f"{english.strip()}\n\n{guide}\n\n---\n\n{original.strip()}\n\n{guide}\n"
        if windows_asset.read_text(encoding="utf-8").strip() not in (original.strip(), contents.strip()):
            parser.error("Windows and Android policy files do not match.")
        with ZipFile(args.output, "x") as output:
            for entry in source.infolist():
                name = entry.filename
                if name.upper().startswith("META-INF/") and name.upper().endswith(
                    (".SF", ".RSA", ".DSA", ".EC", "/MANIFEST.MF")
                ):
                    continue
                with source.open(entry) as stream:
                    data = stream.read()
                output.writestr(entry, contents.encode("utf-8") if name == apk_asset else data)
    windows_asset.write_text(contents, encoding="utf-8")


if __name__ == "__main__":
    main()
