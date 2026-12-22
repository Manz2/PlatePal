import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_picking.dart';

class _MockPicker extends Mock implements ImagePicker {}

void main() {
  late _MockPicker picker;
  late DeviceImagePicking picking;

  setUpAll(() => registerFallbackValue(ImageSource.camera));
  setUp(() {
    picker = _MockPicker();
    picking = DeviceImagePicking(picker);
  });

  void answerPick(Future<XFile?> Function(Invocation) answer) => when(
    () => picker.pickImage(
      source: any(named: 'source'),
      maxWidth: any(named: 'maxWidth'),
      maxHeight: any(named: 'maxHeight'),
    ),
  ).thenAnswer(answer);

  test('Abbrechen liefert null', () async {
    answerPick((_) async => null);
    expect(await picking.takePhoto(), isNull);
  });

  test('ein einzelnes freies Bild kommt aus der einfachen Auswahl', () async {
    answerPick((_) async => XFile('/a.jpg'));
    expect(await picking.pickImages(limit: 1), ['/a.jpg']);
  });

  test('mehr Bilder als erlaubt werden abgeschnitten', () async {
    when(
      () => picker.pickMultiImage(
        limit: any(named: 'limit'),
        maxWidth: any(named: 'maxWidth'),
        maxHeight: any(named: 'maxHeight'),
      ),
    ).thenAnswer((_) async => [for (var i = 0; i < 4; i++) XFile('/$i.jpg')]);
    expect(await picking.pickImages(limit: 2), ['/0.jpg', '/1.jpg']);
  });

  test('fehlende Erlaubnis wird zum Berechtigungsfehler', () async {
    answerPick((_) => throw PlatformException(code: 'camera_access_denied'));
    await expectLater(picking.takePhoto(), throwsA(const Failure.permission()));
    answerPick((_) => throw PlatformException(code: 'boom'));
    await expectLater(picking.takePhoto(), throwsA(isA<UnexpectedFailure>()));
  });
}
