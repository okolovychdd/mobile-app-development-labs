/// Стан мережевого з'єднання пристрою.
///
/// Абстракція навмисно не залежить від `connectivity_plus`: екрани та тести
/// працюють із цим контрактом, а конкретна реалізація підставляється у
/// [AppDependencies] (Dependency Inversion).
abstract interface class ConnectivityMonitor {
  /// Поточний стан «є інтернет / немає інтернету».
  Future<bool> checkOnline();

  /// Потік змін стану мережі. Підписки обов'язково скасовувати у `dispose`.
  Stream<bool> get onStatusChanged;
}
