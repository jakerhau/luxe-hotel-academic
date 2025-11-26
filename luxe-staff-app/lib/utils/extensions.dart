// ============================================
// LUXE STAFF APP - String Extensions
// ============================================

extension StringExtensions on String {
  /// Capitalize first letter
  /// Example: "hello" => "Hello"
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalize each word
  /// Example: "hello world" => "Hello World"
  String capitalizeEachWord() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize()).join(' ');
  }

  /// Check if string is empty or whitespace
  bool get isBlank => trim().isEmpty;

  /// Check if string is not empty and not whitespace
  bool get isNotBlank => !isBlank;

  /// Truncate string to max length with ellipsis
  String truncateWithEllipsis(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }

  /// Remove whitespace
  String removeWhitespace() {
    return replaceAll(RegExp(r'\s+'), '');
  }

  /// Check if string contains only digits
  bool get isNumeric {
    if (isEmpty) return false;
    return double.tryParse(this) != null;
  }

  /// Convert to slug
  /// Example: "Hello World" => "hello-world"
  String toSlug() {
    return toLowerCase()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'[-\s]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  /// Add prefix if not exists
  String addPrefixIfNotExists(String prefix) {
    if (startsWith(prefix)) return this;
    return '$prefix$this';
  }

  /// Add suffix if not exists
  String addSuffixIfNotExists(String suffix) {
    if (endsWith(suffix)) return this;
    return '$this$suffix';
  }
}

extension ListExtensions<T> on List<T> {
  /// Safely get element at index
  T? getAtIndex(int index) {
    try {
      return this[index];
    } catch (e) {
      return null;
    }
  }

  /// Check if list contains any element matching predicate
  bool containsWhere(bool Function(T) test) {
    return any(test);
  }

  /// Get first element or default
  T? firstOrNull() {
    if (isEmpty) return null;
    return first;
  }

  /// Get last element or default
  T? lastOrNull() {
    if (isEmpty) return null;
    return last;
  }
}

extension MapExtensions<K, V> on Map<K, V> {
  /// Get value with key or default
  V? getOrDefault(K key, V? defaultValue) {
    return containsKey(key) ? this[key] : defaultValue;
  }

  /// Check if map contains any key
  bool hasKeys(List<K> keys) {
    return keys.every((key) => containsKey(key));
  }
}

extension DateTimeExtensions on DateTime {
  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Get days between this date and another date
  int daysUntil(DateTime other) {
    return difference(other).inDays.abs();
  }

  /// Check if date is in the past
  bool get isPast => isBefore(DateTime.now());

  /// Check if date is in the future
  bool get isFuture => isAfter(DateTime.now());

  /// Add months to date
  DateTime addMonths(int months) {
    final newMonth = month + months;
    var newYear = year;
    if (newMonth > 12) {
      newYear += (newMonth - 1) ~/ 12;
    }
    return DateTime(newYear, ((newMonth - 1) % 12) + 1, day);
  }
}
