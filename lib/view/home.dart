import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:notes_app/controllers/theme_controller.dart';
import 'package:notes_app/controllers/notes_controller.dart';
import 'widgets/search_sort_bar.dart';
import 'widgets/notes_list.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final notesController = Get.find<NotesController>();

    return Obx(
      () => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (notesController.isSelectionMode.value) {
            notesController.exitSelectionMode();
            return;
          }
          return;
        },
        child: Scaffold(
          appBar:
              notesController.isSelectionMode.value
                  ? _buildSelectionAppBar(notesController)
                  : _buildNormalAppBar(themeController),
          body: Column(
            children: [
              if (!notesController.isSelectionMode.value) const SearchSortBar(),
              const Expanded(child: NotesList()),
            ],
          ),
          floatingActionButton:
              notesController.isSelectionMode.value
                  ? null
                  : FloatingActionButton(
                    backgroundColor: const Color.fromARGB(255, 117, 179, 209),
                    onPressed: () {
                      Get.toNamed("/makenote");
                    },
                    child: const Icon(
                      Icons.note_add,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
        ),
      ),
    );
  }

  AppBar _buildNormalAppBar(ThemeController themeController) {
    return AppBar(
      title: const Text("My Notes"),
      actions: [
        Obx(
          () => IconButton(
            onPressed: themeController.toggleTheme,
            icon:
                themeController.isDarkMode.value
                    ? const Icon(Icons.light_mode)
                    : const Icon(Icons.dark_mode),
          ),
        ),
      ],
    );
  }

  AppBar _buildSelectionAppBar(NotesController notesController) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => notesController.exitSelectionMode(),
      ),
      title: Obx(() => Text("${notesController.selectedCount} selected")),
      actions: [
        Obx(
          () => TextButton(
            onPressed: () {
              if (notesController.areAllVisibleNotesSelected) {
                notesController.unselectAllNotes();
              } else {
                notesController.selectAllNotes();
              }
            },
            child: Text(
              notesController.areAllVisibleNotesSelected
                  ? "Unselect All"
                  : "Select All",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
        Obx(
          () => IconButton(
            icon: const Icon(Icons.delete),
            onPressed:
                notesController.selectedCount > 0
                    ? () => _showDeleteConfirmation(notesController)
                    : null,
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(NotesController notesController) {
    if (notesController.selectedCount == 0) return;

    Get.dialog(
      AlertDialog(
        title: const Text("Delete Notes"),
        content: Text(
          "Are you sure you want to delete ${notesController.selectedCount} note(s)? This action cannot be undone.",
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              notesController.deleteSelectedNotes();
              Get.back();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
