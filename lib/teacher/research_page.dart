import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class ResearchPage extends StatefulWidget {

  final String subjectName;

  const ResearchPage({

    super.key,

    required this.subjectName,
  });

  @override
  State<ResearchPage> createState() =>
      _ResearchPageState();
}

class _ResearchPageState
    extends State<ResearchPage> {

  int totalStudents = 0;

  int submittedStudents = 0;

  int pendingStudents = 0;

  @override
  void initState() {

    super.initState();

    loadData();
  }

  Future<void> loadData() async {

    /// TOTAL STUDENTS
    var students =
        await FirebaseFirestore.instance

            .collection('students')

            .get();

    totalStudents =
        students.docs.length;

    /// SUBMISSIONS
    var submissions =
        await FirebaseFirestore.instance

            .collection('submissions')

            .doc(widget.subjectName)

            .get();

    submittedStudents =
        submissions.data()?.length ?? 0;

    pendingStudents =
        totalStudents -
            submittedStudents;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: Text(
          "${widget.subjectName} Research",
        ),

        backgroundColor: Colors.indigo,
      ),

      body: Padding(

        padding:
            const EdgeInsets.all(20),

        child: Column(

          children: [

            Card(

              child: ListTile(

                leading: Icon(
                  Icons.people,
                ),

                title: Text(
                  "Total Students",
                ),

                trailing: Text(
                  totalStudents.toString(),
                ),
              ),
            ),

            SizedBox(height: 15),

            Card(

              child: ListTile(

                leading: Icon(
                  Icons.check_circle,
                  color: Colors.green,
                ),

                title: Text(
                  "Submitted",
                ),

                trailing: Text(
                  submittedStudents
                      .toString(),
                ),
              ),
            ),

            SizedBox(height: 15),

            Card(

              child: ListTile(

                leading: Icon(
                  Icons.pending,
                  color: Colors.orange,
                ),

                title: Text(
                  "Pending",
                ),

                trailing: Text(
                  pendingStudents
                      .toString(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}