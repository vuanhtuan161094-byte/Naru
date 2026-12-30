# R18A.02 wardrobe master art kit

Approved home baseline commit 8ffa5c886c4ca4faa2e918d6299718af228e84ad, private HTML SHA256 215faebbb31aeeb0c7df9f48ba004286e073d6e8a7d88128fd3fbd43ca26978e.

Build: `python build_r18a02.py --base /path/to/Nikki_R18A01_PRIVATE.html --out /private/output`. Requires Pillow. Original atlas sprites are derived from the private input; no image binaries committed. Inverse patch verifies exact prior HTML, preserving approved home, 455 items and all gameplay/save logic. Wardrobe UI only: crop eight native category icons; reuse four native card frames and native stage frame; expose 16 equipment categories; preserve existing search/sort/pagination/equip/mission actions.

Runtime: `python test_r18a02.py /private/output`. Actual offline Chromium DOM harness uses complete registry and selected original assets with in-memory localStorage; not a file-origin persistence test. See receipts. Owner visual approval pending; no other screen changed.
