# R3 — Original Unity restoration
Source checkpoint: spawn66336/NikkiUp2U_U3DDemo @ 247db1578231331165f0f665706197790efb86e3.
The observed sample 10001.assetbundle is UnityRaw, editor version 4.3.0f4. This is a legacy Unity/NGUI project, not a confirmed commercial game source or a licensed open-source release.

## Local recovery
Run `python restore_original_r3.py --repo /private/NikkiOriginal --report /private/nikki-r3.json --patch-desktop` in a network-enabled workspace. It clones the exact checkpoint if the target does not exist, verifies all tracked blob bytes, audits scenes, XML, bundle headers, and applies an isolated desktop path compatibility change only on a clean verified checkout.
The original game data, scene hierarchy, FakeServer, dress layers, scoring and UI are unchanged.
Do not copy source/assets into this public repo. No third-party binaries are included.

## Native runtime gate
Install a legitimate legacy Unity 4.3.0f4 Editor on a supported host with valid activation and Android build support where needed. Open the recovered `trunk` project. Use the original build scene order MainEntry, EntranceAnim, Login, Map, CoreGame. Do not import into modern Unity first or assume Android bundles work on desktop.
Acceptance must include actual Play Mode evidence: main entry, login, map, dialog, dress-up with original textures, scoring, rewards and unlocks. Compare native rendering and score with the original config. Verify state persistence separately. If old bundle platform compatibility blocks desktop, test native Android target before considering repacking.
No Web migration until runtime is accepted. CI source audit is not a Unity build.
