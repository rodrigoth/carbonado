import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/category_stats.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

enum CategorySort { name, monthlyAverage, lastUsed }

class CategoriesController extends ChangeNotifier {
  CategoriesController({required this.pageId, required this.pageNavController});

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final String pageId;
  final PageNavController pageNavController;
  final CategoryService _categoryService = GetIt.instance<CategoryService>();
  final ScrollController scrollController = ScrollController();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<Category> _categories = const [];
  Map<String, CategoryStats> _stats = const {};
  String _query = '';
  CategorySort _sort = CategorySort.name;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  CategorySort get sort => _sort;

  List<Category> ofType(CategoryType type) =>
      _categories
          .where((category) => category.type == type && !category.archived && _matches(category))
          .toList()
        ..sort(_compare);

  List<Category> get archived =>
      _categories.where((category) => category.archived && _matches(category)).toList()..sort(_compare);

  CategoryStats statsOf(Category category) => _stats[category.id] ?? CategoryStats(categoryId: category.id);

  int yearTotalOf(CategoryType type) => _categories
      .where((category) => category.type == type)
      .fold(0, (sum, category) => sum + statsOf(category).yearCents);

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void init() {
    reload();
    pageNavController.pageId.addListener(_onPageShow);
  }

  @override
  void dispose() {
    _disposed = true;
    pageNavController.pageId.removeListener(_onPageShow);
    scrollController.dispose();
    super.dispose();
  }

  void reload() {
    if (_disposed) return;

    final now = DateTime.now();
    _categories = _categoryService.listUserCategories();
    _stats = {
      for (final stats in _categoryService.stats(BudgetMonth(year: now.year, month: now.month).toString()).data ?? const [])
        stats.categoryId: stats,
    };
    notifyListeners();
  }

  void _onPageShow() {
    if (pageNavController.pageId.value != pageId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void search(String query) {
    _query = query.trim().toLowerCase();
    notifyListeners();
  }

  void selectSort(CategorySort sort) {
    _sort = sort;
    notifyListeners();
  }

  OpResult<Category> create({
    required String name,
    required CategoryType type,
    required bool isRecurrent,
    required IconData icon,
    required Color color,
    required String note,
  }) => _reloadAfter(
    _categoryService.create(
      name: name,
      type: type.name,
      isRecurrent: isRecurrent,
      iconCode: icon.codePoint,
      colorValue: color.toARGB32(),
      note: note,
    ),
  );

  OpResult<Category> update(
    Category category, {
    required String name,
    required bool isRecurrent,
    required IconData icon,
    required Color color,
    required String note,
  }) => _reloadAfter(
    _categoryService.update(
      category.id,
      name: name,
      isRecurrent: isRecurrent,
      iconCode: icon.codePoint,
      colorValue: color.toARGB32(),
      note: note,
    ),
  );

  OpResult<Category> archive(Category category) => _reloadAfter(_categoryService.archive(category.id));

  OpResult<Category> restore(Category category) => _reloadAfter(_categoryService.restore(category.id));

  OpResult<void> delete(Category category) => _reloadAfter(_categoryService.delete(category.id));

  bool _matches(Category category) =>
      _query.isEmpty || category.name.toLowerCase().contains(_query) || category.note.toLowerCase().contains(_query);

  int _compare(Category a, Category b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    final bySort = switch (_sort) {
      CategorySort.name => 0,
      CategorySort.monthlyAverage =>
        (statsOf(b).monthlyAverageCents ?? 0).compareTo(statsOf(a).monthlyAverageCents ?? 0),
      CategorySort.lastUsed => (statsOf(b).lastUsedMs ?? 0).compareTo(statsOf(a).lastUsedMs ?? 0),
    };

    return bySort != 0 ? bySort : byName;
  }

  OpResult<T> _reloadAfter<T>(OpResult<T> result) {
    if (result.ok) reload();

    return result;
  }
}
