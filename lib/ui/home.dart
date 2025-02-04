import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:note_app/service/database_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Home extends StatefulWidget {
  final Function(bool) onThemeChanged;
  const Home({super.key, required this.onThemeChanged});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool _isDarkMode = false;

  Future<void> _loadThemePreferences() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = pref.getBool('isDarkMode') ?? false;
    });
  }

  void _toggleTheme(bool value) async {
    setState(() {
      _isDarkMode = value;
      widget.onThemeChanged(_isDarkMode);
    });
  }

  List<Map<String, dynamic>> _allNotes = [];

  bool _isLoadingNote = true;

  final TextEditingController _noteTitleController = TextEditingController();
  final TextEditingController _noteDescriptionController =
      TextEditingController();

  //reload notes
  void reloadNotes() async {
    final note = await QueryHelper.getAllNotes();
    setState(() {
      _allNotes = note;
      _isLoadingNote = false;
    });
  }

  @override
  void initState() {
    super.initState();
    reloadNotes();
    _loadThemePreferences();
  }

  //add new note
  Future<void> _addNote() async {
    await QueryHelper.createNote(
        _noteTitleController.text, _noteDescriptionController.text);
    reloadNotes();
  }

  //update the note
  Future<void> _updateNote(int id) async {
    await QueryHelper.updateNote(
        id, _noteTitleController.text, _noteDescriptionController.text);
    reloadNotes();
  }

  //delete single note
  Future<void> _deleteNote(int id) async {
    await QueryHelper.deleteNote(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Note has been deleted!'),
      ),
    );
    reloadNotes();
  }

  //delete all notes
  Future<void> _deleteAllNotes() async {
    final noteCount = await QueryHelper.getNoteCount();
    if (noteCount > 0) {
      await QueryHelper.deleteAllNotes();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("All notes have been deleted!"),
          backgroundColor: _isDarkMode ? Colors.grey[600] : Colors.purple,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("No notes to delete"),
          backgroundColor: _isDarkMode ? Colors.grey[600] : Colors.purple,
        ),
      );
    }
    reloadNotes();
  }

  //button to exit the app
  void _exitApp() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Exit App?'),
            content: const Text('Are you sure you want to exit the app?'),
            actions: [
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Cancel'),
              ),
              OutlinedButton(
                onPressed: () {
                  SystemNavigator.pop();
                },
                child: const Text('Exit'),
              ),
            ],
          );
        });
  }

  //method to show bottom sheet to input title and description
  void showBottomSheetContent(int? id) async {
    if (id != null) {
      final currentNote =
          _allNotes.firstWhere((element) => element['id'] == id);
      _noteTitleController.text = currentNote['title'];
      _noteDescriptionController.text = currentNote['description'];
    }
    showModalBottomSheet(
      elevation: 1,
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.only(
                    top: 15,
                    left: 15,
                    right: 15,
                    bottom: MediaQuery.of(context).viewInsets.bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    //input title
                    TextField(
                      controller: _noteTitleController,
                      decoration: const InputDecoration(
                        hintText: 'Note Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    //input description
                    TextField(
                      controller: _noteDescriptionController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                          hintText: "Description",
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    //add or update button
                    Center(
                      child: OutlinedButton(
                        onPressed: () async {
                          if (id == null) {
                            await _addNote();
                          }
                          if (id != null) {
                            await _updateNote(id);
                          }
                          _noteTitleController.text = "";
                          _noteDescriptionController.text = "";
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          id == null ? "Add Note" : "Update Note",
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w300),
                        ),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        //notes app title
        title: const Text(
          'Notes App',
          style:
              TextStyle(fontFamily: 'IndieFlower', fontWeight: FontWeight.bold),
        ),
        actions: [
          //delete button
          TextButton(
            onPressed: () {
              _deleteAllNotes();
            },
            child: const Text(
              'Delete All',
              style: TextStyle(
                fontSize: 16,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          //exit button
          IconButton(
            onPressed: () {
              _exitApp();
            },
            icon: const Icon(Icons.exit_to_app),
          ),
          //dark mode switch
          Transform.scale(
            scale: 0.9,
            child: Switch(
                value: _isDarkMode,
                onChanged: (value) {
                  _toggleTheme(value);
                }),
          )
        ],
      ),
      body: _isLoadingNote
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView.builder(
              itemCount: _allNotes.length,
              itemBuilder: (context, index) => Card(
                elevation: 5,
                margin: const EdgeInsets.all(15),
                child: ListTile(
                  //note title, edit icon and delete icon
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          //note title
                          child: Text(
                            _allNotes[index]['title'],
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'IndieFlower'),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          //edit icon
                          IconButton(
                            onPressed: () {
                              showBottomSheetContent(_allNotes[index]['id']);
                            },
                            icon: const Icon(Icons.edit),
                          ),
                          //delete icon
                          IconButton(
                            onPressed: () {
                              _deleteNote(_allNotes[index]['id']);
                            },
                            icon: const Icon(Icons.delete),
                          ),
                        ],
                      ),
                    ],
                  ),
                  //show descrption
                  subtitle: Text(
                    _allNotes[index]['description'],
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showBottomSheetContent(null);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
