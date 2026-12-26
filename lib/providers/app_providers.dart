import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_helper.dart';
import '../data/models/draft_letter.dart';
import '../data/models/guide.dart';
import '../data/models/law_models.dart';
import '../data/repositories/guide_repository.dart';
import '../data/repositories/law_repository.dart';
import '../data/repositories/letter_repository.dart';
import '../data/repositories/marks_repository.dart';
import 'marks_provider.dart';
import 'settings_provider.dart';

/// Dependencias inyectadas desde `main()` mediante `ProviderScope.overrides`.
final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences debe inyectarse en main()');
});

final dbHelperProvider = Provider<DatabaseHelper>((ref) {
  throw UnimplementedError('DatabaseHelper debe inyectarse en main()');
});

final lawRepositoryProvider = Provider<LawRepository>((ref) {
  return LawRepository(ref.watch(dbHelperProvider));
});

final guideRepositoryProvider = Provider<GuideRepository>((ref) {
  return GuideRepository(ref.watch(dbHelperProvider));
});

final marksRepositoryProvider = Provider<MarksRepository>((ref) {
  return MarksRepository(ref.watch(dbHelperProvider));
});

final letterRepositoryProvider = Provider<LetterRepository>((ref) {
  return LetterRepository(ref.watch(dbHelperProvider));
});

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(sharedPrefsProvider));
});

final marksProvider = StateNotifierProvider<MarksNotifier, MarksState>((ref) {
  return MarksNotifier(ref.watch(marksRepositoryProvider));
});

final allArticlesProvider = FutureProvider<List<Article>>((ref) {
  return ref.watch(lawRepositoryProvider).getAllArticles();
});

final lawStructureProvider = FutureProvider<List<LawTitle>>((ref) {
  return ref.watch(lawRepositoryProvider).getLawStructure();
});

final guidesProvider = FutureProvider<List<Guide>>((ref) {
  return ref.watch(guideRepositoryProvider).getAllGuides();
});

final draftsProvider = FutureProvider<List<DraftLetter>>((ref) {
  return ref.watch(letterRepositoryProvider).getAllDrafts();
});

/// Índice número de artículo → artículo, derivado de [allArticlesProvider].
final articleIndexProvider = Provider<Map<int, Article>>((ref) {
  final async = ref.watch(allArticlesProvider);
  return async.maybeWhen(
    data: (articles) => {for (final article in articles) article.number: article},
    orElse: () => const <int, Article>{},
  );
});

/// Pestaña activa de la barra inferior (0 = Guías … 4 = Guardados).
final selectedTabProvider = StateProvider<int>((ref) => 0);

/// Solicitud para abrir el generador de cartas con una plantilla concreta.
final letterTemplateRequestProvider = StateProvider<String?>((ref) => null);

/// Verifica FTS4 una sola vez (se usa en pruebas manuales/diagnóstico).
final ftsReadyProvider = FutureProvider<bool>((ref) {
  return ref.watch(dbHelperProvider).verifyFts();
});

/// Atajo para saber si la base está lista sin exponer sqflite en la UI.
Future<void> openDatabases() => DatabaseHelper.instance.init();
