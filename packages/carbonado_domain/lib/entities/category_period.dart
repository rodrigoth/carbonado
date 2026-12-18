// ---------------------------------------------------------------------------
// Category period entity
// ---------------------------------------------------------------------------

class CategoryPeriod {
  final String id;
  final String categoryId;
  final int month;
  final int year;
  final int plannedCents;
  final bool deleted;

  const CategoryPeriod({
    required this.id,
    required this.categoryId,
    required this.month,
    required this.year,
    required this.plannedCents,
    this.deleted = false,
  });

  @override
  bool operator ==(Object other) => other is CategoryPeriod && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() => {
    'id': id,
    'category_id': categoryId,
    'month': month,
    'year': year,
    'planned_cents': plannedCents,
    'deleted': deleted ? 1 : 0,
  };

  factory CategoryPeriod.fromJson(Map<String, dynamic> json) => CategoryPeriod(
    id: json['id'] as String,
    categoryId: json['category_id'] as String,
    month: (json['month'] as num).toInt(),
    year: (json['year'] as num).toInt(),
    plannedCents: (json['planned_cents'] as num).toInt(),
    deleted: ((json['deleted'] as num?)?.toInt() ?? 0) == 1,
  );

  CategoryPeriod copyWith({String? id, String? categoryId, int? month, int? year, int? plannedCents, bool? deleted}) =>
      CategoryPeriod(
        id: id ?? this.id,
        categoryId: categoryId ?? this.categoryId,
        month: month ?? this.month,
        year: year ?? this.year,
        plannedCents: plannedCents ?? this.plannedCents,
        deleted: deleted ?? this.deleted,
      );
}
