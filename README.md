# cmaf_recorder

Records H.264 video into CMAF (fragmented MP4), writes the HLS playlists and
DASH manifests for it, and uploads everything over HTTP/2 + TLS.

It is general purpose. Frames come in through a small interface from any
encoder; there is no camera, no streaming stack and no Matter in the library.
Anything specific to one ecosystem is an example on top of it:
`examples/matter_push_av` holds Matter's Push AV rules (names, sessions,
manifest details) as settings of the recorder.

## Layout

| Folder | What |
|---|---|
| `src/cmr/mp4`, `src/cmr/hls`, `src/cmr/dash` | reading and writing CMAF segments, HLS playlists, DASH manifests |
| `src/cmr/ingest` | DASH-IF Live Media Ingest: what to upload and in which order |
| `src/cmr/http2`, `src/cmr/tls`, `src/cmr/upload` | the upload: HTTP/2 and HPACK, TLS sessions and device keys (Mbed TLS), the uploader |
| `src/cmr/recorder` | the recorder: frames in, uploads out. C++ (`recorder.h`) and C (`cmaf_recorder.h`) |
| `src/cmr/core`, `src/cmr/platform`, `src/cmr/crypto`, `src/cmr/h264` | the base it stands on: byte buffers, sockets, event loop, time and threads, SHA-256, H.264 header parsing |
| `examples/matter_push_av` | Matter's Push AV as a profile of the recorder |
| `tests`, `apps` | unit tests; command-line tools to read, write, upload and check |

The include folder is `src`, so every include names the project
(`#include "cmr/recorder/recorder.h"`), and all C++ code is in `namespace cmr`;
the C interface (`cmr/recorder/cmaf_recorder.h`) uses the prefix `cmr_`. A
program can link the recorder next to code that has its own copy of the same
base files without a clash.

## Use it in an ESP-IDF project

The folder is an ESP-IDF component named `cmaf_recorder`. It needs ESP-IDF 6.0
or later (Mbed TLS 4). Either add the folder to the project:

```cmake
set(EXTRA_COMPONENT_DIRS /path/to/cmaf_recorder)
```

or name it in the project's `main/idf_component.yml`:

```yaml
dependencies:
  cmaf_recorder:
    path: /path/to/cmaf_recorder
```

## Build and test on a desktop

```bash
cmake -B build
cmake --build build -j
./build/tests
```

The first configure downloads Mbed TLS 4.1.1 (see `cmake/mbedtls.cmake` to use
a local copy).

## Plan and history

- [docs/PLAN.md](docs/PLAN.md): the plan the recorder was built to, step by
  step (track C1, written in CoreRTC until 2026-12-22).
- [docs/HISTORY.md](docs/HISTORY.md): what each of those steps did and found.
- [docs/LOG.md](docs/LOG.md): what happened since it became a project of its
  own.
