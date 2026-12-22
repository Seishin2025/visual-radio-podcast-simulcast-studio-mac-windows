# RadiStage Live Pro v1.1.0 — Broadcast Audio/Video Engine Architecture (`BROADCAST_ENGINE.md`)

Technical engineering notes documenting how **RadiStage Live Pro v1.1.0** achieves sample-accurate 24/7 dual RTMPS simulcasting (`YouTube Live` + `Facebook Live` + crash-safe local `fMP4`) with `0.0 ms` A/V drift on Apple Silicon (`M1–M4`) and Windows 11 (`x64`).

## 1. Single-Encode Native FLV Tag Hub (`BroadcastEncoderHub`)
- **Single Hardware H.264/AAC Encode:** Encodes video and 48 kHz stereo AAC once into a native FLV tag stream (`5-byte` `af 00 11 90 56 e5 00` explicit SBR-absent AAC Sequence Header with monotonic `floor(i * 1024 * 1000 / 48000)` millisecond timestamps: `0, 21, 42, 64, 85, 106, 128 ms`), eliminating intermediate MPEG-TS → FLV rounding jitter on YouTube Live's RTMP transcoder.
- **Closed 2-Second GOP & 1.0s VBV Ceiling:** Enforces `-g 60 -keyint_min 60 -bf 0 -flags +cgop` (`3500k` CBR / `3800k` VBV @ 720p30; `4500k` / `4800k` @ 1080p30), keeping IDR bitrate peaks well below Facebook Live's strict `4 000 kbps` 720p ingestion ceiling.
- **Isolated Non-Blocking Subscriber Queues & Live-Edge Reconnect:** Each RTMPS target runs in an isolated subscriber queue (`3,500 ms` max queue-age guard) with staggered exponential + jittered reconnects anchored to the latest clean IDR keyframe (`0` uplink GOP burst, `0` disturbance to healthy sibling streams or local `fMP4` recording).

## 2. Sample-Accurate `AdaptiveStereoRingBuffer` & Automatic Mix-Minus
- **Clock-Drift Compensation Without Clicks:** Hardware audio interfaces and system clocks drift by `±50..250 ppm`. RadiStage uses a `300 ms` stereo ring buffer (`100 ms` operating target, `±12 ms` bit-exact `step = 1.0` deadband) with 4-point Catmull-Rom cubic Hermite interpolation (`±400 ppm` tracking) and raised-cosine fade guards (`0` underruns and `0` overruns in continuous multi-hour FM broadcast tests).
- **Zero-Config Mix-Minus & Physical Radio Console Output:** Remote 4G/5G browser guests automatically receive clean program audio minus their own voice, while physical studio monitor routing supports **self-mic mute** for radio presenters.

## 3. Zero-Drop `30 FPS` Hybrid Camera Pipeline
- **QR Wireless Mobile Cameras (`WebCodecs H.264`):** Smartphones connect over local Wi-Fi by scanning an in-app QR code (`< 18 ms` Safari `requestVideoFrameCallback` pacing, 5-second periodic IDR with instant `PLI` packet-loss self-healing).
- **Direct USB / HDMI Passthrough:** Native `<= 35 fps` UVC/HDMI capture devices run in zero-drop passthrough mode (`-fps_mode passthrough -flush_packets 1`) feeding a phase-locked `BroadcastPacerLoop` with background-only disk heartbeat I/O.

---

🔗 **Download & Free 7-Day Unrestricted Trial:** [https://radistage.live/en/downloads](https://radistage.live/en/downloads)
