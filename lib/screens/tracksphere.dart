import 'package:flutter/material.dart';

import '../student/student_login.dart';
import '../teacher/teacher_login.dart';

class TrackSpherePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Icon(
                Icons.school,
                size: 100,
                color: Colors.indigo,
              ),

              SizedBox(height: 20),

              Text(
                "TrackSphere",
                style: TextStyle(
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),

              SizedBox(height: 10),

             

              SizedBox(height: 40),

              /// Student Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 55),
                  backgroundColor: Colors.indigo,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StudentLoginPage(),
                    ),
                  );
                },
                child: Text(
                  "Student",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black
                    ),
                ),
              ),

              SizedBox(height: 20,),

              /// Teacher Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 55),
                  backgroundColor: Colors.deepPurple,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TeacherLoginPage(),
                    ),
                  );
                },
                child: Text(
                  "Teacher",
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
      ),
    );
  }
}