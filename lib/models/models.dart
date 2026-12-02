import 'dart:math';

import 'package:material_ui/material_ui.dart';

final _random = Random();

/// ID unik pendek: waktu + acak.
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '${_random.nextInt(1 << 20).toRadixString(36)}';

enum ExpenseCategory {
  food('makan', 'Makan', Icons.restaurant_rounded, Color(0xFFF08A24)),
  transport(
    'transport',
    'Transport',
    Icons.directions_car_rounded,
    Color(0xFF3B82F6),
  ),
  stay('inap', 'Penginapan', Icons.bed_rounded, Color(0xFF8B5CF6)),
  groceries(
    'belanja',
    'Belanja',
    Icons.shopping_bag_rounded,
    Color(0xFF10B981),
  ),
  fun('hiburan', 'Hiburan', Icons.local_activity_rounded, Color(0xFFEC4899)),
  bills('tagihan', 'Tagihan', Icons.receipt_long_rounded, Color(0xFF0EA5E9)),
  other('lain', 'Lainnya', Icons.category_rounded, Color(0xFF78716C));

  const ExpenseCategory(this.code, this.label, this.icon, this.color);
  final String code;
  final String label;
  final IconData icon;
  final Color color;

  static ExpenseCategory fromCode(String code) =>
      values.firstWhere((c) => c.code == code, orElse: () => other);
}

enum SplitMode {
  equal('rata', 'Rata'),
  exact('nominal', 'Nominal'),
  shares('porsi', 'Porsi');

  const SplitMode(this.code, this.label);
  final String code;
  final String label;

  static SplitMode fromCode(String code) =>
      values.firstWhere((m) => m.code == code, orElse: () => equal);
}

class Group {
  const Group({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;

  static const emojis = [
    '🏝️',
    '🍜',
    '🏠',
    '🎉',
    '⛺',
    '🚗',
    '☕',
    '🎮',
    '🎂',
    '🛒',
    '✈️',
    '💼',
  ];

  Group copyWith({String? name, String? emoji}) => Group(
    id: id,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    createdAt: createdAt,
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  factory Group.fromRow(Map<String, Object?> r) => Group(
    id: r['id'] as String,
    name: r['name'] as String,
    emoji: r['emoji'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
  );
}

class Member {
  const Member({
    required this.id,
    required this.groupId,
    required this.name,
    required this.colorIndex,
    this.position = 0,
  });

  final String id;
  final String groupId;
  final String name;
  final int colorIndex;
  final int position;

  static const palette = [
    Color(0xFFF08A24),
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
    Color(0xFFEAB308),
    Color(0xFF14B8A6),
    Color(0xFFEF4444),
  ];

  Color get color => palette[colorIndex % palette.length];

  String get initial {
    final t = name.trim();
    return t.isEmpty ? '?' : t.characters.first.toUpperCase();
  }

  Member copyWith({String? name, int? position}) => Member(
    id: id,
    groupId: groupId,
    name: name ?? this.name,
    colorIndex: colorIndex,
    position: position ?? this.position,
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'group_id': groupId,
    'name': name,
    'color': colorIndex,
    'position': position,
  };

  factory Member.fromRow(Map<String, Object?> r) => Member(
    id: r['id'] as String,
    groupId: r['group_id'] as String,
    name: r['name'] as String,
    colorIndex: r['color'] as int,
    position: r['position'] as int,
  );
}

/// Bagian satu anggota dalam satu pengeluaran.
///
/// [weight] menyimpan input mentah sesuai [SplitMode]: 1 untuk rata,
/// nominal rupiah untuk nominal, jumlah porsi untuk porsi.
/// [amount] adalah hasil hitungan akhirnya dalam rupiah.
class Share {
  const Share({
    required this.memberId,
    required this.weight,
    required this.amount,
  });

  final String memberId;
  final int weight;
  final int amount;
}

class Expense {
  const Expense({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.payerId,
    required this.category,
    required this.splitMode,
    required this.date,
    required this.shares,
    this.note,
  });

  final String id;
  final String groupId;
  final String title;
  final int amount;
  final String payerId;
  final ExpenseCategory category;
  final SplitMode splitMode;
  final DateTime date;
  final List<Share> shares;
  final String? note;

  int shareOf(String memberId) {
    for (final s in shares) {
      if (s.memberId == memberId) return s.amount;
    }
    return 0;
  }

  Map<String, Object?> toRow() => {
    'id': id,
    'group_id': groupId,
    'title': title,
    'amount': amount,
    'payer_id': payerId,
    'category': category.code,
    'split_mode': splitMode.code,
    'date': date.millisecondsSinceEpoch,
    'note': note,
  };

  factory Expense.fromRow(Map<String, Object?> r, List<Share> shares) =>
      Expense(
        id: r['id'] as String,
        groupId: r['group_id'] as String,
        title: r['title'] as String,
        amount: r['amount'] as int,
        payerId: r['payer_id'] as String,
        category: ExpenseCategory.fromCode(r['category'] as String),
        splitMode: SplitMode.fromCode(r['split_mode'] as String),
        date: DateTime.fromMillisecondsSinceEpoch(r['date'] as int),
        note: r['note'] as String?,
        shares: shares,
      );
}

/// Transfer uang antar-anggota untuk melunasi utang.
class Payment {
  const Payment({
    required this.id,
    required this.groupId,
    required this.fromId,
    required this.toId,
    required this.amount,
    required this.date,
  });

  final String id;
  final String groupId;
  final String fromId;
  final String toId;
  final int amount;
  final DateTime date;

  Map<String, Object?> toRow() => {
    'id': id,
    'group_id': groupId,
    'from_id': fromId,
    'to_id': toId,
    'amount': amount,
    'date': date.millisecondsSinceEpoch,
  };

  factory Payment.fromRow(Map<String, Object?> r) => Payment(
    id: r['id'] as String,
    groupId: r['group_id'] as String,
    fromId: r['from_id'] as String,
    toId: r['to_id'] as String,
    amount: r['amount'] as int,
    date: DateTime.fromMillisecondsSinceEpoch(r['date'] as int),
  );
}
