import 'package:carbonado_gui/dto/transactions_filter.dart';
import 'package:carbonado_ui/navigation/page_navigator.dart';

// ---------------------------------------------------------------------------
// Transactions navigator
// ---------------------------------------------------------------------------

class TransactionsNavigator {
  final PageNavigator pageNavigator;
  final String pageId;

  TransactionsFilter? _pending;

  TransactionsNavigator({required this.pageNavigator, required this.pageId});

  void open(TransactionsFilter filter) {
    _pending = filter;
    pageNavigator.goTo(pageId);
  }

  TransactionsFilter? takePending() {
    final pending = _pending;
    _pending = null;

    return pending;
  }
}
