import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notes_app/services/firestore.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {

  final Firestoreservice firestoreservice =Firestoreservice();

  TextEditingController getcontroller = TextEditingController();
  
  void opennotebox({String? docid, String? existingText}) {
    if (existingText != null) {
      getcontroller.text = existingText;
    } else {
      getcontroller.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: getcontroller,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        actions: [
          ElevatedButton(
            onPressed: () {
              if (docid == null) {
                firestoreservice.addNote(getcontroller.text);
              } else {
                firestoreservice.Updatenote(docid, getcontroller.text);
              }
              getcontroller.clear();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
            ),
            child: Text(docid == null ? "add" : "update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("CRUD"),
        backgroundColor: Colors.blue,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: opennotebox,
        child: Icon(Icons.add),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreservice.Getnotestream(),
        builder: (context, snapshots) {
          if (snapshots.hasError) {
            return Center(child: Text('Error: ${snapshots.error}'));
          }

          if (!snapshots.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final List notelist = snapshots.data!.docs;

          return ListView.builder(
            itemCount: notelist.length,
            itemBuilder: (context, index) {
              final DocumentSnapshot document = notelist[index];
              final Map<String, dynamic> data = document.data() as Map<String, dynamic>;
              final String notetext = data['note'] ?? '';

              return ListTile(
                title: Text(notetext),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => opennotebox(docid: document.id, existingText: notetext),
                      icon: Icon(Icons.settings),
                    ),
                    IconButton(
                      onPressed: () => firestoreservice.deletenotes(document.id),
                      icon: Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
       
       );
  }
}
