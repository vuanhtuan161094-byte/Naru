#!/usr/bin/env python3
"""R3 pinned source restoration. Private local workspace only; no asset publishing."""
import argparse, collections, hashlib, json, pathlib, re, struct, subprocess, xml.etree.ElementTree as ET

REF = "247db1578231331165f0f665706197790efb86e3"
URL = "https://github.com/spawn66336/NikkiUp2U_U3DDemo.git"
EXPECTED = {"files": 6717, "bytes": 305623702, "bundles": 1741, "png": 1492, "unique_git_blobs": 6679}
SCENES = ["MainEntry", "EntranceAnim", "Login", "Map", "CoreGame"]

def git(repo, *args):
    return subprocess.check_output(["git", "-C", str(repo), *args])

def sha_blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()

def bundle_header(data):
    end = data.find(b"\0")
    if end < 0 or end + 5 >= len(data):
        return "unknown", "unknown"
    signature = data[:end].decode("ascii", "replace")
    version = "unknown"
    if signature in ("UnityRaw", "UnityWeb", "UnityFS"):
        fields = data[end + 5:128].split(b"\0")
        if len(fields) > 1:
            version = fields[1].decode("ascii", "replace")
    return signature, version

def audit(repo):
    head = git(repo, "rev-parse", "HEAD").decode().strip()
    if head != REF:
        raise RuntimeError("Wrong source checkpoint: " + head)
    if git(repo, "status", "--porcelain", "--untracked-files=no").strip():
        raise RuntimeError("Source checkout is modified. Audit a clean pinned checkout.")
    counters = collections.Counter()
    signatures = collections.Counter()
    versions = collections.Counter()
    hashes = set()
    bundle_ids = set()
    missing = []
    mismatched = []
    for entry in git(repo, "ls-files", "-s", "-z").split(b"\0"):
        if not entry:
            continue
        meta, name = entry.split(b"\t", 1)
        mode, oid, stage = meta.decode().split()
        name = name.decode("utf-8")
        path = repo / name
        counters["files"] += 1
        if not path.is_file():
            missing.append(name)
            continue
        data = path.read_bytes()
        counters["bytes"] += len(data)
        hashes.add(oid)
        if sha_blob(data) != oid:
            mismatched.append(name)
        if path.suffix.lower() == ".png":
            counters["png"] += 1
        if path.suffix.lower() == ".assetbundle":
            counters["bundles"] += 1
            signature, version = bundle_header(data)
            signatures[signature] += 1
            versions[version] += 1
            bundle_ids.add(path.stem)
    counters["unique_git_blobs"] = len(hashes)
    project = repo / "trunk"
    settings = (project / "ProjectSettings/EditorBuildSettings.asset").read_text(encoding="utf-8-sig")
    enabled = re.findall(r"enabled:\s*1\s*\n\s*path:\s*Assets/Scene/([^\r\n]+)\.unity", settings)
    scene_files = {name: (project / "Assets/Scene" / (name + ".unity")).is_file() for name in enabled}
    config = project / "StreamingAssets/Config/Server"
    maps = ET.parse(config / "areamap.xml").getroot().findall("Map")
    levels = [level for m in maps for level in m.findall("Level")]
    items = ET.parse(config / "gameItemData.xml").getroot().findall("GameItemDataBaseBean")
    ids = [item.get("ItemId") for item in items]
    missing_bundles = sorted(set(ids) - bundle_ids)
    fake = project / "Assets/Scripts/Server/FakeServer.cs"
    ranking = project / "Assets/Scripts/Server/manager/RankingSystemManager.cs"
    dress = project / "Assets/Scripts/UI/Actor/DressSet.cs"
    core = {"fake_server": fake.is_file(), "ranking": ranking.is_file(), "dress": dress.is_file()}
    ok = (dict(counters) == EXPECTED and not missing and not mismatched
          and enabled == SCENES and all(scene_files.values())
          and len(maps) == 2 and len(levels) == 10 and len(items) == 93
          and all(core.values()))
    return {"source_commit": head, "counts": dict(counters), "expected": EXPECTED,
            "missing": missing, "hash_mismatches": mismatched,
            "bundle_signatures": dict(signatures), "bundle_editor_versions": dict(versions),
            "enabled_scenes": enabled, "scene_files": scene_files, "map_count": len(maps),
            "level_count": len(levels), "metadata_items": len(items),
            "metadata_without_bundle": missing_bundles, "core_scripts": core,
            "source_integrity_pass": ok, "unity_runtime_test": "NOT_RUN", "web_migration": "HOLD"}

def patch_desktop(repo):
    # Apply only after integrity audit. Do not change Android or editor behavior.
    file = repo / "trunk/Assets/Scripts/GlobalObjects/GameUtil.cs"
    original = file.read_bytes()
    if sha_blob(original) != "b056bbaf37bbd008fd76d603adc240f2c53e2890":
        raise RuntimeError("GameUtil source changed; no patch applied.")
    text = original.decode("utf-8-sig")
    newline = "\r\n" if "\r\n" in text else "\n"
    text = text.replace("\r\n", "\n")
    old = "        return string.Empty; \n    }"
    if text.count(old) != 1:
        raise RuntimeError("Desktop path patch target not unique.")
    text = text.replace(old, '        return Application.streamingAssetsPath.TrimEnd(\'/\', \'\\\\\') + "/";\n    }', 1)
    old_url = '        return "file://" + GetStorageBasePath();'
    new_url = ('        if (Application.isEditor || Application.platform == RuntimePlatform.Android)\n'
               '            return "file://" + GetStorageBasePath();\n'
               '        return new System.Uri(System.IO.Path.GetFullPath(GetStorageBasePath())).AbsoluteUri;')
    if text.count(old_url) != 1:
        raise RuntimeError("Desktop URL patch target not unique.")
    text = text.replace(old_url, new_url, 1)
    data = text.replace("\n", newline).encode("utf-8")
    if original.startswith(b"\xef\xbb\xbf"):
        data = b"\xef\xbb\xbf" + data
    file.write_bytes(data)
    return {"file": str(file.relative_to(repo)), "original_git_blob": sha_blob(original),
            "patched_sha256": hashlib.sha256(data).hexdigest(),
            "scope": "desktop StreamingAssets path and file URI only",
            "runtime_verified": False}

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--repo", type=pathlib.Path, required=True)
    parser.add_argument("--report", type=pathlib.Path, required=True)
    parser.add_argument("--patch-desktop", action="store_true")
    args = parser.parse_args()
    repo = args.repo.resolve()
    if not repo.exists():
        repo.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(["git", "init", str(repo)], check=True)
        subprocess.run(["git", "-C", str(repo), "fetch", "--depth=1", URL, REF], check=True)
        subprocess.run(["git", "-C", str(repo), "checkout", "--detach", "FETCH_HEAD"], check=True)
    report = audit(repo)
    if report["source_integrity_pass"] and args.patch_desktop:
        report["desktop_patch"] = patch_desktop(repo)
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    print(json.dumps(report, indent=2, ensure_ascii=False))
    if not report["source_integrity_pass"]:
        raise SystemExit("Source integrity gate failed. No runtime acceptance.")
if __name__ == "__main__":
    main()
