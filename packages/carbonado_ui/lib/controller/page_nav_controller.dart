import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/navigation/page_navigator.dart';

class PageNavController implements PageNavigator {
  final PageController pageController = PageController();

  final ValueNotifier<String?> pageId = ValueNotifier<String?>(null);

  @override
  void goTo(String newPageId) {
    pageId.value = newPageId;
  }

  void dispose() {
    pageController.dispose();
    pageId.dispose();
  }
}
