/// Versionsnummer wie `3.0.1`, ohne Build- und Vorabkennung.
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, [this.minor = 0, this.patch = 0]);

  /// Liest auch `3`, `v3.1` und `3.1.0+45`; sonst `null`.
  static AppVersion? tryParse(String text) {
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    int part(int group) => int.parse(match[group] ?? '0');
    return AppVersion(part(1), part(2), part(3));
  }

  static final _pattern = RegExp(
    r'^v?(\d{1,9})(?:\.(\d{1,9}))?(?:\.(\d{1,9}))?(?:[+-].*)?$',
  );

  final int major;
  final int minor;
  final int patch;

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  bool operator <(AppVersion other) => compareTo(other) < 0;

  @override
  String toString() => '$major.$minor.$patch';
}
