typedef Listener = void Function();

class PlatformNotifier {
  final List<Listener> _listeners = [];

  void addListener(Listener listener) {
    if (!_listeners.contains(listener)) {
      _listeners.add(listener);
    }
  }

  void removeListener(Listener listener) {
    _listeners.remove(listener);
  }

  void notifyListeners() {
    for (final listener in List<Listener>.from(_listeners)) {
      listener();
    }
  }

  void dispose() {
    _listeners.clear();
  }
}
