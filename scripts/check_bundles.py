"""Inspect the actual release web outputs for brand-only image ownership."""
from collections import defaultdict
from hashlib import sha256
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
for brand, other in [("aurora", "ember"), ("ember", "aurora")]:
    source = ROOT / "packages" / "brands" / f"brand_{brand}" / "assets"
    files = sorted(source.rglob("*.svg"))
    assert len(files) == 6, f"Unexpected source inventory for {brand}: {len(files)}"
    groups = defaultdict(list)
    for path in files:
        groups[sha256(path.read_bytes()).hexdigest()].append(path)
    assert not any(len(paths) > 1 for paths in groups.values()), f"Duplicate content in {brand}"
    bundle = ROOT / "apps" / f"{brand}_app" / "build" / "web" / "assets" / "packages"
    own = sorted((bundle / f"brand_{brand}" / "assets").rglob("*.svg"))
    assert len(own) == 6, f"Expected six {brand} SVGs, found {len(own)}; rebuild the app"
    assert not (bundle / f"brand_{other}").exists(), f"Other brand leaked into {brand}"
    assert not list((bundle / "ui_kit").rglob("*.svg")), "Unexpected UI kit images"
    for path in files:
        target = bundle / f"brand_{brand}" / "assets" / path.relative_to(source)
        assert path.read_bytes() == target.read_bytes(), f"Changed bundled file: {target}"
    print(f"{brand}: 6 own SVGs, 0 ui_kit images, 0 other-brand files, 0 exact duplicates")
assert not list((ROOT / "packages" / "ui_kit").glob("assets/**/*")), "UI kit still owns assets"
print("Hashes detect byte-identical copies, not visually similar artwork.")
