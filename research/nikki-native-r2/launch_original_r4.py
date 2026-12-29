#!/usr/bin/env python3
"""Open the verified private project with an already installed, activated Unity Editor."""
import argparse,pathlib,subprocess,sys
p=argparse.ArgumentParser()
p.add_argument("--unity",type=pathlib.Path,required=True)
p.add_argument("--repo",type=pathlib.Path,required=True)
p.add_argument("--log",type=pathlib.Path,required=True)
a=p.parse_args()
project=a.repo.resolve()/"trunk"
if not a.unity.is_file(): sys.exit("Unity executable not installed. Use a legitimate activated Editor.")
if not (project/"Assets/Scene/MainEntry.unity").is_file(): sys.exit("Restore original first.")
ref=subprocess.check_output(["git","-C",str(a.repo),"rev-parse","HEAD"],text=True).strip()
if ref!="247db1578231331165f0f665706197790efb86e3": sys.exit("Source checkpoint mismatch")
a.log.resolve().parent.mkdir(parents=True,exist_ok=True)
print("Opening original project; no license modification, no auto-acceptance.")
subprocess.run([str(a.unity.resolve()),"-projectPath",str(project),"-logFile",str(a.log.resolve())],check=True)
