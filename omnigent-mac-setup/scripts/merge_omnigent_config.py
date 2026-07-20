#!/usr/bin/env python3
"""Merge Omnigent ACP agents and gateway snippet into ~/.omnigent/config.yaml."""
from __future__ import annotations

import sys
from pathlib import Path


def load_yaml(path: Path) -> dict:
    try:
        import yaml  # type: ignore
    except ImportError:
        yaml = None

    text = path.read_text(encoding="utf-8")
    if yaml is not None:
        data = yaml.safe_load(text)
        return data if isinstance(data, dict) else {}

    # Minimal fallback without PyYAML
    return parse_snippet(text)


def parse_snippet(text: str) -> dict:
    """Parse our simple snippet format without external deps."""
    result: dict = {"acp": {"agents": []}, "providers": {}}
    lines = text.splitlines()
    i = 0
    while i < len(lines):
        line = lines[i].strip()
        if line.startswith("- name:"):
            agent: dict = {"name": line.split(":", 1)[1].strip()}
            i += 1
            while i < len(lines):
                inner = lines[i].strip()
                if inner.startswith("- name:") or inner.startswith("providers:"):
                    break
                if inner.startswith("command:"):
                    agent["command"] = inner.split(":", 1)[1].strip()
                elif inner.startswith("model:"):
                    agent["model"] = inner.split(":", 1)[1].strip()
                i += 1
            result["acp"]["agents"].append(agent)
            continue
        i += 1
    return result


def dump_yaml(data: dict) -> str:
    try:
        import yaml  # type: ignore

        return yaml.dump(data, allow_unicode=True, default_flow_style=False, sort_keys=False)
    except ImportError:
        return dump_simple(data)


def dump_simple(data: dict) -> str:
    lines = ["# Omnigent config — managed by omnigent-mac-setup/setup.sh", ""]
    agents = data.get("acp", {}).get("agents", [])
    if agents:
        lines.append("acp:")
        lines.append("  agents:")
        for agent in agents:
            lines.append(f"    - name: {agent['name']}")
            lines.append(f"      command: {agent['command']}")
            if agent.get("model"):
                lines.append(f"      model: {agent['model']}")
        lines.append("")
    return "\n".join(lines)


def merge_agents(existing: dict, snippet: dict) -> dict:
    out = dict(existing)
    snippet_acp = snippet.get("acp", {})
    snippet_agents = snippet_acp.get("agents", [])
    if not snippet_agents:
        return out

    acp = dict(out.get("acp", {}))
    existing_agents = list(acp.get("agents", []))
    by_name = {a.get("name"): a for a in existing_agents if a.get("name")}

    for agent in snippet_agents:
        name = agent.get("name")
        if not name:
            continue
        by_name[name] = agent

    acp["agents"] = list(by_name.values())
    out["acp"] = acp
    return out


def main() -> int:
    if len(sys.argv) != 3:
        print("Usage: merge_omnigent_config.py <snippet.yaml> <target-config.yaml>", file=sys.stderr)
        return 1

    snippet_path = Path(sys.argv[1])
    target_path = Path(sys.argv[2])

    snippet = load_yaml(snippet_path)
    existing: dict = {}
    if target_path.exists():
        existing = load_yaml(target_path)

    merged = merge_agents(existing, snippet)
    target_path.parent.mkdir(parents=True, exist_ok=True)
    target_path.write_text(dump_yaml(merged), encoding="utf-8")
    print(f"Merged {len(merged.get('acp', {}).get('agents', []))} ACP agent(s) into {target_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
