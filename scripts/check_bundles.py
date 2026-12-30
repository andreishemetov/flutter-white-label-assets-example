"""Verify actual web output, not merely the declared dependency graph."""
from collections import defaultdict
from hashlib import sha256
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
for brand, other in [("aurora", "ember"), ("ember", "aurora")]:
    source = ROOT / "packages" / "brands" / f"brand_{brand}" / "assets"
    groups = defaultdict(list)
    files = sorted(source.rglob("*.svg"))
    assert len(files) == 6, f"Expected six original SVG files for {brand}"
    for path in files:
        groups[sha256(path.read_bytes()).hexdigest()].append(path)
    duplicates = [paths for paths in groups.values() if len(paths) > 1]
    assert not duplicates, f"Exact-content duplicate files: {duplicates}"
    bundle = ROOT / "apps" / f"{brand}_app" / "build" / "web" / "assets" / "packages"
    assert bundle.exists(), "Run make build-web first"
    own = sorted((bundle / f"brand_{brand}" / "assets").rglob("*.svg"))
    assert len(own) == 6, f"Expected six {brand} assets, found {len(own)}"
    assert not (bundle / f"brand_{other}").exists(), f"Other brand leaked into {brand}"
    for path in files:
        target = bundle / f"brand_{brand}" / "assets" / path.relative_to(source)
        assert path.read_bytes() == target.read_bytes(), f"Changed bundled file: {target}"
    print(f"{brand}: 6 own SVG files, 0 other-brand files, 0 exact-content duplicates")
print("Note: hashes detect byte-identical copies, not visually similar artwork.")
