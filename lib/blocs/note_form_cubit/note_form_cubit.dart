import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/note.dart';

class NoteFormCubit extends Cubit<Note> {
  NoteFormCubit([Note? note])
    : super(note ?? Note(title: '', content: '', createdAt: DateTime.now()));

  void updateTitle(String title) {
    emit(state.copyWith(title: title));
  }

  void updateContent(String content) {
    emit(state.copyWith(content: content));
  }
}
