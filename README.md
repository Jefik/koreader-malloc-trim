# koreader-malloc-trim

KOReader plugin that returns freed memory to the system after each dictionary popup and when a book is closed. It stops the out-of-memory crashes that happen on devices with little RAM, like the Kindle Paperwhite 5, after a few dozen lookups in an HTML dictionary.

## The problem

HTML dictionary definitions (for example JMdict converted from Yomitan) are rendered by MuPDF, which loads the CJK fallback font `fonts/noto/NotoSansCJKsc-Regular.otf` (16 MB) several times per popup. glibc keeps that memory after the popup closes, so KOReader grows by tens of MB per lookup until the kernel kills it. `crash.log` only says `Killed`; `dmesg` shows `Out of memory: Kill process ... (reader.lua)`.

## What it does

- `mallopt(M_MMAP_THRESHOLD, 256 KiB)`: big allocations get their own mapping and go back to the system as soon as they are freed.
- `mallopt(M_TRIM_THRESHOLD, 1 MiB)` and `malloc_trim(0)` half a second after a dictionary popup closes and after a book is closed.

It only works where KOReader runs on glibc (Kindle, Kobo, PocketBook, Linux desktop). On Android it does nothing.

## Install

Copy the `malloctrim.koplugin` folder to `koreader/plugins/` and restart KOReader. On a Kindle that is `/mnt/us/koreader/plugins/`.

## Results

Kindle Paperwhite 5 (512 MB), koreader-tategumi 2026.10.1, JMdict (Yomitan HTML), 44 long presses and 40 lookups in a row:

| | Memory between lookups | End |
|---|---|---|
| Without the plugin | grows with every lookup | killed at about 215 MB |
| With the plugin | back to about 42 MB after each popup | 39 MB |
