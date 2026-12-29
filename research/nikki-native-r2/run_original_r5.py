#!/usr/bin/env python3
"""Prepare a private original Unity project and launch an activated editor.
No license installation, activation bypass, public asset upload, or gameplay rewrite.
"""
import argparse, hashlib, json, os, pathlib, subprocess, sys

REF = "247db1578231331165f0f665706197790efb86e3"
URL = "https://github.com/spawn66336/NikkiUp2U_U3DDemo.git"
p = argparse.ArgumentParser()
p.add_argument("--repo", type=pathlib.Path, required=True)
p.add_argument("--unity", type=pathlib.Path, required=True)
p.add_argument("--evidence", type=pathlib.Path, required=True)
p.add_argument("--mode", choices=["import", "play"], default="play")
p.add_argument("--allow-migration-probe", action="store_true",
               help="Use only on a separate disposable checkout with a newer activated editor.")
a = p.parse_args()
if not a.unity.is_file():
    sys.exit("BLOCKED: activated Unity executable not available.")
repo = a.repo.resolve()
ev = a.evidence.resolve()
project = repo / "trunk"
if ev == repo or repo in ev.parents:
    sys.exit("Evidence must be outside the upstream checkout.")
if not repo.exists():
    repo.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["git", "init", str(repo)], check=True)
    subprocess.run(["git", "-C", str(repo), "fetch", "--depth=1", URL, REF], check=True)
    subprocess.run(["git", "-C", str(repo), "checkout", "--detach", "FETCH_HEAD"], check=True)
ref = subprocess.check_output(["git", "-C", str(repo), "rev-parse", "HEAD"], text=True).strip()
if ref != REF: sys.exit("Wrong source checkpoint.")
if subprocess.check_output(["git", "-C", str(repo), "status", "--porcelain", "--untracked-files=no"]).strip():
    sys.exit("Use a clean private clone; do not reuse a partially migrated project.")
if not (project/"Assets/Scene/MainEntry.unity").is_file():
    sys.exit("Missing original entry scene.")
ev.mkdir(parents=True, exist_ok=True)
# Unity 4's project has no ProjectVersion.txt; preserve it rather than falsify a version.
# Preserve old Android/Editor code. Patch desktop storage only on this private clone.
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from restore_original_r3 import patch_desktop
patch = patch_desktop(repo)
tool = project / "Assets/Editor/NikkiR5Evidence.cs"
if tool.exists(): sys.exit("Existing evidence helper would be overwritten.")
tool.parent.mkdir(parents=True, exist_ok=True)
tool.write_bytes(pathlib.Path(__file__).with_name("NikkiR5Evidence.cs").read_bytes())
env = os.environ.copy()
env["NIKKI_R5_EVIDENCE"] = str(ev)
env["NIKKI_R5_ALLOW_MIGRATION"] = "1" if a.allow_migration_probe else "0"
log = ev / ("import.log" if a.mode=="import" else "editor.log")
cmd = [str(a.unity.resolve()), "-projectPath", str(project), "-logFile", str(log)]
if a.mode == "import":
    cmd += ["-batchmode", "-quit", "-executeMethod", "NikkiR5Evidence.ImportProbe"]
receipt = {"source": REF, "mode": a.mode, "patch": patch,
           "editor_exit": None, "play_mode_accepted": False,
           "migration_probe_allowed": a.allow_migration_probe}
(ev/"launch-receipt.json").write_text(json.dumps(receipt,indent=2))
proc = subprocess.run(cmd, env=env)
receipt["editor_exit"] = proc.returncode
(ev/"launch-receipt.json").write_text(json.dumps(receipt,indent=2))
print("Editor exit:",proc.returncode, "private evidence:",ev)
if proc.returncode: sys.exit(proc.returncode)
if a.mode=="import" and not (ev/"import-receipt.txt").exists():
    sys.exit("BLOCKED: no editor import receipt; inspect private editor log.")
