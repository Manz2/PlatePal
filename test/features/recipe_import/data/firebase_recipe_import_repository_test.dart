import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/recipe_import/data/firebase_recipe_import_repository.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';

import '../../../helpers/image_fakes.dart';
import '../../../helpers/recording_logger.dart';

class _Functions extends Mock implements FirebaseFunctions {}

class _Callable extends Mock implements HttpsCallable {}

class _Result extends Mock implements HttpsCallableResult<Object?> {}

void main() {
  late Directory temporary;
  late FakeRemoteImages remote;
  late FakeImageCompressor compressor;
  late RecordingLogger logger;
  late _Callable callable;
  late _Functions functions;
  late FirebaseRecipeImportRepository repository;

  setUp(() {
    temporary = Directory.systemTemp.createTempSync('import_test');
    remote = FakeRemoteImages();
    compressor = FakeImageCompressor();
    logger = RecordingLogger();
    callable = _Callable();
    functions = _Functions();
    when(() => functions.httpsCallable(any(), options: any(named: 'options')))
        .thenReturn(callable);
    repository = FirebaseRecipeImportRepository(
      uid: 'a',
      functions: functions,
      compressor: compressor,
      remote: remote,
      logger: logger,
      temporaryDirectory: () async => temporary,
      newId: () => 'id',
    );
  });
  tearDown(() => temporary.deleteSync(recursive: true));

  void answer(Object? data) {
    final result = _Result();
    when(() => result.data).thenReturn(data);
    when(() => callable.call<Object?>(any<Object?>()))
        .thenAnswer((_) async => result);
  }

  void fail(String code, [String? reason]) {
    when(() => callable.call<Object?>(any<Object?>())).thenThrow(
      FirebaseFunctionsException(
        code: code,
        message: code,
        details: reason == null ? null : {'reason': reason},
      ),
    );
  }

  const photos = ImportSource.photos(['eins', 'zwei']);
  final link = ImportSource.link(Uri.parse('https://example.com/rezept'));
  const paths = ['users/a/imports/id/0.jpg', 'users/a/imports/id/1.jpg'];

  test('Fotos: verkleinern, hochladen, aufrufen', () async {
    answer({'title': 'Suppe'});
    final recipe = await repository.import(photos);
    expect(recipe.title, 'Suppe');
    expect(remote.files, {paths[0]: 'eins@1600', paths[1]: 'zwei@1600'});
    verify(() => callable.call<Object?>({'imagePaths': paths})).called(1);
    final options =
        verify(
              () => functions.httpsCallable(
                'recipeImport',
                options: captureAny(named: 'options'),
              ),
            ).captured.single
            as HttpsCallableOptions;
    expect(options.timeout, const Duration(seconds: 70));
    expect(remote.deleted, isEmpty, reason: 'das macht die Function');
    expect(temporary.listSync(), isEmpty);
  });

  test('Link geht ohne Upload', () async {
    answer({'title': 'Suppe'});
    await repository.import(link);
    verify(() => callable.call<Object?>({'url': 'https://example.com/rezept'}))
        .called(1);
    expect(remote.uploads, isEmpty);
  });

  test('scheitert ein Upload, verschwinden die anderen wieder', () async {
    remote.failures[paths[1]] = const Failure.network();
    await expectLater(
      repository.import(photos),
      throwsA(const Failure.network()),
    );
    await pumpEventQueue();
    expect(remote.files, isEmpty);
    expect(temporary.listSync(), isEmpty);
    verifyNever(() => callable.call<Object?>(any<Object?>()));
  });

  test('scheitert der Aufruf, bleibt auch nichts liegen', () async {
    fail('unavailable');
    await expectLater(
      repository.import(photos),
      throwsA(const Failure.network()),
    );
    await pumpEventQueue();
    expect(remote.files, isEmpty);
  });

  test('zu viele oder keine Fotos sind ein Programmierfehler', () async {
    for (final count in [0, 6]) {
      await expectLater(
        repository.import(ImportSource.photos(List.filled(count, 'x'))),
        throwsA(isA<UnexpectedFailure>()),
      );
    }
  });

  const quota = Failure.recipeImport(ImportFailureReason.quotaExceeded);
  const noRecipe = Failure.recipeImport(ImportFailureReason.noRecipe);
  const unreachable = Failure.recipeImport(ImportFailureReason.pageUnreachable);
  const unavailable = Failure.recipeImport(ImportFailureReason.unavailable);
  const codes = <(String, String?), Failure>{
    ('unauthenticated', null): Failure.permission(),
    ('invalid-argument', null): unreachable,
    ('resource-exhausted', 'quota'): quota,
    ('resource-exhausted', null): unavailable,
    ('not-found', 'no_recipe'): noRecipe,
    ('not-found', null): unavailable,
    ('failed-precondition', 'page_unreachable'): unreachable,
    ('unavailable', 'model'): unavailable,
    ('unavailable', null): Failure.network(),
    ('unknown', null): Failure.network(),
    ('deadline-exceeded', null): unavailable,
    ('internal', null): unavailable,
  };
  for (final MapEntry(key: (code, reason), value: failure) in codes.entries) {
    test('$code ${reason ?? ''}', () async {
      fail(code, reason);
      await expectLater(repository.import(link), throwsA(failure));
    });
  }

  test('unlesbare Antwort wird gemeldet', () async {
    answer('kein Objekt');
    await expectLater(repository.import(link), throwsA(unavailable));
    expect(logger.errors, hasLength(1));
  });
}
