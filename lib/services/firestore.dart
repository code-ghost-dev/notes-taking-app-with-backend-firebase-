import 'package:cloud_firestore/cloud_firestore.dart';

class Firestoreservice {
 //get notes 
 final CollectionReference notes = 
 FirebaseFirestore.instance.collection('notes');

//create notes 
Future<void> addNote(String note){

  return notes.add({

    'note':note,
    'timestamp':Timestamp.now()

  });

}


Stream<QuerySnapshot> Getnotestream(){
  
  final  notestream = notes.orderBy('timestamp',descending: true).snapshots();

  return notestream ;
  
  }


  Future<void> Updatenote(String docid,String newnotes ){

    return notes.doc(docid).update({
      'notes':newnotes,
      'timestamp': Timestamp.now(),
    });

  }


  Future<void>deletenotes(String docid){

    return notes.doc(docid).delete();
  }



}
