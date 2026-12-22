import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'failure.dart';

/// Wiederholt gescheiterte Provider nur bei fehlendem Netz.
///
/// Riverpod wiederholt sonst jeden Fehler fast 40 Sekunden lang und meldet
/// solange „lädt“; Seiten zeigten den Fehler und „Nochmal“ erst danach.
Duration? retryWhenOffline(int retryCount, Object error) =>
    error is NetworkFailure
    ? ProviderContainer.defaultRetry(retryCount, error)
    : null;
