#!/usr/bin/env python3
"""Compile and test original Nikki C# scoring and XML code; no Unity UI, no asset output."""
import argparse, json, pathlib, shutil, subprocess
p=argparse.ArgumentParser()
p.add_argument("--repo",type=pathlib.Path,required=True)
p.add_argument("--work",type=pathlib.Path,required=True)
a=p.parse_args()
project=a.repo.resolve()/"trunk"
w=a.work.resolve()
w.mkdir(parents=True,exist_ok=False)
source=project/"Assets/Scripts"
paths=["Server/DataManager.cs","Server/XMLTools.cs","Server/manager/IDataManager.cs","Server/manager/GameDataBaseManager.cs","Server/manager/RankingSystemManager.cs","Server/bean/GameItemDataBaseBean.cs","Logic/Interface/IGameItemDatabase.cs","Logic/Interface/ILevel.cs","Logic/Interface/IAreaMap.cs","Logic/Interface/IRatingSystem.cs","Logic/Interface/IPlayer.cs","Logic/Interface/IBag.cs","GlobalObjects/GameUtil.cs"]
for name in paths:
    shutil.copyfile(source/name,w/pathlib.Path(name).name)
(w/"Audit.csproj").write_text('<Project Sdk="Microsoft.NET.Sdk"><PropertyGroup><OutputType>Exe</OutputType><TargetFramework>net8.0</TargetFramework><ImplicitUsings>disable</ImplicitUsings><Nullable>disable</Nullable></PropertyGroup></Project>')
here=pathlib.Path(__file__).resolve().parent
shutil.copyfile(here/"R4_HeadlessHarness.cs",w/"R4_HeadlessHarness.cs")
subprocess.run(["dotnet","run","--project",str(w/"Audit.csproj"),"--configuration","Release","--",str(project/"Assets")],check=True)
