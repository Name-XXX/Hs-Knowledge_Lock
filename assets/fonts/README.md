# Bundled fonts

These fonts are static, glyph-subset builds of Google's Noto fonts:

- `NotoSerifSC-SemiBold-subset.ttf` — Noto Serif SC, weight 700; the remaining visible headings 「背包」, 「卡牌备注」 and card-name headings including 淡水鳄 / 大人的世界. (Old secondary-screen title glyphs may remain in the subset but are no longer drawn.)
- `NotoSansSC-Medium-subset.ttf` — Noto Sans SC, weight 560; card-name metadata, 「查看备注」 buttons and the note-dialog 保存/取消 buttons. Old hint glyphs may remain in the subset but secondary screens no longer display any hint copy.
- `NotoSansSC-Bold-subset.ttf` — Noto Sans SC, weight 700; keycaps and the 「按e互动」 proximity prompt.
- `NotoSansSC-Notes-subset.ttf` — Noto Sans SC, weight 500; the editable notes field. Unlike the small UI subsets above, it covers basic Latin, Latin-1, general punctuation, CJK punctuation and the CJK Unified Ideographs block (U+4E00–9FFF), so a user can type arbitrary common Chinese notes, not only the current UI copy.

If you add new UI copy with rare glyphs, either extend the subsets from the original Noto variable fonts or replace these files with full fonts. Both families are licensed under the SIL Open Font License 1.1; see `OFL.txt` in this folder.
