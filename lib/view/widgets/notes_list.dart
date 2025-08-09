import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/notes_controller.dart';
import 'note_tile.dart';

class NotesList extends StatelessWidget {
  const NotesList({super.key});

  @override
  Widget build(BuildContext context) {
    final notesController = Get.find<NotesController>();

    return Obx(() {
      if (notesController.filteredNotes.isEmpty) {
        return const Center(child: Text("No notes found"));
      }
      return ListView.builder(
        itemCount: notesController.filteredNotes.length,
        itemBuilder: (context, index) {
          final note = notesController.filteredNotes[index];
          return NoteTile(note: note);
        },
      );
    });
  }
}
