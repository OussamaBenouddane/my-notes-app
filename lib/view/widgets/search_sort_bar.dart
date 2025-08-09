import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/notes_controller.dart';

class SearchSortBar extends StatelessWidget {
  const SearchSortBar({super.key});

  @override
  Widget build(BuildContext context) {
    final notesController = Get.find<NotesController>();
    final sortOptions = ["Title", "Creation Date", "Last Modified Date"];

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          // Search Bar
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                hintText: "Search notes...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: notesController.searchNotes,
            ),
          ),
          const SizedBox(width: 8),
          // Sort Dropdown
          Obx(
            () => DropdownButton<String>(
              value: notesController.selectedSort.value,
              onChanged: (value) {
                if (value != null) {
                  notesController.applySort(value);
                }
              },
              items: sortOptions
                  .map((option) => DropdownMenuItem(
                        value: option,
                        child: Text(option),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
