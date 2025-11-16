import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'edit_note_screen.dart';
import '../models/note.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> notes = [];
  final noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> loadNotes() async {
    try {
      final loadedNotes = await DBHelper.instance.getNotes();
      setState(() {
        notes = loadedNotes;
      });
    } catch (e) {
      print("Erreur lors du chargement des notes: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors du chargement des notes"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void addNote() async {
    if (noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Veuillez entrer une note")),
      );
      return;
    }
    
    try {
      final note = Note(
        title: noteController.text.trim(),
        content: "",
        date: DateTime.now().toString(),
      );
      
      await DBHelper.instance.insertNote(note);
      noteController.clear();
      await loadNotes();
      
      // Message de confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Note ajoutée avec succès"),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors de l'ajout: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void deleteNote(int id) async {
    await DBHelper.instance.deleteNote(id);
    loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header bleu avec flèche retour et "To do list"
          Container(
            width: double.infinity,
            height: 100,
            color: Colors.blue,
            padding: EdgeInsets.only(top: 40, left: 20, right: 20),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => LoginScreen()),
                    );
                  },
                ),
                Expanded(
                  child: Text(
                    "To do list",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(width: 48), // Espace pour équilibrer avec la flèche
              ],
            ),
          ),
          
          // Champ de saisie pour ajouter une note
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      hintText: "Ajouter une note",
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue),
                      ),
                    ),
                    onSubmitted: (_) => addNote(),
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.add, color: Colors.white, size: 24),
                    onPressed: addNote,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          
          // Liste des tâches
          Expanded(
            child: notes.isEmpty
                ? Center(
                    child: Text(
                      "Aucune tâche",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    itemCount: notes.length,
                    itemBuilder: (_, index) {
                      final n = notes[index];
                      return Container(
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // Texte de la tâche
                              Expanded(
                                child: Text(
                                  n.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              
                              // Boutons d'action
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Bouton édition (crayon)
                                  IconButton(
                                    icon: Icon(Icons.edit, color: Colors.black),
                                    onPressed: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => EditNoteScreen(note: n),
                                        ),
                                      );
                                      loadNotes();
                                    },
                                  ),
                                  
                                  // Bouton suppression (poubelle)
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.black),
                                    onPressed: () => deleteNote(n.id!),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
