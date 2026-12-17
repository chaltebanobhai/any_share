"""Prepare pinned dependencies for the English 2.2.4 edition before flutter pub get."""
from pathlib import Path
import json
import subprocess

root = Path(__file__).resolve().parents[1]
patches = root / "scripts" / "english_dependencies"
overrides = ["dependency_overrides:"]
for pin in json.loads((patches / "pins.json").read_text()):
    name = pin["name"]
    checkout = root / "vendor" / name
    checkout.mkdir(parents=True, exist_ok=True)

    def git(*args, check=True):
        return subprocess.run(["git", "-C", str(checkout), *args], check=check)

    if not (checkout / ".git").exists():
        git("init", "--quiet")
        git("fetch", "--depth=1", pin["url"], pin["ref"])
        git("checkout", "--quiet", "FETCH_HEAD")
    actual = subprocess.check_output(["git", "-C", str(checkout), "rev-parse", "HEAD"], text=True).strip()
    if actual != pin["ref"]:
        raise SystemExit(f"Unexpected revision for {name} in {checkout}")
    patch = patches / (name + ".patch")
    if patch.exists() and git("apply", "--reverse", "--check", str(patch), check=False).returncode:
        git("apply", str(patch))
    overrides.extend([f"  {name}:", f"    path: vendor/{name}/{pin['path']}"])
overrides.extend(["  ffi: ^2.0.1", "  flutter_svg: ^1.1.0", "  fwfh_text_style: 2.22.8+1"])
(root / "pubspec_overrides.yaml").write_text("\n".join(overrides) + "\n")
