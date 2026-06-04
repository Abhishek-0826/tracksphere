import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CompilerDesignMarksPage extends StatefulWidget {
  const CompilerDesignMarksPage({super.key});

  @override
  State<CompilerDesignMarksPage> createState() =>
      _CompilerDesignMarksPageState();
}

class _CompilerDesignMarksPageState
    extends State<CompilerDesignMarksPage> {

  final String studentEmail =
      FirebaseAuth.instance.currentUser!.email!;

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Color(0xfff5f5f5),

      appBar: AppBar(

        backgroundColor: Colors.indigo,

        title: Text(

          "Compiler Design Marks",

          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body:FutureBuilder<DocumentSnapshot>(

        future: FirebaseFirestore.instance

            .collection('marksheet')

            .doc('Compiler Design')

            .collection('students')

            .doc(studentEmail)

            .get(),

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData ||
              !snapshot.data!.exists) {

            return Center(

              child: Text(

                "No Marks Available",

                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          var data =
              snapshot.data!.data()
                  as Map<String, dynamic>;

          return Padding(

            padding: EdgeInsets.all(20),
            child: SingleChildScrollView(

              child: Column(

              children: [

                buildCard(
                  "CA1",
                  data['ca1'] ?? "0",
                  Colors.blue,
                ),

                buildCard(
                  "CA2",
                  data['ca2'] ?? "0",
                  Colors.orange,
                ),

                buildCard(
                  "Mid Sem",
                  data['mid_sem'] ?? "0",
                  Colors.purple,
                ),

                buildCard(
                  "Final Exam",
                  data['final_exam'] ?? "0",
                  Colors.red,
                ),

                buildCard(
                  "Total",
                  data['total']
                          ?.toString() ??
                      "0",
                  Colors.teal,
                ),

                buildCard(
                  "AVG",
                  data['avg']
                          ?.toString() ??
                      "0",
                  Colors.green,
                ),
              ],
            ),
            )
          );
        },
      ),
    );
  }

  Widget buildCard(
    String title,
    String marks,
    Color color,
  ) {

    return Container(

      margin: EdgeInsets.only(bottom: 15),

      padding: EdgeInsets.all(20),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(20),

        boxShadow: [

          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
          ),
        ],
      ),

      child: Row(

        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,

        children: [

          Text(

            title,

            style: TextStyle(

              fontSize: 18,

              fontWeight: FontWeight.bold,
            ),
          ),

          Container(

            padding: EdgeInsets.symmetric(

              horizontal: 20,
              vertical: 10,
            ),

            decoration: BoxDecoration(

              color: color,

              borderRadius:
                  BorderRadius.circular(12),
            ),

            child: Text(

              marks,

              style: TextStyle(

                color: Colors.white,

                fontWeight: FontWeight.bold,

                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}