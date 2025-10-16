import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/login_page.dart';
import 'package:flutter_application_1/services/auth_services.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final auth = AuthServices();

  TextEditingController nameController = TextEditingController();

  TextEditingController numberController = TextEditingController();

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
      body: Center(child: Text("Welcome to Home Page")),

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
                            //  'createdAt': FieldValue.serverTimestamp(),
                          });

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
