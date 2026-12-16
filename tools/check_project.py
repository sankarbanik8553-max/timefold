#!/usr/bin/env python3
"""Static integrity checks for the TIMEFOLD Rojo project.

Run from the repo root:  python3 tools/check_project.py

Checks (no Roblox engine needed):
  * every require(...) of a Shared / script.Parent / Services / UI path points
    at a file that exists in the Rojo tree
  * every Constants.Remotes.X / R.X used in code is defined in Constants
  * every DialogueId / dialogue sequence id referenced exists in DialogueConfig
  * every HintId used in level builders exists in HintConfig
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src")
problems = []


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def module_exists(folder, name):
    return any(
        os.path.exists(os.path.join(folder, name + ext))
        for ext in (".luau", ".lua", ".server.luau", ".client.luau")
    ) or os.path.isdir(os.path.join(folder, name))


def resolve(base_dir, parts, path):
    folder = base_dir
    for i, part in enumerate(parts):
        if i == len(parts) - 1:
            if not module_exists(folder, part):
                problems.append(f"{path}: cannot resolve require -> {'/'.join(parts)}")
            return
        folder = os.path.join(folder, part)
        if not os.path.isdir(folder):
            problems.append(f"{path}: missing folder {folder} for require")
            return


luau_files = []
for dirpath, _, files in os.walk(SRC):
    for f in files:
        if f.endswith(".luau"):
            luau_files.append(os.path.join(dirpath, f))

constants = read(os.path.join(SRC, "shared", "Constants.luau"))
remote_block = constants.split("Constants.Remotes = table.freeze({")[1].split("})")[0]
remotes = set(re.findall(r"^\s*(\w+)\s*=", remote_block, re.M))
dialogue_ids = set(re.findall(r'^\t(\w+) = \{', read(os.path.join(SRC, "shared", "Config", "DialogueConfig.luau")), re.M))
hint_ids = set(re.findall(r"^\t\t(\w+) = \"", read(os.path.join(SRC, "shared", "Config", "HintConfig.luau")), re.M))

for path in luau_files:
    text = read(path)
    here = os.path.dirname(path)
    rel = os.path.relpath(path, ROOT)
    # The module's own "script" is the file; script.Parent is its folder.
    for m in re.finditer(r"require\((Shared(?:\.\w+)+)\)", text):
        resolve(os.path.join(SRC, "shared"), m.group(1).split(".")[1:], rel)
    for m in re.finditer(r"require\(script\.Parent((?:\.Parent)*)((?:\.\w+)+)\)", text):
        ups = m.group(1).count(".Parent")
        base = here
        if os.path.basename(path).endswith((".server.luau", ".client.luau")) or True:
            for _ in range(ups):
                base = os.path.dirname(base)
        resolve(base, m.group(2).split(".")[1:], rel)
    for alias, folder in (("Services", os.path.join(SRC, "server", "Services")), ("UI", os.path.join(SRC, "client", "UI"))):
        for m in re.finditer(r"require\(" + alias + r"\.(\w+)\)", text):
            resolve(folder, [m.group(1)], rel)
    for m in re.finditer(r"(?:Constants\.Remotes|\bR)\.(\w+)", text):
        if m.group(1) not in remotes:
            problems.append(f"{rel}: unknown remote {m.group(1)}")
    for m in re.finditer(r'(?:DialogueId = |kit:Inscription\(parent, "\w+", [\d.]+, )"(\w+)"', text):
        if m.group(1) not in dialogue_ids:
            problems.append(f"{rel}: unknown dialogue {m.group(1)}")
    for m in re.finditer(r'PlayDialogue, player, "(\w+)"', text):
        if m.group(1) not in dialogue_ids:
            problems.append(f"{rel}: unknown dialogue {m.group(1)}")
    for m in re.finditer(r'(?:SolvedDialogue|WrongDialogue) = "(\w+)"', text):
        if m.group(1) not in dialogue_ids:
            problems.append(f"{rel}: unknown dialogue {m.group(1)}")
    for m in re.finditer(r'(?:hintZone\(parent|kit:HintZone\(parent), "(\w+)"', text):
        if m.group(1) not in hint_ids:
            problems.append(f"{rel}: unknown hint {m.group(1)}")

print(f"checked {len(luau_files)} files, {len(remotes)} remotes, {len(dialogue_ids)} dialogues, {len(hint_ids)} hints")
if problems:
    print("\n".join(problems))
    sys.exit(1)
print("OK")
