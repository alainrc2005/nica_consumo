import 'package:flutter_test/flutter_test.dart';
import 'package:nica_consumo/core/constants/form_keys.dart';
import 'package:nica_consumo/data/database_helper.dart';
import 'package:nica_consumo/data/models/article_mark.dart';
import 'package:nica_consumo/data/repositories/guide_repository.dart';
import 'package:nica_consumo/data/repositories/law_repository.dart';
import 'package:nica_consumo/data/repositories/letter_repository.dart';
import 'package:nica_consumo/data/repositories/marks_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Pruebas de integración de las dos bases SQLite (estática y de usuario)
/// usando el motor SQLite real mediante `sqflite_common_ffi`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DatabaseHelper helper;
  late LawRepository lawRepo;
  late GuideRepository guideRepo;
  late MarksRepository marksRepo;
  late LetterRepository letterRepo;

  Future<void> deleteDatabases() async {
    final dir = await databaseFactory.getDatabasesPath();
    await databaseFactory.deleteDatabase(p.join(dir, DatabaseHelper.staticDbName));
    await databaseFactory.deleteDatabase(p.join(dir, DatabaseHelper.userDbName));
  }

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    helper = DatabaseHelper.instance;
    await deleteDatabases();
    await helper.init();
    lawRepo = LawRepository(helper);
    guideRepo = GuideRepository(helper);
    marksRepo = MarksRepository(helper);
    letterRepo = LetterRepository(helper);
  });

  tearDownAll(() async {
    await deleteDatabases();
  });

  test('la base estática se siembra con la ley completa y FTS4 operativo', () async {
    expect(await helper.verifyFts(), isTrue);

    final structure = await lawRepo.getLawStructure();
    expect(structure, hasLength(4));
    expect(structure.fold<int>(0, (sum, title) => sum + title.chapters.length), 17);
    expect(structure.fold<int>(0, (sum, title) => sum + title.articleCount), 138);

    final all = await lawRepo.getAllArticles();
    expect(all, hasLength(138));
    expect(all.first.number, 1);
    expect(all.last.number, 138);

    final art84 = await lawRepo.getArticleByNumber(84);
    expect(art84, isNotNull);
    expect(art84!.title, 'De los servicios básicos');
    expect(art84.content, contains('servicios básicos'));
    expect(art84.cleanQuote, contains('Artículo 84'));
    expect(art84.cleanQuote, contains('Ley N.º 842'));

    final byNumbers = await lawRepo.getArticlesByNumbers([100, 84, 999]);
    expect(byNumbers.map((article) => article.number).toList(), [84, 100]);
  });

  test('la búsqueda FTS4 encuentra artículos por palabra y por número', () async {
    final energia = await lawRepo.searchArticles('energia');
    expect(energia, isNotEmpty);
    expect(energia.any((article) => article.number == 84), isTrue);

    final tarjeta = await lawRepo.searchArticles('tarjeta');
    expect(tarjeta, isNotEmpty);
    expect(tarjeta.any((article) => article.number == 66), isTrue);

    final publicidad = await lawRepo.searchArticles('publicidad');
    expect(publicidad, isNotEmpty);
    expect(publicidad.any((article) => article.number == 18), isTrue);

    final explicit = await lawRepo.searchArticles('Artículo 100');
    expect(explicit, hasLength(1));
    expect(explicit.single.number, 100);

    final explicitShort = await lawRepo.searchArticles('art. 84');
    expect(explicitShort, hasLength(1));
    expect(explicitShort.single.title, 'De los servicios básicos');

    expect(await lawRepo.searchArticles('la de'), isEmpty);
    expect(await lawRepo.searchArticles('!!!'), isEmpty);
    expect(await lawRepo.searchArticles('art. 999'), isEmpty);
    expect(await lawRepo.searchArticles('xyzxyz'), isEmpty);
  });

  test('las guías se siembran y se buscan por tema o palabra clave', () async {
    final guides = await guideRepo.getAllGuides();
    expect(guides, hasLength(6));
    expect(
      guides.map((guide) => guide.id).toList(),
      ['energia', 'agua', 'telecom', 'garantia', 'financiero', 'comercio'],
    );
    for (final guide in guides) {
      expect(guide.legalRefs, isNotEmpty);
      expect(guide.steps, isNotEmpty);
      expect(guide.templateId, isNotEmpty);
    }

    final garantia = await guideRepo.searchGuides('garantia');
    expect(garantia.any((guide) => guide.id == 'garantia'), isTrue);

    final tarjeta = await guideRepo.searchGuides('tarjeta');
    expect(tarjeta.any((guide) => guide.id == 'financiero'), isTrue);

    expect(await guideRepo.searchGuides('la de'), isEmpty);
  });

  test('marcas de usuario: favorito, resaltado y nota se guardan y eliminan', () async {
    final now = DateTime(2026, 12, 25, 12);
    await marksRepo.upsertMark(
      ArticleMark(
        articleNumber: 84,
        highlightColor: 'blue',
        isFavorite: true,
        note: 'Citar en el reclamo de energía.',
        updatedAt: now,
      ),
    );
    await marksRepo.upsertMark(
      ArticleMark(
        articleNumber: 100,
        highlightColor: 'sage',
        isFavorite: false,
        note: null,
        updatedAt: now.add(const Duration(minutes: 1)),
      ),
    );

    var marks = await marksRepo.getAllMarks();
    expect(marks, hasLength(2));
    final mark84 = marks.firstWhere((mark) => mark.articleNumber == 84);
    expect(mark84.highlightColor, 'blue');
    expect(mark84.isFavorite, isTrue);
    expect(mark84.note, 'Citar en el reclamo de energía.');

    // Reemplazo por la misma clave primaria.
    await marksRepo.upsertMark(
      ArticleMark(
        articleNumber: 84,
        highlightColor: 'amber',
        isFavorite: false,
        note: null,
        updatedAt: now.add(const Duration(minutes: 2)),
      ),
    );
    marks = await marksRepo.getAllMarks();
    expect(marks, hasLength(2));
    final updated84 = marks.firstWhere((mark) => mark.articleNumber == 84);
    expect(updated84.highlightColor, 'amber');
    expect(updated84.isFavorite, isFalse);
    expect(updated84.note, isNull);

    await marksRepo.deleteMark(84);
    await marksRepo.deleteMark(100);
    expect(await marksRepo.getAllMarks(), isEmpty);
  });

  test('borradores de cartas: crear, actualizar, listar y eliminar', () async {
    final id = await letterRepo.insertDraft(
      templateId: 'energia',
      title: 'Reclamo de energía eléctrica · Ana Pérez',
      formData: const {
        LetterFormKeys.nombre: 'Ana Pérez',
        LetterFormKeys.ciudad: 'Managua',
      },
    );
    expect(id, greaterThan(0));

    var drafts = await letterRepo.getAllDrafts();
    expect(drafts, hasLength(1));
    expect(drafts.single.id, id);
    expect(drafts.single.formData[LetterFormKeys.nombre], 'Ana Pérez');
    expect(drafts.single.formData[LetterFormKeys.ciudad], 'Managua');

    await letterRepo.updateDraft(
      id: id,
      templateId: 'agua',
      title: 'Reclamo de agua potable · Ana Pérez',
      formData: const {
        LetterFormKeys.nombre: 'Ana Pérez',
        LetterFormKeys.ciudad: 'León',
        LetterFormKeys.moneda: 'USD',
      },
    );
    drafts = await letterRepo.getAllDrafts();
    expect(drafts, hasLength(1));
    expect(drafts.single.templateId, 'agua');
    expect(drafts.single.title, 'Reclamo de agua potable · Ana Pérez');
    expect(drafts.single.formData[LetterFormKeys.ciudad], 'León');
    expect(drafts.single.formData[LetterFormKeys.moneda], 'USD');

    final secondId = await letterRepo.insertDraft(
      templateId: 'general',
      title: 'Reclamo general · Sin nombre',
      formData: const {},
    );
    drafts = await letterRepo.getAllDrafts();
    expect(drafts, hasLength(2));
    expect(drafts.map((draft) => draft.id).toSet(), {id, secondId});

    await letterRepo.deleteDraft(secondId);
    drafts = await letterRepo.getAllDrafts();
    expect(drafts, hasLength(1));
    expect(drafts.single.id, id);
  });
}
