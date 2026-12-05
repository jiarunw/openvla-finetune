"""Copy the license/notice files of every installed Python distribution into one folder,
plus a SUMMARY.tsv (name, version, declared license). Run at image build time so the
published image carries the license texts of all third-party software it redistributes.

Usage: python collect_licenses.py <out_dir>
"""
import re
import shutil
import sys
from importlib.metadata import distributions
from pathlib import Path

LICENSE_NAME = re.compile(r"^(LICEN[CS]E|COPYING|NOTICE|AUTHORS|COPYRIGHT)", re.I)

out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
rows, missing = [], []

for dist in sorted(distributions(), key=lambda d: d.metadata["Name"].lower()):
    name, version = dist.metadata["Name"], dist.version
    meta = dist.metadata
    declared = meta.get("License-Expression") or ""
    if not declared:
        lic = (meta.get("License") or "").strip()
        declared = lic.splitlines()[0][:80] if lic else ""
    if not declared or declared == "UNKNOWN":
        cls = [c.split("::")[-1].strip() for c in (meta.get_all("Classifier") or []) if c.startswith("License ::")]
        declared = "; ".join(cls) or "see license file"

    dest = out / f"{name}-{version}"
    copied = 0
    for f in dist.files or []:
        p = Path(str(f))
        if "licenses" in p.parts or LICENSE_NAME.match(p.name):
            src = Path(dist.locate_file(f))
            if src.is_file():
                dest.mkdir(exist_ok=True)
                shutil.copy(src, dest / "__".join(p.parts[-2:]))
                copied += 1
    if not copied:
        missing.append(name)
    rows.append(f"{name}\t{version}\t{declared}\t{copied}")

(out / "SUMMARY.tsv").write_text("name\tversion\tdeclared_license\tlicense_files\n" + "\n".join(rows) + "\n")
print(f"{len(rows)} distributions, {len(rows) - len(missing)} with license files -> {out}")
if missing:
    print("no license file shipped in the wheel (see declared license / upstream):", ", ".join(missing))
