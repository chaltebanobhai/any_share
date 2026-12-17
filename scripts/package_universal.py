"""Assemble an unsigned universal APK from matching Android release packages.

Pass the localized base APK, an input APK and freshly compiled libapp.so for
each ABI, then align and sign the new output with the installation's key.
"""
import argparse
import struct
from pathlib import Path
from zipfile import ZipFile

ABIS = {"armeabi-v7a": (1, 40), "arm64-v8a": (2, 183), "x86_64": (2, 62)}


def check_elf(payload, abi):
    elf_class, machine = ABIS[abi]
    if (payload[:4] != b"\x7fELF" or payload[4:6] != bytes((elf_class, 1))
            or struct.unpack_from("<H", payload, 18)[0] != machine):
        raise ValueError(f"Wrong ELF architecture for {abi}")


def assemble(base, variants, output):
    if {variant[0] for variant in variants} != set(ABIS) or len(variants) != len(ABIS):
        raise ValueError("Provide one APK and AOT library for each supported ABI.")
    with ZipFile(base) as source, ZipFile(output, "x") as dest:
        for item in source.infolist():
            name = item.filename.upper()
            if name.startswith("LIB/") or (name.startswith("META-INF/") and
                    name.endswith((".RSA", ".DSA", ".EC", ".SF", "/MANIFEST.MF"))):
                continue
            dest.writestr(item, source.read(item))
        for abi, apk, compiled in variants:
            prefix = f"lib/{abi}/"
            with ZipFile(apk) as split:
                entries = [item for item in split.infolist()
                           if item.filename.startswith(prefix) and item.filename.endswith(".so")]
                names = {item.filename[len(prefix):] for item in entries}
                if not {"libapp.so", "libflutter.so"}.issubset(names):
                    raise ValueError(f"Incomplete native libraries for {abi}")
                for item in entries:
                    data = Path(compiled).read_bytes() if item.filename == prefix + "libapp.so" else split.read(item)
                    check_elf(data, abi)
                    dest.writestr(item, data)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base")
    parser.add_argument("output")
    parser.add_argument("--variant", action="append", nargs=3, required=True,
                        metavar=("ABI", "APK", "AOT_LIBRARY"))
    args = parser.parse_args()
    assemble(args.base, args.variant, args.output)
