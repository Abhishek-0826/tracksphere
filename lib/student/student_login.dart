import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'student_dashboard.dart';

class StudentLoginPage extends StatefulWidget {
  const StudentLoginPage({super.key});

  @override
  State<StudentLoginPage> createState() =>
      _StudentLoginPageState();
}

class _StudentLoginPageState
    extends State<StudentLoginPage> {

  final TextEditingController
      nameController =
          TextEditingController();

  final TextEditingController
      rollNoController =
          TextEditingController();

  final TextEditingController
      emailController =
          TextEditingController();

  final TextEditingController
      passwordController =
          TextEditingController();

  bool isLogin = true;

  Future<void> authenticate() async {

    try {

      UserCredential userCredential;

      if (isLogin) {

        userCredential =
            await FirebaseAuth.instance

                .signInWithEmailAndPassword(

          email:
              emailController.text.trim(),

          password:
              passwordController.text.trim(),
        );
      }

      else {

        userCredential =
            await FirebaseAuth.instance

                .createUserWithEmailAndPassword(

          email:
              emailController.text.trim(),

          password:
              passwordController.text.trim(),
        );

        await FirebaseFirestore.instance
            .collection('students')
            .doc(userCredential.user!.uid)
            .set({

          'name': nameController.text,

          'email': emailController.text,

          'roll_no':
              rollNoController.text,

          'role': 'student',
        });
      }

      Navigator.pushReplacement(

        context,

        MaterialPageRoute(

          builder: (_) =>
              StudentDashboardPage(),
        ),
      );
    }

    catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Student Login"),
      ),

      body: Padding(

        padding:
            const EdgeInsets.all(20),

        child: Column(

          children: [

            if (!isLogin)
              TextField(

                controller:
                    nameController,

                decoration:
                    InputDecoration(
                  labelText:
                      "Student Name",
                ),
              ),

            SizedBox(height: 15),

            if (!isLogin)
              TextField(

                controller:
                    rollNoController,

                decoration:
                    InputDecoration(
                  labelText:
                      "Roll Number",
                ),
              ),

            SizedBox(height: 15),

            TextField(

              controller:
                  emailController,

              decoration:
                  InputDecoration(
                labelText: "Email",
              ),
            ),

            SizedBox(height: 15),

            TextField(

              controller:
                  passwordController,

              obscureText: true,

              decoration:
                  InputDecoration(
                labelText:
                    "Password",
              ),
            ),

            SizedBox(height: 30),

            SizedBox(

              width: double.infinity,

              height: 50,

              child: ElevatedButton(

                onPressed: authenticate,

                child: Text(

                  isLogin
                      ? "Login"
                      : "Register",
                ),
              ),
            ),

            SizedBox(height: 15),

            TextButton(

              onPressed: () {

                setState(() {

                  isLogin = !isLogin;
                });
              },

              child: Text(

                isLogin
                    ? "Create Account"
                    : "Already Have Account",
              ),
            ),
          ],
        ),
      ),
    );
  }
}