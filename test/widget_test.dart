import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notes_app/main.dart';
import 'package:notes_app/repositories/notes_repository.dart';

void main() {
  late Directory tempDir;
  late Box<Map> notesBox;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp();
    Hive.init(tempDir.path);
    notesBox = await Hive.openBox<Map>('notesBox');
  });

  tearDown(() async {
    await notesBox.close();
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  testWidgets('Notes App berhasil ditampilkan', (tester) async {
    final repository = NotesRepository(notesBox);

    await tester.pumpWidget(MyApp(repository: repository));

    await tester.pumpAndSettle();

    expect(find.text('Catatan Saya'), findsOneWidget);
  });
}
