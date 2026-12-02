import '../../core/format.dart';
import '../../engine/ledger.dart';

/// Ringkasan grup siap tempel di WhatsApp (pakai format *tebal* WA).
String buildShareText(GroupLedger l) {
  final b = StringBuffer()
    ..writeln('${l.group.emoji} *${l.group.name}*')
    ..writeln(
      'Total: ${rupiah(l.totalSpent)} '
      '(${l.expenses.length} catatan, ${l.members.length} orang)',
    )
    ..writeln();

  if (l.isEmpty) {
    b.writeln('Belum ada pengeluaran.');
  } else if (l.transfers.isEmpty) {
    b.writeln('✅ Semua sudah lunas!');
  } else {
    b.writeln('*Yang perlu transfer:*');
    for (final t in l.transfers) {
      b.writeln(
        '• ${l.nameOf(t.fromId)} → ${l.nameOf(t.toId)}: '
        '${rupiah(t.amount)}',
      );
    }
  }

  if (l.expenses.isNotEmpty) {
    b
      ..writeln()
      ..writeln('*Rincian per orang:*');
    for (final m in l.members) {
      b.writeln(
        '• ${m.name}: bayar ${rupiah(l.paidBy(m.id))}, '
        'bagian ${rupiah(l.consumedBy(m.id))}',
      );
    }
  }

  b
    ..writeln()
    ..write('_Dihitung pakai Patungan_');
  return b.toString();
}
