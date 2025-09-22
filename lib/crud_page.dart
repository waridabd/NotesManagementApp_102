// ignore_for_file: use_key_in_widget_constructors, library_private_types_in_public_api



import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CrudPage extends StatefulWidget { 
  @override
  _CrudPageState createState() => _CrudPageState(); 
}

class _CrudPageState extends State<CrudPage> {
  final supabase = Supabase.instance.client;
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  
  Future<List<Map<String, dynamic>>> _fetchNotes() {
    return supabase
        .from('notes')
        .select()
        .eq('user_id', supabase.auth.currentUser!.id)
        .order('created_at', ascending: false);
  }

  
  Future<void> _addNote() async {
    final userId = supabase.auth.currentUser!.id;
    final title = titleController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      _snack("Title and content cannot be empty");
      return;
    }

    try {
      await supabase.from('notes').insert({
        'user_id': userId,
        'title': title,
        'content': content,
      });
      titleController.clear();
      contentController.clear();
      setState(() {}); 
      _snack("Note added");
    } catch (e) {
      _snack("Add failed: $e");
    }
  }

  
  Future<void> _updateNote(String id, String oldTitle, String oldContent) async {
    final updated = await _showEditDialog(oldTitle, oldContent);
    if (updated == null) return;

    try {
      await supabase
          .from('notes')
          .update({'title': updated['title'], 'content': updated['content']})
          .eq('id', id);

      setState(() {}); 
      _snack("Note updated");
    } catch (e) {
      _snack("Update failed: $e");
    }
  }


  Future<void> _deleteNote(String id) async {
    try {
      await supabase.from('notes').delete().eq('id', id);
      setState(() {}); 
      _snack("Note deleted");
    } catch (e) {
      _snack("Delete failed: $e");
    }
  }

  
  Future<Map<String, String>?> _showEditDialog(
      String oldTitle, String oldContent) async {
    final editTitle = TextEditingController(text: oldTitle);
    final editContent = TextEditingController(text: oldContent);

    return showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Edit Note"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: editTitle,
                decoration: const InputDecoration(labelText: "Title")),
            const SizedBox(height: 10),
            TextField(
                controller: editContent,
                decoration: const InputDecoration(labelText: "Content")),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                'title': editTitle.text.trim(),
                'content': editContent.text.trim(),
              });
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], 
      appBar: AppBar(
        title: const Text("My Notes"),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16), 
        child: Column(
          children: [
            
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: "Title",
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: contentController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Content",
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 14),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text("Add Note"),
                      onPressed: _addNote,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _fetchNotes(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(color: Colors.teal));
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }

                  final notes = snapshot.data ?? [];
                  if (notes.isEmpty) {
                    return const Center(
                        child: Text("No notes yet",
                            style: TextStyle(color: Colors.black54)));
                  }

                  return ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      final id = note['id'] as String;
                      final title = (note['title'] ?? "").toString();
                      final content = (note['content'] ?? "").toString();

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            title,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(content),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.blueAccent),
                                onPressed: () =>
                                    _updateNote(id, title, content),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.redAccent),
                                onPressed: () => _deleteNote(id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
