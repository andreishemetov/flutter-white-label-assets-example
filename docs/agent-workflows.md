# Agent instructions and white-label asset skills

All instructions are in English. These are repository-local Markdown workflows;
they do not install software or create an automatic watcher/code generator.
Open this repository as the working folder so the agent can discover them.

## Entry points

| Tool | Project guide | Skill entry points |
| --- | --- | --- |
| Codex | `AGENTS.md` | `.agents/skills/<name>/SKILL.md` |
| Claude Code | `CLAUDE.md` imports `AGENTS.md` | `.claude/skills/<name>/SKILL.md` |
| Cursor | `AGENTS.md` + `.cursor/rules/white-label-assets.mdc` | `.cursor/skills/<name>/SKILL.md` |

The full workflows live only in `.agents/skills`. Claude and Cursor entry points
contain discovery metadata and a link to the matching canonical workflow. This
keeps the task instructions consistent without depending on filesystem symlinks.
After adding these files, reload the project/session if a tool has cached its
skill list. If your client does not expose a command, ask it to read the skill's
repository-relative path explicitly.

## Define a feature contract

Codex:

```text
$define-feature-assets feature=feature_auth
```

Claude Code / Cursor (select the skill from the slash command menu):

```text
/define-feature-assets feature=feature_auth
```

The agent inspects the actual package and semantic asset usage. Existing
`AuthAssets` is reused. A full migration updates its app wiring and brand adapters;
this is source editing by the agent, not FlutterGen generating an interface.

## Create a brand package

```text
/create-brand-assets app=apps/aurora_app brand=solar output=packages/brands/brand_solar
Create and wire the brand using the current app's mappings as the starting point.
```

For Codex, use `$create-brand-assets` with the same arguments. `output` makes the
package destination explicit. The workflow follows the app's runtime dependencies
and composition, configures FlutterGen, deduplicates identical source bytes, and
implements its contracts. Creating a third application is separate scope; include
that instruction if you want one. Source art from existing brands is preserved
where those brands still use it.

## Add an asset

Contract only:

```text
/add-brand-asset feature=feature_settings name=securityIllustration
```

Bind supplied artwork to a brand:

```text
/add-brand-asset feature=feature_settings source=/tmp/security.svg name=securityIllustration brand=aurora
```

For Codex, use `$add-brand-asset`. Use `feature=common` for a role in
`UiKitAsstes`. With no brand, no file is copied. A new role requires its getter,
required constructor argument, and inventory entry. Each brand must supply a
reference before the apps compile. A single-brand mapping does not silently
populate other brands; supply both Aurora and Ember mappings for an end-to-end
compiling change.

Deduplication means reusing an existing physical file for matching bytes. The
current checker does not compare visually similar artwork, and it checks only
SVGs for the two original brands. Workflows describe how to extend its inventory
and scope when the example grows.

## Explicit package integration

The application supplies every image through a brand package. `ui_kit` and feature
packages contain contracts and widgets, not image files or implicit defaults.
`AvatarWidget` requires its `asset` argument, and all contract constructors require
their references. Add a new required role to the interface, constructor, concrete
implementation, inventory, and each brand mapping together.

## Maintaining these instructions

Edit `AGENTS.md` for project-wide decisions. Edit the canonical skill for its
workflow. If its name/description changes, keep the two tool entry points aligned.
Adding instructions does not grant permission to commit, push, or publish.

Provider documentation for discovery and project instructions:

- [Codex skills](https://developers.openai.com/codex/skills/)
- [Claude Code skills](https://code.claude.com/docs/en/skills)
- [Claude Code project instructions](https://code.claude.com/docs/en/memory)
- [Cursor skills](https://cursor.com/docs/context/skills)
