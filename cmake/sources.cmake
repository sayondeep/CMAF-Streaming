# sources.cmake — the CMAF recorder's file lists, in ONE place.
#
# Read by both builds of the top-level CMakeLists.txt (ESP-IDF component and
# desktop), so a new file is added here only.
#
# Paths are relative to the project root. Plain set() only: ESP-IDF reads a
# component's CMakeLists.txt first in a script mode where targets do not exist.

# The library: everything a user of the recorder links.
set(CMAF_RECORDER_SOURCES
  # --- the base the recorder stands on (not specific to recording) ---
  # the platform layer: time, threads, random numbers (POSIX or ESP-IDF)
  src/cmr/platform/platform.cpp
  # sockets, the event loop, TCP, base64
  src/cmr/core/socket.cpp
  src/cmr/core/loop.cpp
  src/cmr/core/tcp.cpp
  src/cmr/core/base64.cpp
  # the crypto library's start-up (PSA), SHA-256
  src/cmr/crypto/psa_init.cpp
  src/cmr/crypto/sha256.cpp
  # H.264's syntax, as far as a recorder reads it: bits, NAL units, SPS, PPS, slice headers
  src/cmr/h264/bits.cpp
  src/cmr/h264/nal.cpp
  src/cmr/h264/sps.cpp
  src/cmr/h264/pps.cpp
  src/cmr/h264/slice.cpp

  # --- reading: MP4, HLS, DASH ---
  # MP4 box reader
  src/cmr/mp4/box.cpp
  # H.264 in MP4 (avcC, length prefixes) and the classic sample tables
  src/cmr/mp4/avc.cpp
  src/cmr/mp4/sample_table.cpp
  # fragments (moof, traf, tfhd, tfdt, trun)
  src/cmr/mp4/fragment.cpp
  # the CMAF rules
  src/cmr/mp4/cmaf.cpp
  # HLS playlists
  src/cmr/hls/playlist.cpp
  # DASH manifests (and the little XML they need)
  src/cmr/dash/xml.cpp
  src/cmr/dash/mpd.cpp

  # --- writing: CMAF segments, HLS playlists, DASH manifests ---
  # the init segment (box_writer.h is header-only)
  src/cmr/mp4/init_segment.cpp
  # moof + mdat
  src/cmr/mp4/fragment_writer.cpp
  # segments and chunks
  src/cmr/mp4/segmenter.cpp
  # filler pictures for input loss (P_Skip, grey IDR)
  src/cmr/mp4/filler.cpp
  src/cmr/hls/playlist_writer.cpp
  src/cmr/dash/mpd_writer.cpp

  # --- uploading ---
  # DASH-IF Live Media Ingest: what to upload, in which order; a receiving entity's checks
  src/cmr/ingest/ingest.cpp
  src/cmr/ingest/receiver.cpp
  src/cmr/ingest/producer.cpp
  # HTTP/2: frames, the connection rules, HPACK (tables generated from RFC 7541 by
  # apps/gen_hpack_tables.py), well-formed messages, the upload client — all sans I/O
  src/cmr/http2/frame.cpp
  src/cmr/http2/connection.cpp
  src/cmr/http2/hpack.cpp
  src/cmr/http2/message.cpp
  src/cmr/http2/client.cpp
  # TLS sessions (Mbed TLS), sans I/O; a device's own key (PSA), signing request, nonce signature
  src/cmr/tls/session.cpp
  src/cmr/tls/keys.cpp
  # the uploader: ordered, resending uploads over one TLS + HTTP/2 connection
  src/cmr/upload/uploader.cpp
  src/cmr/upload/socket_driver.cpp

  # --- the recorder: frames in (any thread), uploads out ---
  src/cmr/recorder/recorder.cpp
  src/cmr/recorder/cmaf_recorder_c.cpp       # the C interface
  src/cmr/recorder/recorder_control.cpp      # recorders driven from a control side
)

# Matter's Push AV, an example on top of the library: Matter's names, manifest
# rules and sessions as settings. Nothing Matter is in the library itself.
set(CMAF_MATTER_SOURCES
  examples/matter_push_av/matter_push_av.cpp
  examples/matter_push_av/client_certificates.cpp
  examples/matter_push_av/matter_profile.cpp
)

# Only tests and tools use these: a small H.264 encoder (I_PCM, skipped
# macroblocks) that makes test pictures. Not part of the library.
set(CMAF_RECORDER_TEST_SUPPORT_SOURCES
  src/cmr/h264/pcm_encoder.cpp
)

# Unit tests.
set(CMAF_RECORDER_TEST_SOURCES
  tests/test_mp4.cpp
  tests/test_mp4_tables.cpp
  tests/test_mp4_fragments.cpp
  tests/test_mp4_cmaf.cpp
  tests/test_hls.cpp
  tests/test_dash.cpp
  tests/test_mp4_writer.cpp
  tests/test_mp4_segmenter.cpp
  tests/test_hls_writer.cpp
  tests/test_dash_writer.cpp
  tests/test_ingest.cpp
  tests/test_mp4_filler.cpp
  tests/test_matter_push_av.cpp
  tests/test_http2.cpp
  tests/test_hpack.cpp
  tests/test_http2_streams.cpp
  tests/test_http2_client.cpp
  tests/test_receiver.cpp
  tests/test_tls.cpp
  tests/test_tls_keys.cpp
  tests/test_matter_client_certificates.cpp
  tests/test_uploader.cpp
  tests/test_recorder.cpp
)

# Files in tests/data the tests read.
set(CMAF_RECORDER_TEST_DATA
  chrome_fragmented.mp4
  classic_small.mp4
  chrome_6_fragments.mp4
  dash_bbb_init.mp4
  dash_bbb_seg_1.m4s
)
