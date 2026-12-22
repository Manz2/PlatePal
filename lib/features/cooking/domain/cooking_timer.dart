import 'package:freezed_annotation/freezed_annotation.dart';

part 'cooking_timer.freezed.dart';

/// Der laufende oder abgelaufene Timer.
@freezed
abstract class CookingTimer with _$CookingTimer {
  const factory CookingTimer({
    required DateTime endsAt,

    /// Verbleibende Zeit, auf ganze Sekunden aufgerundet.
    required Duration remaining,
  }) = _CookingTimer;

  const CookingTimer._();

  bool get isOver => remaining == Duration.zero;
}
