# R6C — Native Nikki Web port
Owner explicitly superseded Unity runtime HOLD. R5 checkpoint 44b3f794b3e516813651c3a056d9f9de3d329e9a. Preserve prior receipts; no redundant whole-asset audit. This public repo contains only independent port code and build scripts. No third-party source art or embedded builds committed. Use a private network-enabled workspace:
```
python -m pip install UnityPy==1.25.4 playwright
python -m playwright install chromium
python build_r6c.py --repo /private/NikkiOriginal --out /private/NikkiWeb
python test_r6c.py --out /private/NikkiWeb
```
Open /private/NikkiWeb/Nikki_R6C_PRIVATE.html offline. Original artwork and XML embedded; private research only. CI generates HTML/screenshots in transient runner, publishes only aggregate receipt, deletes private assets. No downloadable proprietary artifact from public repo. UI layout is a browser adaptation, not exact NGUI. Source score formula preserves list indexing, float32 theme weights, pairwise attribute and theme factors. Unlock/reward behavior ported for configured data; final level guarded and persistence added in localStorage. Source timer values retained. Layer role uses exact source suffix names, not verified legacy LoadAll order; no claim of visual parity without original Unity reference. Maps use chosen original images because source XML uses placeholder image_name. No extra items invented. No main merge.
