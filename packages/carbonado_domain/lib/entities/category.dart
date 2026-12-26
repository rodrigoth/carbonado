// ---------------------------------------------------------------------------
// Category entity
// ---------------------------------------------------------------------------

enum CategoryType {
  income,
  debt,
  expense,
  saving;

  int remainingCents({required int plannedCents, required int realCents}) =>
      this == income ? realCents - plannedCents : plannedCents - realCents;
}

class Category {
  static const String systemEnvelopeId = 'system_envelope';
  static const int defaultIconCode = 0xe0e0;
  static const int defaultColorValue = 0xFF000000;
  static const int nameMaxLength = 30;
  static const int noteMaxLength = 30;

  final String id;
  final String name;
  final int iconCode;
  final int colorValue;
  final String note;
  final bool isRecurrent;
  final bool isSystem;
  final CategoryType type;
  final bool archived;
  final bool deleted;

  const Category({
    required this.id,
    required this.name,
    this.iconCode = defaultIconCode,
    this.colorValue = defaultColorValue,
    this.note = '',
    this.isRecurrent = false,
    this.isSystem = false,
    required this.type,
    this.archived = false,
    this.deleted = false,
  });

  static int compareByTypeThenName(Category a, Category b) {
    final byType = a.type.index.compareTo(b.type.index);
    return byType != 0 ? byType : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  @override
  bool operator ==(Object other) => other is Category && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon_code': iconCode,
    'color_value': colorValue,
    'note': note,
    'is_recurrent': isRecurrent ? 1 : 0,
    'is_system': isSystem ? 1 : 0,
    'type': type.index,
    'archived': archived ? 1 : 0,
    'deleted': deleted ? 1 : 0,
  };

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as String,
    name: json['name'] as String,
    iconCode: (json['icon_code'] as num?)?.toInt() ?? defaultIconCode,
    colorValue: (json['color_value'] as num?)?.toInt() ?? defaultColorValue,
    note: json['note'] as String? ?? '',
    isRecurrent: ((json['is_recurrent'] as num?)?.toInt() ?? 0) == 1,
    isSystem: ((json['is_system'] as num?)?.toInt() ?? 0) == 1,
    type: CategoryType.values[(json['type'] as num?)?.toInt() ?? 0],
    archived: ((json['archived'] as num?)?.toInt() ?? 0) == 1,
    deleted: ((json['deleted'] as num?)?.toInt() ?? 0) == 1,
  );

  Category copyWith({
    String? id,
    String? name,
    int? iconCode,
    int? colorValue,
    String? note,
    bool? isRecurrent,
    bool? isSystem,
    CategoryType? type,
    bool? archived,
    bool? deleted,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    iconCode: iconCode ?? this.iconCode,
    colorValue: colorValue ?? this.colorValue,
    note: note ?? this.note,
    isRecurrent: isRecurrent ?? this.isRecurrent,
    isSystem: isSystem ?? this.isSystem,
    type: type ?? this.type,
    archived: archived ?? this.archived,
    deleted: deleted ?? this.deleted,
  );
}
