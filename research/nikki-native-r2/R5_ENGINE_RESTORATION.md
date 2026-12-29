# R5 — Native Unity engine restoration

Verified baseline: R3 CI 52264279505 (6717 source files), R3 decode CI 52264537306 (1741 bundles / 2545 textures), R4 CI 52451364882 (950 original C# scoring calls). No repeat audit.

This commit adds a Windows hosted-runner preflight, not a Unity build. It checks only whether standard GameCI activation inputs exist; it does not read them into logs or claim a valid license. A different authorized private runner may have its own activation. Do not publish upstream source or captures.

## Preferred route
Use an existing legitimately activated Unity 4.5.0f6 workstation with the original NGUI code and original Android-compatible bundle environment. From this folder:
`python run_original_r5.py --unity "C:/Program Files (x86)/Unity/Editor/Unity.exe" --repo "D:/private/NikkiOriginal" --evidence "D:/private/NikkiEvidence" --mode play`

The helper restores the pinned original commit, applies only the previously verified desktop path patch, and installs an editor-only evidence observer. Open MainEntry, enable Nikki R5 > Start private Play capture, then play through login, map, dialog, wardrobe, scoring, reward and all 10 stages. Verify actual PNGs and logs; capture requests alone are not evidence of a successful frame. The observer does not auto-play or fake screenshots. Keep evidence outside the repository. Import probe is available with --mode import on a separate clean clone. Use --allow-migration-probe only for a separate newer-editor import experiment; that does not certify parity. Native Android bundles may require private rebuilding for desktop. No Web migration until native acceptance.

## Acceptance
Actual compiled Editor, original NGUI hierarchy intact, native texture rendering, interactive stages 101–110, original scoring and reward behavior, and private evidence. Do not confuse a .NET harness, import receipt, or configured license secret with Unity Play Mode.
