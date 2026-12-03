import 'dart:js_interop';

@JS('splashGate')
external JSPromise<JSAny?>? get _gate;

/// Selesai saat halaman demo terlihat (dipasang oleh web/index.html).
/// Jika tidak ada gerbang (dibuka langsung, bukan di portofolio), langsung lanjut.
Future<void> waitForStage() async {
  final g = _gate;
  if (g != null) await g.toDart;
}
