import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/login_page.dart';
import 'package:flutter_application_1/services/auth_services.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});
  final auth = AuthServices();

  TextEditingController nameController = TextEditingController();

  TextEditingController numberController = TextEditingController();

  final contatcStream = FirebaseFirestore.instance
      .collection('contatcsNumber')
      .where('userid', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              // Call the logout function from AuthServices
              // Assuming you have an instance of AuthServices
              // You might want to pass the context to show SnackBar
              // Example:
              // authServices.logout(context);

              auth.logout(context);

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: contatcStream,
        builder: (context, snapshot) {
          return ListView(
            shrinkWrap: true,
            children: snapshot.data!.docs.map((DocumentSnapshot document) {
              Map<String, dynamic> data =
                  document.data()! as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  title: Text(data['name']),
                  subtitle: Text(data['number']),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          FirebaseFirestore.instance
                              .collection("contatcsNumber")
                              .doc(document.id)
                              .delete();

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Contact was delted")),
                          );
                        },
                        icon: Icon(Icons.delete),
                      ),
                      IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: Text("Update Ur contact"),

                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextField(
                                      controller: nameController,
                                      decoration: InputDecoration(
                                        hintText: "Name...",
                                      ),
                                    ),
                                    TextField(
                                      controller: numberController,
                                      decoration: InputDecoration(
                                        hintText: "Number...",
                                      ),
                                    ),
                                  ],
                                ),

                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      FirebaseFirestore.instance
                                          .collection("contatcsNumber")
                                          .doc(document.id)
                                          .update({
                                            'name': nameController.text,
                                            'number': numberController.text,
                                            'updatedTime':
                                                FieldValue.serverTimestamp(),
                                          });

                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text("Update Sucessfully"),
                                        ),
                                      );
                                    },
                                    child: Text("Save"),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Text("Cancel"),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        icon: Icon(Icons.edit),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text("Store Contacts"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: InputDecoration(labelText: "Name"),
                      controller: nameController,
                    ),
                    TextField(
                      controller: numberController,
                      decoration: InputDecoration(labelText: "Phone Number"),
                    ),
                  ],
                ),

                actions: [
                  TextButton(
                    onPressed: () async {
                      await FirebaseFirestore.instance
                          .collection('contatcsNumber')
                          .add({
                            'number': numberController.text,
                            'name': nameController.text,
                            'createdAt': FieldValue.serverTimestamp(),
                            'userid': FirebaseAuth.instance.currentUser!.uid,
                          });
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Data saved sucessfully")),
                      );
                    },
                    child: Text("Save"),
                  ),

                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text("Cancel"),
                  ),
                ],
              );
            },
          );
        },
        child: Icon(Icons.save_sharp),
      ),
    );
  }
}
