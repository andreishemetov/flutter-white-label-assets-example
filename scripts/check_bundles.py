"""Inspect the actual release web outputs for brand-only image ownership."""
from collections import defaultdict
import json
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
    all_svgs = sorted(bundle.parent.rglob("*.svg"))
    assert all_svgs == own, f"Unexpected images from another application in {brand}"
    for path in files:
        target = bundle / f"brand_{brand}" / "assets" / path.relative_to(source)
        assert path.read_bytes() == target.read_bytes(), f"Changed bundled file: {target}"
    print(f"{brand}: 6 own SVGs, 0 ui_kit images, 0 other-brand files, 0 exact duplicates")
assert not list((ROOT / "packages" / "ui_kit").glob("assets/**/*")), "UI kit still owns assets"
print("Hashes detect byte-identical copies, not visually similar artwork.")

# The unbranded application owns all its files and has no brand dependency.
source = ROOT / "apps" / "ui_kit_demo" / "assets"
files = sorted(source.rglob("*.svg"))
assert len(files) == 3, "Expected three standalone application images"
bundle = ROOT / "apps" / "ui_kit_demo" / "build" / "web" / "assets"
own = sorted((bundle / "assets").rglob("*.svg"))
assert len(own) == 3, "Build ui_kit_demo before checking its bundle"
assert sorted(bundle.rglob("*.svg")) == own, "Standalone app contains unexpected package images"
for path in files:
    assert path.read_bytes() == (bundle / "assets" / path.relative_to(source)).read_bytes()
assert not any((bundle / "packages" / f"brand_{brand}").exists() for brand in ["aurora", "ember"])
assert len({sha256(path.read_bytes()).hexdigest() for path in files}) == 3
print("ui_kit_demo: 3 application-owned SVGs, 0 brand images, 0 ui_kit images")

# A shared workspace resolution contains every member. Traverse runtime edges only.
graph = json.loads((ROOT / ".dart_tool" / "package_graph.json").read_text())
nodes = {package["name"]: package for package in graph["packages"]}
assert set(nodes["ui_kit_demo"]["dependencies"]) == {"flutter", "ui_kit"}
visited, pending = set(), ["ui_kit_demo"]
while pending:
    name = pending.pop()
    if name not in visited:
        visited.add(name)
        pending.extend(nodes[name]["dependencies"])
workspace_runtime = visited.intersection(graph["roots"])
assert workspace_runtime == {"ui_kit_demo", "ui_kit"}, workspace_runtime
print("ui_kit_demo runtime workspace dependencies: ui_kit only")

# Authentication can run without the branded composition or unrelated features.
source = ROOT / "apps" / "auth_demo" / "assets"
files = sorted(source.rglob("*.svg"))
assert len(files) == 3, "Expected two auth illustrations and an application-owned avatar"
bundle = ROOT / "apps" / "auth_demo" / "build" / "web" / "assets"
own = sorted((bundle / "assets").rglob("*.svg"))
assert len(own) == 3, "Build auth_demo before checking its bundle"
assert sorted(bundle.rglob("*.svg")) == own, "Auth demo contains unexpected package images"
for path in files:
    assert path.read_bytes() == (bundle / "assets" / path.relative_to(source)).read_bytes()
assert not any((bundle / "packages" / f"brand_{brand}").exists() for brand in ["aurora", "ember"])
assert len({sha256(path.read_bytes()).hexdigest() for path in files}) == 3
visited, pending = set(), ["auth_demo"]
while pending:
    name = pending.pop()
    if name not in visited:
        visited.add(name)
        pending.extend(nodes[name]["dependencies"])
workspace_runtime = visited.intersection(graph["roots"])
assert workspace_runtime == {"auth_demo", "feature_auth", "ui_kit", "demo_domain"}, workspace_runtime
print("auth_demo: 3 application-owned SVGs, 0 brand images")
print("auth_demo runtime workspace dependencies: feature_auth, ui_kit, demo_domain only")

for brand in ["aurora", "ember"]:
    visited, pending = set(), [f"{brand}_app"]
    while pending:
        name = pending.pop()
        if name not in visited:
            visited.add(name)
            pending.extend(nodes[name]["dependencies"])
    expected = {f"{brand}_app", f"brand_{brand}", "ui_kit", "demo_domain",
                "feature_auth", "feature_profile", "feature_settings"}
    assert visited.intersection(graph["roots"]) == expected
    print(f"{brand}: application-local composition; only its own brand and selected feature packages")
