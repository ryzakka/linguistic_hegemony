import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../simulation/domain/country.dart';

/// Keadaan "melayang di atas negara" saat pemain menyeret tombol sayap.
@immutable
class WingHover {
  final String countryId;
  final String countryName;
  final bool ok;
  final String message;
  const WingHover({
    required this.countryId,
    required this.countryName,
    required this.ok,
    required this.message,
  });

  @override
  bool operator ==(Object other) =>
      other is WingHover &&
      other.countryId == countryId &&
      other.ok == ok &&
      other.message == message;

  @override
  int get hashCode => Object.hash(countryId, ok, message);
}

/// Jembatan antara peta dan widget di luarnya (tombol seret sayap).
class WorldMapController {
  Country? Function(Offset globalPosition)? _resolver;

  /// Negara yang sedang dibidik saat menyeret (null = tidak membidik).
  final ValueNotifier<WingHover?> wingHover = ValueNotifier<WingHover?>(null);

  void Function(Country, {bool city})? _focus;
  void focus(Country c, {bool city = false}) => _focus?.call(c, city: city);
  void attach(
    Country? Function(Offset) resolver,
    void Function(Country, {bool city}) focus,
  ) {
    _resolver = resolver;
    _focus = focus;
  }

  void detach(Country? Function(Offset) resolver) {
    if (_resolver == resolver) {
      _resolver = null;
      _focus = null;
    }
  }

  /// Negara di bawah koordinat layar [globalPosition] (null jika tidak ada).
  Country? countryAtGlobal(Offset globalPosition) =>
      _resolver?.call(globalPosition);

  /// Perbarui sorotan hanya bila isinya berubah, supaya peta & kartu bidik
  /// tidak dibangun ulang di setiap gerakan jari.
  void setHover(WingHover? value) {
    if (wingHover.value != value) wingHover.value = value;
  }

  void clearHover() => setHover(null);

  void dispose() => wingHover.dispose();
}

final worldMapControllerProvider = Provider<WorldMapController>((ref) {
  final c = WorldMapController();
  ref.onDispose(c.dispose);
  return c;
});
