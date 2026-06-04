import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'teacher_dashboard.dart';

class TeacherLoginPage extends StatefulWidget {

  @override
  State<TeacherLoginPage> createState() =>
      _TeacherLoginPageState();
}

class _TeacherLoginPageState
    extends State<TeacherLoginPage> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final FirebaseAuth auth = FirebaseAuth.instance;

  Future<void> loginTeacher() async {

    try {

      /// Firebase Authentication
      UserCredential userCredential =
          await auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String email =
          userCredential.user!.email.toString();

      /// CHECK TEACHER COLLECTION
      DocumentSnapshot teacherData =
          await FirebaseFirestore.instance
              .collection("teachers")
              .doc(email)
              .get();

      if (teacherData.exists) {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Teacher Login Successful",
            ),
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TeacherDashboardPage(),
          ),
        );

      } else {

        /// NOT TEACHER
        await auth.signOut();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Access Denied. Not Registered Teacher",
            ),
          ),
        );
      }

    } on FirebaseAuthException catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message.toString(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Teacher Login"),
        backgroundColor: Colors.deepPurple,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            SizedBox(height: 50),

            Icon(
              Icons.person_outline,
              size: 100,
              color: Colors.deepPurple,
            ),

            SizedBox(height: 30),

            TextField(
              controller: emailController,

              decoration: InputDecoration(
                labelText: "Teacher Email",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),

            SizedBox(height: 20),

            TextField(
              controller: passwordController,
              obscureText: true,

              decoration: InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),

            SizedBox(height: 30),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: Colors.deepPurple,
              ),

              onPressed: loginTeacher,

              child: Text(
                "Login",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black
                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}