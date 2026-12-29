# R4 native runtime gate

R3 bundle audit passed: 1,741 UnityRaw bundles, 2,545 Texture2D decoded, zero errors. CI #52264537306. No third-party asset or extracted image is published.
R4 tests original C# XML deserialization and ranking code in a .NET host with Unity Debug/Vector2/Application adapters. The smoke test is not Unity Play Mode; it does not validate scene rendering, NGUI, FakeServer orchestration, unlocks or save writes. Original source is restored transiently, not permanently archived.

Native launch: restore the pinned repository into a private directory using restore_original_r3.py. Run launch_original_r4.py --unity <activated Unity executable> --repo <private clone> --log <private log path>. Prefer legitimately activated Unity 4.5.0f6 with Android support. The executable and valid license must be provided by an authorized environment. Never bypass activation. Open MainEntry and run the original scene transitions. If Android bundles cannot load on desktop, rebuild them using decoded original textures with correct ordering on a private authorized workstation; preserve original identifiers and original data. No Web migration before Unity runtime gate passes.
