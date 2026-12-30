# R18A.04 — Collection Master Art Kit

Inherits locked R18A.03 commit f7d81fc738de0f86ff408eb909e27910e628af5e and exact private HTML SHA256 3b7f2c2a24d301d6b6c9ad38b2d08eddfa744631f3bc49b98e08422b5afe789a.

Only collection panel and guarded collection preview binding change. Native atlas frames/icons are referenced from existing private HTML. Data block is byte-identical; inverse patch restores baseline exactly. 29 collections / 455 items. 25 editorial model previews composed from selected collection members and 4 flatlay previews; no equipment or save mutation. These are not native outfit-set metadata.

Build: python build_r18a04.py --base PRIVATE_R18A03.html --out PRIVATE_R18A04

QA: python test_r18a04.py PRIVATE_R18A04 ; python test_lookbooks.py PRIVATE_R18A04

Chromium offline DOM fixture retains complete registry, all item icons and preview art; in-memory storage, not file-origin persistence. All 29 detail views checked for correct item count, image loading, and no save mutation. Six runtime tests cover fresh and complete saves, source navigation, sequential rewards and repeated-open prevention. No new CI; no asset publication; no main merge.
