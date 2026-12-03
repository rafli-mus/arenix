// Menunggu demo terlihat di layar sebelum animasi pembuka dimulai.
// Di Android langsung lanjut; di web memakai window.splashGate (lihat web/index.html).
export 'stage_gate_stub.dart' if (dart.library.js_interop) 'stage_gate_web.dart';
