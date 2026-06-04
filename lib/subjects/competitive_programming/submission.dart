import 'package:flutter/material.dart';

class CompetitiveProgrammingSubmissionPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Competitive Programming Submission"),
        backgroundColor: Colors.indigo,
      ),

      body: Center(
        child: Text(
          "Competitive Programming Submission Page",
        ),
      ),
    );
  }
}