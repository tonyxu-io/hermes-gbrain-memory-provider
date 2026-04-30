# Hermes GBrain Memory Provider

Standalone Hermes Agent memory-provider plugin backed by the local `gbrain` CLI.

This gives Hermes four durable-knowledge tools:

- `gbrain_search` — keyword search over GBrain pages.
- `gbrain_query` — semantic/hybrid query over GBrain.
- `gbrain_get` — read a page by slug.
- `gbrain_remember` — persist a markdown note/artifact into GBrain.

## Requirements

- Hermes Agent with user-installed memory-provider plugin support.
- A working `gbrain` CLI on `PATH`.
- No extra API key is required by this plugin.

## Install

```bash
hermes plugins install tonyxu-io/hermes-gbrain-memory-provider --no-enable
hermes config set memory.provider gbrain
hermes memory setup
hermes gateway restart   # if using Telegram/Discord/etc.
```

Why `--no-enable`: memory providers are selected through `memory.provider`; they are not regular multi-enable tool plugins.

## Configuration

`hermes memory setup` can write the plugin config, or edit `$HERMES_HOME/config.yaml` directly:

```yaml
memory:
  provider: gbrain

plugins:
  gbrain:
    brain_slug_prefix: agents/hermes/memory
    auto_sync_turns: "false"
    capture_on_pre_compress: "false"
    max_results: "5"
```

Defaults are conservative:

- `auto_sync_turns` is off to avoid storing routine chat noise.
- `capture_on_pre_compress` is off because pre-compression context may contain sensitive information.
- explicit Hermes `memory` writes are mirrored into GBrain through `on_memory_write`.

## Layout

This repository is intentionally installable as a Hermes user plugin:

```text
hermes-gbrain-memory-provider/
├── __init__.py      # GBrainMemoryProvider + register(ctx)
├── plugin.yaml      # Hermes plugin manifest
├── tests/           # pytest tests, copied from the upstream PR work
└── README.md
```

Hermes installs it into `$HERMES_HOME/plugins/gbrain/`, where the memory-provider discovery path can find it.

## Safety notes

- Calls `gbrain` with list argv only; no shell interpolation.
- Validates slugs before `gbrain get`/`put` to block path traversal and option injection.
- Uses `yaml.safe_dump` for frontmatter to avoid metadata injection from page content.
- Redacts likely secrets from CLI error messages before returning tool errors.
- Skips automatic capture for secret-like content.
- Clears/guards prefetch state across session switches.

## Development

The tests expect a Hermes Agent checkout on `PYTHONPATH` because the plugin implements Hermes' `agent.memory_provider.MemoryProvider` interface.

```bash
export HERMES_AGENT_REPO=/path/to/hermes-agent
PYTHONPATH="$HERMES_AGENT_REPO:$PWD" python -m pytest tests -q
python -m compileall __init__.py tests
```

A convenience script is included:

```bash
./scripts/test.sh /path/to/hermes-agent
```

## Status

Extracted from the closed upstream Hermes Agent PR:
https://github.com/NousResearch/hermes-agent/pull/17995
