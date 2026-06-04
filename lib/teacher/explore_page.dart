import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class ExplorePage extends StatefulWidget {

  final String subjectName;
  final String activityId;

  const ExplorePage({
    super.key,
    required this.subjectName,
    required this.activityId,
  });

  @override
  State<ExplorePage> createState() =>
      _ExplorePageState();
}

class _ExplorePageState
    extends State<ExplorePage> {

  /// OPEN PDF
  Future<void> openPDF(
      String url) async {

    try {

      final Uri uri =
          Uri.parse(url);

      if (await canLaunchUrl(uri)) {

        await launchUrl(

          uri,

          mode:
              LaunchMode.externalApplication,
        );
      }

      else {

        ScaffoldMessenger.of(context)
            .showSnackBar(

          SnackBar(

            content: Text(
              "Cannot Open PDF",
            ),
          ),
        );
      }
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

  /// SAVE MARKS
  Future<void> saveMarks(

      String studentEmail,
      String marks) async {

    try {

      /// UPDATE SUBMISSION
      await FirebaseFirestore.instance

          .collection('submissions')

          .doc(widget.subjectName)

          .collection(widget.activityId)

          .doc(studentEmail)

          .update({

        'marks': marks,
      });

      /// GET STUDENT DATA
      final studentDoc =
          await FirebaseFirestore.instance

              .collection('students')

              .doc(studentEmail)

              .get();

      String studentName =
          studentDoc.data()?['name'] ??
              "Unknown";

      String rollNo =
          studentDoc.data()?['roll_no'] ??
              "N/A";

      /// SAVE TO MARKSHEET
      await FirebaseFirestore.instance

          .collection('marksheet')

          .doc(widget.subjectName)

          .collection('students')

          .doc(studentEmail)

          .set({

        'student_email':
            studentEmail,

        'student_name':
            studentName,

        'roll_no':
            rollNo,

        'subject':
            widget.subjectName,

        'ca1':
            marks,

        'updated_at':
            FieldValue.serverTimestamp(),
      },

          SetOptions(
            merge: true,
          ));

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(

          backgroundColor:
              Colors.green,

          content: Text(
            "Marks Saved Successfully",
          ),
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

      backgroundColor:
          Color(0xfff5f5f5),

      appBar: AppBar(

        backgroundColor:
            Colors.indigo,

        title: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            Text(

              "Student Submissions",

              style: TextStyle(

                fontSize: 18,

                fontWeight:
                    FontWeight.bold,

                color: Colors.white,
              ),
            ),

            Text(

              widget.subjectName,

              style: TextStyle(

                fontSize: 12,

                color:
                    Colors.white70,
              ),
            ),
          ],
        ),
      ),

      body:
          StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore
            .instance

            .collection('submissions')

            .doc(widget.subjectName)

            .collection(
                widget.activityId)

            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return Center(

              child:
                  CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {

            return Center(

              child: Column(

                mainAxisAlignment:
                    MainAxisAlignment
                        .center,

                children: [

                  Icon(

                    Icons.inbox,

                    size: 70,

                    color: Colors.grey,
                  ),

                  SizedBox(height: 15),

                  Text(

                    "No Submissions Yet",

                    style: TextStyle(

                      fontSize: 18,

                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          var docs =
              snapshot.data!.docs;

          return ListView.builder(

            itemCount: docs.length,

            itemBuilder:
                (context, index) {

              var data =
                  docs[index].data()
                      as Map<String,
                          dynamic>;

              String studentEmail =

                  data['student_email']
                          ?.toString() ??

                      'Unknown';

              String studentName =

                  data['student_name']
                          ?.toString() ??

                      'No Name';

              String rollNo =

                  data['roll_no']
                          ?.toString() ??

                      'N/A';

              String pdfUrl =

                  data['pdf_url']
                          ?.toString() ??

                      '';

              String topic =

                  data['topic']
                          ?.toString() ??

                      '';

              String status =

                  data['status']
                          ?.toString() ??

                      'Submitted';

              String existingMarks =

                  data['marks']
                          ?.toString() ??

                      '';

              TextEditingController
                  marksController =

                  TextEditingController(
                text: existingMarks,
              );

              return Card(

                margin:
                    EdgeInsets.all(15),

                elevation: 5,

                shape:
                    RoundedRectangleBorder(

                  borderRadius:
                      BorderRadius.circular(
                          15),
                ),

                child: Padding(

                  padding:
                      EdgeInsets.all(15),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      /// TOP ROW
                      Row(

                        children: [

                          CircleAvatar(

                            radius: 25,

                            backgroundColor:
                                Colors.indigo,

                            child: Text(

                              studentName[0]
                                  .toUpperCase(),

                              style: TextStyle(

                                color:
                                    Colors.white,

                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),

                          SizedBox(width: 12),

                          Expanded(

                            child: Column(

                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                Text(

                                  studentName,

                                  style:
                                      TextStyle(

                                    fontSize:
                                        18,

                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),

                                SizedBox(
                                    height: 5),

                                Text(

                                  "Roll No: $rollNo",

                                  style:
                                      TextStyle(

                                    color:
                                        Colors.grey,
                                  ),
                                ),

                                SizedBox(
                                    height: 5),

                                Text(

                                  studentEmail,

                                  style:
                                      TextStyle(

                                    color:
                                        Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(

                            padding:
                                EdgeInsets.symmetric(

                              horizontal: 12,

                              vertical: 6,
                            ),

                            decoration:
                                BoxDecoration(

                              color:
                                  Colors.green,

                              borderRadius:
                                  BorderRadius.circular(
                                      10),
                            ),

                            child: Text(

                              status,

                              style:
                                  TextStyle(

                                color:
                                    Colors.white,

                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 15),

                      /// TOPIC
                      if (topic.isNotEmpty)

                        Container(

                          padding:
                              EdgeInsets.all(12),

                          decoration:
                              BoxDecoration(

                            color: Colors
                                .grey.shade100,

                            borderRadius:
                                BorderRadius.circular(
                                    10),
                          ),

                          child: Row(

                            children: [

                              Icon(
                                Icons.topic,
                                color:
                                    Colors.indigo,
                              ),

                              SizedBox(width: 10),

                              Expanded(

                                child: Text(

                                  topic,

                                  style:
                                      TextStyle(

                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: 20),

                      /// VIEW PDF BUTTON
                      SizedBox(

                        width:
                            double.infinity,

                        height: 50,

                        child:
                            ElevatedButton.icon(

                          style:
                              ElevatedButton.styleFrom(

                            backgroundColor:
                                Colors.red,

                            shape:
                                RoundedRectangleBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                      12),
                            ),
                          ),

                          onPressed:
                              pdfUrl.isEmpty

                                  ? null

                                  : () {

                                      openPDF(
                                          pdfUrl);
                                    },

                          icon: Icon(

                            Icons
                                .picture_as_pdf,

                            color:
                                Colors.white,
                          ),

                          label: Text(

                            "View PDF",

                            style:
                                TextStyle(

                              color:
                                  Colors.white,

                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 20),

                      /// MARKS FIELD
                      TextField(

                        controller:
                            marksController,

                        keyboardType:
                            TextInputType
                                .number,

                        decoration:
                            InputDecoration(

                          labelText:
                              "Enter Marks",

                          border:
                              OutlineInputBorder(

                            borderRadius:
                                BorderRadius.circular(
                                    12),
                          ),
                        ),
                      ),

                      SizedBox(height: 15),

                      /// SAVE BUTTON
                      SizedBox(

                        width:
                            double.infinity,

                        height: 50,

                        child:
                            ElevatedButton.icon(

                          style:
                              ElevatedButton.styleFrom(

                            backgroundColor:
                                Colors.green,

                            shape:
                                RoundedRectangleBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                      12),
                            ),
                          ),

                          onPressed: () {

                            saveMarks(

                              studentEmail,

                              marksController
                                  .text,
                            );
                          },

                          icon: Icon(

                            Icons.save,

                            color:
                                Colors.white,
                          ),

                          label: Text(

                            "Save Marks",

                            style:
                                TextStyle(

                              color:
                                  Colors.white,

                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}