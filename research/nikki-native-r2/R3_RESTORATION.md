# R3 — Original Unity restoration
Source checkpoint: spawn66336/NikkiUp2U_U3DDemo @ 247db1578231331165f0f665706197790efb86e3.
Full CI recovery verified 1,741 UnityRaw bundles: 142 built in 4.3.0f4 and 1,599 in 4.5.0f6. Prefer Unity 4.5.0f6 for restoration, not 4.3.0f4. ProjectVersion.txt is absent. This is a legacy Unity/NGUI project, not a confirmed commercial game source or a licensed open-source release.

## Local recovery
Run `python restore_original_r3.py --repo /private/NikkiOriginal --report /private/nikki-r3.json --patch-desktop` in a network-enabled workspace. It clones the exact checkpoint if the target does not exist, verifies all tracked blob bytes, audits scenes, XML, bundle headers, and applies an isolated desktop path compatibility change only on a clean verified checkout.
The original game data, scene hierarchy, FakeServer, dress layers, scoring and UI are unchanged.
Do not copy source/assets into this public repo. No third-party binaries are included.

## Native runtime gate
Install a legitimate legacy Unity 4.5.0f6 Editor on a supported host with valid activation and Android build support where needed. Open the recovered `trunk` project. Use the original build scene order MainEntry, EntranceAnim, Login, Map, CoreGame. Do not import into modern Unity first or assume Android bundles work on desktop.
Acceptance must include actual Play Mode evidence: main entry, login, map, dialog, dress-up with original textures, scoring, rewards and unlocks. Compare native rendering and score with the original config. Verify state persistence separately. If old bundle platform compatibility blocks desktop, test native Android target before considering repacking.
No Web migration until runtime is accepted. CI source audit is not a Unity build.

## R3 source recovery receipt
CI run 52264279505: all 6,717 tracked files recovered and byte-verified against Git blob hashes; no missing or mismatched files; all 93 metadata item IDs have matching bundles. Desktop path patch applied to transient workspace, not yet Unity-compiled. Runner workspace cleaned after verification; source is not permanently archived. See r3-source-receipt.json.
