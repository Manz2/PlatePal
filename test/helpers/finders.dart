import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/shared/widgets/buttons.dart';

/// Runder Knopf nach seinem Namen für Screenreader.
Finder findIconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is RoundIconButton && widget.label == label,
  description: 'Knopf „$label“',
);
