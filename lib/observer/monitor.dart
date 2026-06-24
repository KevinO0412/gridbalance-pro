typedef Observer = void Function(String msg);

class MonitorEstabilizacion {
  final List<Observer> _observers = [];

  void add(Observer o) {
    _observers.add(o);
  }

  void notify(String msg) {
    for (final o in _observers) {
      o(msg);
    }
  }
}
