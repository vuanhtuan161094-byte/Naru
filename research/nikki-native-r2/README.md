# Nikki Native R2 — isolated research handoff

Independent from Naruto gameplay and Mộng Hoa R1. This public branch stores only research tools, not third-party asset binaries or an embedded asset build.

## Source checkpoint
- https://github.com/spawn66336/NikkiUp2U_U3DDemo/tree/247db1578231331165f0f665706197790efb86e3
- Inventory: 6,717 tracked files, 1,741 AssetBundles, 1,492 PNG files, 217 PNGs in OriginDressAssets/Dress.
- 93 XML item records. Original DressSet uses 16 categories, two depth slots, and coordinates (x-645.5)/2, (y-913.5)/2. Browser y axis is inverted.
- Research Drive: https://drive.google.com/drive/folders/1uTETD-2dYeYY458aNMMXy9T5BJINeQ09 (six copied community mod files, separate from native source).

## Run locally
Open Nikki_Native_R2.html and select the local source directory or use the remote source button.
From this folder, run python nikki_recover_r2.py with network access. It fetches the pinned commit, writes the SHA256 manifest and builds a private offline viewer. Optional --extract-bundles requires UnityPy. Extracted textures are inspected separately; they are not yet mapped into the viewer.

## Acceptance status
R2 NOT ACCEPTED. Prior session read ten PNGs and one UnityRaw bundle via GitHub; full archive transfer and extraction blocked by DNS. Original viewer UI was tested, not actual native composition. This handoff transcribes the viewer and improves the pinned fetch; no claim of byte-identical transfer or fresh runtime test. No third-party production rights established. Do not commit downloaded asset trees, extracted assets or embedded offline output to public repositories. No main merge. No Naruto gameplay changes.
