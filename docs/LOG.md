# Log

What each step taught, newest last. The project's earlier history (steps
C1.0 to C1.25c, 1–22 December 2026) happened inside CoreRTC, a WebRTC
learning project, where the recorder was written as a library of its own; its
plan and log are carried over into this folder when the move is complete.

## M1 — The recorder becomes a project of its own

- **Why a separate project:** nothing in the recorder needs WebRTC. It turns
  encoded H.264 frames into CMAF segments, HLS playlists and DASH manifests and
  uploads them. A WebRTC stack is one possible source of frames, a camera's
  encoder is another, Matter's Push AV is one user.
- **What came along:** the recorder's own folders (`src/mp4`, `hls`, `dash`,
  `http2`, `ingest`, `upload`, `recorder`, `tls`), its tests, tools and the
  Matter example, and the base it stands on (`src/core`, `platform`, `crypto`,
  `h264`). The base files were found by following every `#include` from the
  recorder's sources, its tests and its tools, until nothing new turned up:
  146 files, nothing outside them.
- **The base is the recorder's own now.** CoreRTC keeps its copy for its
  WebRTC stack. Two projects, two copies, each changed for its own needs.
- **One folder, two builds:** the top-level `CMakeLists.txt` registers an
  ESP-IDF component when ESP-IDF reads it (`ESP_PLATFORM`), and builds a
  library, the tests and the tools on a desktop otherwise. The file lists live
  once, in `cmake/sources.cmake`.
- **Started from** CoreRTC commit 05dd10d: every copied file byte-identical, the
  desktop build passing all 211 tests.

## M2 — Another project can build the recorder inside its own

- **The case:** CoreRTC (and later a camera project) adds this folder with
  `add_subdirectory()` and links `cmaf_recorder::cmaf_recorder`. Two things
  would go wrong if the folder always built everything: its `tests` program
  clashes with the parent's target of the same name, and a second Mbed TLS
  would be fetched next to the parent's, which CoreRTC builds with its own
  configuration (DTLS-SRTP).
- **Top level or not:** `CMAKE_SOURCE_DIR == CMAKE_CURRENT_SOURCE_DIR` means
  this folder is the project. Only then: `project()`, the C++ standard, the
  warning flags, the tests, the tools and the Matter example. As a sub-project
  it defines the library and returns. (CMake 3.21's `PROJECT_IS_TOP_LEVEL` says
  the same; computing it keeps 3.16 working.)
- **C++17 travels with the library** (`target_compile_features`), so a parent
  that sets no standard still compiles it right.
- **Mbed TLS:** `cmake/mbedtls.cmake` links the parent's three libraries if
  those targets already exist, and fetches its own only if not. The parent has
  to bring its Mbed TLS in before `add_subdirectory()` of the recorder.
- **Paths:** the test data path is now relative to this folder
  (`CMAKE_CURRENT_SOURCE_DIR`), not to whichever project is on top.
- **Checked:** the 211 tests still pass here. Two throwaway parents, each with
  its own `tests` target: one with its own Mbed TLS (one copy built, the
  parent's), one without (the recorder fetched its own). Both build with no
  warnings and run.

## M3 — The recorder's own test app on the ESP32-P4

- **`test_apps/unit_tests`** (ESP-IDF's place for a component's tests): the
  desktop test files unchanged, plus the Matter example and the test-picture
  encoder they test with. The lists come from `cmake/sources.cmake`, the same
  ones the desktop build reads, so a new test is added in one place.
- **The component is this repository's top folder**: `EXTRA_COMPONENT_DIRS`
  names it directly, and a folder with a `CMakeLists.txt` there is one
  component named after the folder. `COMPONENTS main` keeps Wi-Fi and Bluetooth
  out: the tests need no network beyond 127.0.0.1.
- **Settings it needs of its own** (`sdkconfig.defaults`): PSRAM, certificate
  and signing-request writing, TLS 1.3, certificate dates (`HAVE_TIME_DATE`),
  16 sockets, a 32 KB main task stack, a 4 MB app partition.
- **Result** on the P4 of the P4+C5 core board, ESP-IDF v6.0.3: **211 tests,
  0 failed**, the main task's stack never below 7 KB free. Binary 1.6 MB.

## M4 — Its own names: `src/cmr/` and `namespace cmr`

- **Why:** the recorder and CoreRTC each keep a copy of the same base files
  (`core`, `platform`, `crypto`, `h264`). With the same namespace (`wr::`)
  and the same include paths (`"core/loop.h"`), a program that links both
  gets two `wr::EventLoop`s: a duplicate symbol at best, at worst the linker
  silently takes one and code compiled against the other runs on it (C++'s
  one-definition rule). The fix is that the two copies stop having the same
  names.
- **Include paths:** every header moved under `src/cmr/`, and the include
  folder stays `src`, so an include names its project: `#include
  "cmr/recorder/recorder.h"`. `"core/loop.h"` would find whichever project's
  folder came first on the include path.
- **Namespace:** `wr::` → `cmr::`, the macros `WR_TLS_CAN_ISSUE_TICKETS` and
  `WR_TEST_DATA` → `CMR_…`. The C interface already had its own prefix
  (`cmr_…`). Kept as they were: the subjects of the test certificates
  (`O=wr test`), which are inside the generated `tests/tls_test_certs.inc`.
- **Checked from the symbols:** outside `cmr::` the library defines only
  the C interface and the C library's inline character functions.
  `apps/link_check.sh` now asks for no `wr::` at all in `pushav` (before: a
  list of WebRTC namespaces) and no `chip::`.
- **Result:** desktop 211 tests, 0 failed, no warnings; P4 (P4+C5 core
  board, ESP-IDF v6.0.3) 211 tests, 0 failed.

## M5 — The browser pages come too

- **What:** `web/dash.html`, `dashjs.html`, `hls.html`, `mse.html` and
  `record.html`, moved from CoreRTC unchanged. They were left behind in M1,
  yet the recorder's tools and tests already named them: `mp4_segment` and
  `cmaf_ingest` print `web/hls.html?url=…`, `mp4_split` writes the
  `pieces.json` that `mse.html` reads, and the Chrome captures in
  `tests/data` were recorded with `record.html`. A move is finished when
  nothing the moved code points to was left behind.
- **Still to do:** the pages, like several tool comments and
  `apps/pavs_check.py`, name `build-cmaf/`, CoreRTC's folder for the
  recorder's build. Here the build folder is `build/`.

## M6 — The plan and the history come too

- **What:** the recorder's plan (track C1) and its log, written in CoreRTC's
  `webrtc.md` while it lived there, are `docs/PLAN.md` and
  `docs/HISTORY.md`, unchanged under a short header that says what the old
  paths are called now.
- **What stayed in CoreRTC:** what is about the code that stayed there. The
  table of Matter's Push AV rules, the Matter camera's rows (C1.24b's camera
  side, C1.25a–c, C1.29, C1.30) and their log entries, and the move's own
  entries. Matter is how one camera uses the recorder, not part of it.
- **Checked:** every line of the old section is in exactly one of the three
  files, except the three rewritten on purpose (CoreRTC's section title and
  two of its rules for the two lines of work).

## M7 — One build folder, and the reference server from here

- **What:** every tool, script and page named `build-cmaf/`, CoreRTC's folder
  for the recorder's build (M5's "still to do"): now `build/`, this
  repository's only build folder. 25 files, comments and paths only. The
  history in `docs/` keeps the old name; its header says so.
- **The reference-server checks run from this repository** (push_av_server
  from `~/chip/connectedhomeip`, unchanged; venv, certificates and outputs in
  `build/receivers/`, made on the first run):
  - `pavs_check.py` (curl pushes the Matter example's uploads): 6 of 6 as
    expected. Interface-1 and DASH pass; HLS refused at the server's two known
    issues.
  - `--client pushav --device-key` (the recorder itself through its C
    interface, the client key made in PSA and signed by the server): 7 of 7,
    including two clips and abort-then-clip.
  - `--patched` (a throwaway copy of the server with `apps/pavs_patches/`):
    6 of 6, our HLS passes completely.
- `receivers_check.py` (livesim2 and nagare in Docker via Colima, and our
  own receiver; the two receiver binaries copied from CoreRTC's
  `build-cmaf/receivers/bin`, where C1.15d built them): 67 checks, all held.
  Every upload accepted by livesim2 and nagare, our receiver's trees
  byte-identical to the output, the same over TLS 1.3 with client
  certificates (403 without one), the recorder through `pushav` decoding to
  the source's 250 frames in all three interfaces, and our §5.3 answers to
  the six invalid uploads.
- **Not run:** `player_demo.sh`.
- Desktop: 211 tests, 0 failed.

## M8 — A substitute counts on: the fragment number of a replaced segment

- **Found on the P4** (CoreRTC's recorder_demo, the first board run from
  this repository, 2.4 GHz): four segments could not get out in time and
  were replaced by filler, as designed, and `cmaf_check` refused the
  recording at the first one: "sequence number 1 after 10: fragments must
  count up". A substitute is made by a segmenter of its own
  (`IngestSession::replace_lost`), and that segmenter's `mfhd` started at 1.
  ISO 14496-12 §8.8.5: a track's fragments count up in the order they occur
  (livesim2 numbers segments by it). The code is from C1.23a; players then
  played on, and the check there looked at the substitutes alone, never at
  the track across them.
- **Fix:** `SegmenterConfig::first_sequence` (the first moof's number,
  default 1) and `SegmentInfo::first_sequence` (each segment's first moof);
  a substitute starts at the lost segment's own number. One moof per
  segment: exactly its number again. A lost chunked segment (several moofs)
  becomes one moof: the numbers jump, still counting up.
- **Test:** `upload_lost_segments_are_replaced_by_filler` now checks the
  whole stored track, header and segments 1–10 in order, with
  `check_cmaf`. Without the fix it fails as the board did ("sequence number
  1 after 1"); with it, 211 tests, 0 failed.
- **On the P4** again, the upload limited to 800 kbit/s so that segments are
  certainly replaced: 31 segments, about half of them substitutes, and
  `cmaf_check` passes every rule over the whole track; it plays in dash.js.
