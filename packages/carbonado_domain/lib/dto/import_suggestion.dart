// ---------------------------------------------------------------------------
// Category or transfer account suggested for an imported row
// ---------------------------------------------------------------------------

class ImportSuggestion {
  final String? categoryId;
  final String? transferAccountId;

  const ImportSuggestion({this.categoryId, this.transferAccountId});

  @override
  bool operator ==(Object other) =>
      other is ImportSuggestion && other.categoryId == categoryId && other.transferAccountId == transferAccountId;

  @override
  int get hashCode => Object.hash(categoryId, transferAccountId);
}
