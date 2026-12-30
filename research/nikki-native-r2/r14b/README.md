# R14B wardrobe factory — private research
Baseline R13A HTML SHA256 `727709930834542e361b1d879791d382bebcde862c184a05ef489d6d5b0d7042`, Naru branch commit `53096542ebbd82565efac568caf5ece112dd96ca`. CI 52696320395 recovered full-resolution 547 candidates, 689 clothing layers, 531 icons. No original asset bytes in this source package. `matches.json` records alpha mask similarity and native-scale bbox proposals for all 547 candidates. 303 have at least one proposal; 244 have no sufficiently close reference. These are suggestions, not original metadata. Manually inspected 41 candidate/reference pairs, selected 37 after runtime composition review. 510 stay HOLD. `profiles.txt` is newly authored Atelier metadata and bbox anchor mode, not recovered original data. 37 items have uniform initial rarity 2 and price 320 as conservative independent defaults. No changes to previous 128 items, scoring code, NPC outfits or save keys. No main merge.

Build (using a private verified decoded directory containing manifest.json and id/suffix PNG files):
```
python match_wardrobe.py --baseline /private/Nikki_R13A_PRIVATE.html --native /private/r14_native --out matches.json
python build_r14b.py --baseline /private/Nikki_R13A_PRIVATE.html --native /private/r14_native --out /private/r14b --matches matches.json
python test_r14b.py /private/r14b /private/benchmark.json
python catalogue.py /private/r14b /private/r14_native
```
Tests: all 165 anchors and layers, visual runtime previews for 37 added items, score parity 18 prior benchmark outfits / 10 Legacy, one actual shop + stage 1 + motion settle + JSON export/import. 37 reviewed in one representative outfit each; no claim of all outfit combination acceptance. Browser file-origin blocked by container policy; set_content with complete Atelier art and memory storage substitute. No full 18-stage progression rerun or R14B persistent file-origin test. CI was native texture recovery only. Private HTML and full-resolution catalogue not committed.
