import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/note.dart';
import '../../repositories/notes_repository.dart';

// EVENTS

abstract class NotesListEvent extends Equatable {
  const NotesListEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotes extends NotesListEvent {}

class AddNote extends NotesListEvent {
  final Note note;

  const AddNote(this.note);

  @override
  List<Object?> get props => [note];
}

class UpdateNote extends NotesListEvent {
  final Note note;

  const UpdateNote(this.note);

  @override
  List<Object?> get props => [note];
}

class DeleteNote extends NotesListEvent {
  final String id;

  const DeleteNote(this.id);

  @override
  List<Object?> get props => [id];
}

// STATES

abstract class NotesListState extends Equatable {
  const NotesListState();

  @override
  List<Object?> get props => [];
}

class NotesListLoading extends NotesListState {}

class NotesListLoaded extends NotesListState {
  final List<Note> notes;

  const NotesListLoaded(this.notes);

  @override
  List<Object?> get props => [notes];
}

class NotesListError extends NotesListState {
  final String message;

  const NotesListError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLOC

class NotesListBloc extends Bloc<NotesListEvent, NotesListState> {
  final NotesRepository repository;

  NotesListBloc(this.repository) : super(NotesListLoading()) {
    on<LoadNotes>((event, emit) async {
      try {
        emit(NotesListLoaded(repository.getAllNotes()));
      } catch (e) {
        emit(NotesListError(e.toString()));
      }
    });

    on<AddNote>((event, emit) async {
      try {
        await repository.saveNote(event.note);
        emit(NotesListLoaded(repository.getAllNotes()));
      } catch (e) {
        emit(NotesListError(e.toString()));
      }
    });

    on<UpdateNote>((event, emit) async {
      try {
        await repository.saveNote(event.note);
        emit(NotesListLoaded(repository.getAllNotes()));
      } catch (e) {
        emit(NotesListError(e.toString()));
      }
    });

    on<DeleteNote>((event, emit) async {
      try {
        await repository.deleteNote(event.id);
        emit(NotesListLoaded(repository.getAllNotes()));
      } catch (e) {
        emit(NotesListError(e.toString()));
      }
    });
  }
}
