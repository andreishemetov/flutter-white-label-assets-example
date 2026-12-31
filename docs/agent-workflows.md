# Coding agents and asset workflows

All project instructions and workflows are in English. They are repository-local
Markdown instructions, not an installed watcher or automatic interface generator.
Open this repository as the working folder; reload a session if its skill list
is cached. If commands are unavailable, ask the agent to read the explicit path.

## Entry points

| Tool | Project guide | Skill entry points |
| --- | --- | --- |
| Codex | `AGENTS.md` | `.agents/skills/<name>/SKILL.md` |
| Claude Code | `CLAUDE.md` imports `AGENTS.md` | `.claude/skills/<name>/SKILL.md` |
| Cursor | `AGENTS.md` + `.cursor/rules/white-label-assets.mdc` | `.cursor/skills/<name>/SKILL.md` |

The complete workflows live in `.agents/skills`; Claude/Cursor entries carry the
same discovery metadata and route there without filesystem symlinks. Change the
canonical body once, and synchronize metadata when a name/description changes.

## Features work without brands

Each feature can be hosted on its own. Supply the asset providers listed in
[the host-requirements table](../AGENTS.md#host-requirements), plus the normal
repository/session/callbacks. Every app owns its own Provider wiring, navigation,
and session state; there is no shared application-composition package.

`auth_demo` is the runnable Auth example: it provides AuthAssets and UiKitAsstes
for its success-page avatar. Profile/Settings also need UiKitAsstes because their
pages use AvatarWidget; their mock repository must already be signed in. Dedicated
standalone Profile/Settings apps have not been added or separately tested.

## Define a contract

```text
$define-feature-assets feature=feature_auth
```

Use `/define-feature-assets` in Claude/Cursor, selecting it from their command
menu where available. The agent reuses AuthAssets, its required factory and private
value implementation, and updates only the appropriate host integration. Contracts
are hand-maintained Dart source; FlutterGen generates file accessors only.

## Explicitly create a brand

```text
/create-brand-assets app=apps/aurora_app brand=solar output=packages/brands/brand_solar
Create and wire Solar using the current host mappings as the starting point.
```

For Codex, use `$create-brand-assets`. The `output` parameter makes the destination
explicit. The workflow discovers the actual host's contracts and runtime graph,
configures FlutterGen, checks exact duplicates, and preserves other apps' artwork.
It must not force all features into a host that uses only authentication. Creating
another app is separate scope. Using a standalone feature does not require this skill.

## Add or bind an asset

Contract only, with no file transfer:

```text
/add-brand-asset feature=feature_settings name=securityIllustration
```

Bind supplied artwork to a brand:

```text
/add-brand-asset feature=feature_settings source=/tmp/security.svg name=securityIllustration brand=aurora
```

Bind a role to files in a standalone application:

```text
/add-brand-asset feature=common source=/tmp/avatar.svg name=avatar app=apps/auth_demo
```

For Codex, use `$add-brand-asset`. Use `brand` or `app` as the physical owner;
with neither, files stay untouched. An existing role needs a binding update, not
another getter. New roles require the getter, required constructors, concrete
field, relevant asset-loading tests, and each affected host mapping. If only one mapping
was requested, report other incomplete consumers instead of inventing images.

Brand references retain the generated package name. App-local references omit
`AssetRef.package`. Reuse exact-content files without copying; hash comparisons
do not detect perceptually similar artwork. The checker covers the two brands
and both standalone demos and must be extended when ownership/inventory grows.

## Maintaining instructions

Edit `AGENTS.md` for project-wide decisions and canonical SKILL.md files for task
workflows. Keep Claude/Cursor routing and metadata aligned. Instruction files do
not authorize commits, pushes, article publication, or a visibility/license change.

Tool documentation:

- [Codex skills](https://developers.openai.com/codex/skills/)
- [Claude Code skills](https://code.claude.com/docs/en/skills)
- [Claude project instructions](https://code.claude.com/docs/en/memory)
- [Cursor skills](https://cursor.com/docs/context/skills)
