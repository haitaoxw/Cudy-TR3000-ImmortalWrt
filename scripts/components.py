#!/usr/bin/env python3
"""Select upstream V2 components once, then build only from that selection."""
import json
import re
import subprocess
import sys
from pathlib import Path

DAE = "daeuniverse/dae"
TOOLS = "amnezia-vpn/amneziawg-tools"
MODULE = "amnezia-vpn/amneziawg-linux-kernel-module"
AWG_TAG = r"v[0-9]+\.[0-9]+\.[0-9]{8}(?:-[0-9]+)?"


def api(path):
    return json.loads(subprocess.check_output(["gh", "api", "repos/" + path]))


def release(repo, pattern):
    data = api(repo + "/releases/latest")
    if data["draft"] or data["prerelease"] or not re.fullmatch(pattern, data["tag_name"]):
        raise ValueError(f"{repo}: expected a stable release")
    return data


def module_tag(tags):
    # The module has tags only. A numeric suffix is a packaging revision.
    candidates = [t for t in tags if re.fullmatch(AWG_TAG, t["name"])]
    return max(candidates, key=lambda t: tuple(map(int, re.split(r"[.-]", t["name"][1:]))))


def resolve():
    dae = release(DAE, r"v[0-9]+\.[0-9]+\.[0-9]+")
    asset, = [a for a in dae["assets"] if a["name"] == "dae-linux-arm64.zip"]
    if not re.fullmatch(r"sha256:[0-9a-f]{64}", asset.get("digest") or ""):
        raise ValueError("DAE release lacks an ARM64 SHA256 digest")
    tools = release(TOOLS, AWG_TAG)["tag_name"]
    module = module_tag(api(MODULE + "/tags?per_page=100"))
    return {
        "dae": {"tag": dae["tag_name"], "sha256": asset["digest"].split(":")[1]},
        "amneziawg-tools": {"tag": tools, "commit": api(TOOLS + "/commits/" + tools)["sha"]},
        "kmod-amneziawg": {"tag": module["name"], "commit": module["commit"]["sha"]},
    }


def recipes(versions):
    for name in ("dae", "amneziawg-tools", "kmod-amneziawg"):
        item = versions[name]
        dae = name == "dae"
        tag = item["tag"]
        if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+" if dae else AWG_TAG, tag):
            raise ValueError(f"Invalid version for {name}")
        digest = item["sha256" if dae else "commit"]
        if not re.fullmatch(r"[0-9a-f]{64}" if dae else r"[0-9a-f]{40}", digest):
            raise ValueError(f"Invalid digest for {name}")
        path = Path("overrides/dae/Makefile" if dae else f"package/amneziawg/{name}/Makefile")
        values = {"PKG_VERSION": tag[1:].replace("-", "."),
                  "PKG_HASH" if dae else "PKG_SOURCE_VERSION": digest}
        yield path, values


def apply(versions):
    for path, values in recipes(versions):
        text = path.read_text()
        for key, value in values.items():
            text, count = re.subn(f"^{key}:=.*$", f"{key}:={value}", text, flags=re.M)
            if count != 1:
                raise ValueError(f"Expected one {key} in {path}")
        path.write_text(text)


if __name__ == "__main__":
    if sys.argv[1:] == ["resolve"]:
        versions = resolve()
        list(recipes(versions))  # Validate even during a read-only check.
        print(json.dumps(versions, sort_keys=True, indent=2))
    elif sys.argv[1:] == ["apply"]:
        apply(json.loads(Path("components.lock").read_text()))
    else:
        sys.exit("usage: components.py resolve|apply")
