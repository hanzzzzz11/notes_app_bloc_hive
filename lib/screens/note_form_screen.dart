import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/note_form_cubit/note_form_cubit.dart';
import '../blocs/notes_list_bloc/notes_list_bloc.dart';

class NoteFormScreen extends StatefulWidget {
  const NoteFormScreen({super.key});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final note = context.read<NoteFormCubit>().state;

    _titleController = TextEditingController(text: note.title);
    _contentController = TextEditingController(text: note.content);
  }

  void _saveNote() {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    final cubit = context.read<NoteFormCubit>();

    cubit.updateTitle(_titleController.text.trim());
    cubit.updateContent(_contentController.text.trim());

    final note = cubit.state;

    setState(() {
      _isSaving = true;
    });

    context.read<NotesListBloc>().add(
      note.id == null ? AddNote(note) : UpdateNote(note),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = context.read<NoteFormCubit>().state.id != null;

    return BlocListener<NotesListBloc, NotesListState>(
      listener: (context, state) {
        if (state is NotesListLoaded && _isSaving) {
          Navigator.pop(context);
        }

        if (state is NotesListError) {
          setState(() {
            _isSaving = false;
          });

          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Edit Catatan' : 'Catatan Baru'),
          actions: [
            IconButton(
              onPressed: _isSaving ? null : _saveNote,
              icon: const Icon(Icons.save),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Catatan',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    cubitUpdateTitle(context, value);
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: TextFormField(
                    controller: _contentController,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(
                      labelText: 'Isi Catatan',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      cubitUpdateContent(context, value);
                    },
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Isi catatan tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void cubitUpdateTitle(BuildContext context, String value) {
    context.read<NoteFormCubit>().updateTitle(value);
  }

  void cubitUpdateContent(BuildContext context, String value) {
    context.read<NoteFormCubit>().updateContent(value);
  }
}
