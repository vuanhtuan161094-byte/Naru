# R18A.08 Crafting and Atelier Studio master art kit

Baseline: R18A.07 commit 475dfdc3b896770be7a8e582647b4a5bf881cafe, SHA256 bd8fa1e758c55d48f7ecde5c6abc10ec273c2d0fdbef1954a4fa1cc3ac26872a.

Build with `python build_r18a08.py --base <private R18A07 HTML> --out <output directory>`. UI-only patch replaces studio panel dispatch and appends scoped CSS. Original data, all 455 items, purchase/acquisition handlers, R10 score, activity/calendar, save and other panels are unchanged. The inverse patch reproduces baseline bytes. Existing gold-frame atlas, wardrobe icon, coin and street artwork are reused. Fabric and dye use new visual symbols; no claim of native fabric/dye icons. Comparison cards show actual item icons, not invented art.

Runtime QA: `python test_r18a08.py <output directory>` uses offline Chromium, 1280x720, full item registry/all item icons, selected inherited garment layers, in-memory localStorage. Fresh and advanced craft, dye, evolve, evolution cap, pagination, complete ownership, insufficient resources and JSON save roundtrip passed. Screenshots recorded on final build. No direct file-origin persistence test or new CI. Source only; do not publish private game artwork. No main merge.
