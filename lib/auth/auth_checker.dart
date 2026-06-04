import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../screens/tracksphere.dart';
import '../student/student_dashboard.dart';
import '../teacher/teacher_dashboard.dart';

class AuthChecker extends StatelessWidget {

  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {

    return StreamBuilder<User?>(

      stream: FirebaseAuth.instance.authStateChanges(),

      builder: (context, snapshot) {

        // Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Not logged in
        if (!snapshot.hasData || snapshot.data == null) {
          return TrackSpherePage();
        }

        // Logged in — check role
        final String email = snapshot.data!.email!;

        return FutureBuilder<DocumentSnapshot>(

          future: FirebaseFirestore.instance
              .collection('teachers')
              .doc(email)
              .get(),

          builder: (context, teacherSnapshot) {

            if (teacherSnapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // Is teacher
            if (teacherSnapshot.hasData && teacherSnapshot.data!.exists) {
              return TeacherDashboardPage();
            }

            // Is student
            return StudentDashboardPage();
          },
        );
      },
    );
  }
}