import 'package:flutter/material.dart';
import '../services/supabase_client.dart';

class NotePage extends StatefulWidget {
  const NotePage({super.key});

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  final _controller = TextEditingController();
  final supabase = SupabaseService.client;

  
  Future<void> addNote() async {
    final user = supabase.auth.currentUser;
    if (_controller.text.trim().isEmpty || user == null) return;

    try {
      await supabase.from('Notes').insert({
        'Body': _controller.text.trim(), 
        'User_id': user.id,              
      });

      _controller.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error adding note: $e")),
      );
    }
  }

  
  Future<void> deleteNote(dynamic id) async {
    try {
      await supabase.from('Notes').delete().eq('id', id);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting note: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please login first")),
      );
    }

    final stream = supabase
        .from('Notes')
        .stream(primaryKey: ['id'])
        .eq('User_id', user.id); 

    return Scaffold(
      appBar: AppBar(title: const Text("Notes")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration:
                        const InputDecoration(labelText: "Add Note"),
                  ),
                ),
                IconButton(
                  onPressed: addNote,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                final notes = snapshot.data!;
                if (notes.isEmpty) {
                  return const Center(child: Text("No notes yet"));
                }

                return ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 15),
                      child: ListTile(
                        title: Text(note['Body']), 
                        trailing: IconButton(
                          icon: const Icon(Icons.delete,
                              color: Colors.red),
                          onPressed: () =>
                              deleteNote(note['id']),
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
    );
  }
}

