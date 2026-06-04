import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CompilerDesignSubmissionPage extends StatefulWidget {
  const CompilerDesignSubmissionPage({super.key});

  @override
  State<CompilerDesignSubmissionPage> createState() =>
      _CompilerDesignSubmissionPageState();
}

class _CompilerDesignSubmissionPageState
    extends State<CompilerDesignSubmissionPage> {

  bool isUploading = false;

  /// CLOUDINARY DETAILS
  final String cloudName = "dezd5aemw";

  final String uploadPreset = "student_pdf_upload";

  /// CURRENT STUDENT EMAIL
  final String studentEmail =
      FirebaseAuth.instance.currentUser!.email!;

  /// CHECK IF ALREADY SUBMITTED
  Future<bool> isSubmitted(
      String activityId) async {

    final doc = await FirebaseFirestore.instance

        .collection('submissions')

        .doc('Compiler Design')

        .collection(activityId)

        .doc(studentEmail)

        .get();

    return doc.exists;
  }

  /// UPLOAD PDF
  Future<void> uploadPDF(

      String activityId,
      String topic) async {

    try {

      /// PICK PDF
      FilePickerResult? result =
          await FilePicker.platform.pickFiles(

        type: FileType.custom,

        allowedExtensions: ['pdf'],

        withData: true,
      );

      if (result == null) return;

      setState(() {
        isUploading = true;
      });

      Uint8List fileBytes =
          result.files.first.bytes!;

      String fileName =
          result.files.first.name;

      /// CLOUDINARY URL
      String url =
        "https://api.cloudinary.com/v1_1/dezd5aemw/raw/upload";

      /// REQUEST
      var request = http.MultipartRequest(

        'POST',

        Uri.parse(url),
      );

      request.fields['upload_preset'] =
          uploadPreset;

      request.files.add(

        http.MultipartFile.fromBytes(

          'file',

          fileBytes,

          filename: fileName,
        ),
      );

      /// SEND REQUEST
      var response =
          await request.send();

      /// RESPONSE
      var responseData =
          await response.stream.bytesToString();

      var data =
          jsonDecode(responseData);

      /// PDF URL
      String pdfUrl =
          data['secure_url'];

      /// SAVE IN FIRESTORE
      await FirebaseFirestore.instance

          .collection('submissions')

          .doc('Compiler Design')

          .collection(activityId)

          .doc(studentEmail)

          .set({

        'student_email': studentEmail,

        'topic': topic,

        'pdf_url': pdfUrl,

        'status': 'Submitted',

        'submitted_at':
            FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(

          content: Text(
            "PDF Uploaded Successfully",
          ),
        ),
      );

      setState(() {});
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

    setState(() {
      isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: Text(
          "Compiler Design Submission",
        ),

        backgroundColor: Colors.indigo,
      ),

      body: StreamBuilder(

        stream: FirebaseFirestore.instance

            .collection('ca_activities')

            .doc('Compiler Design')

            .collection('activities')

            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {

            return Center(
              child: CircularProgressIndicator(),
            );
          }

          var docs =
              snapshot.data!.docs;

          /// NO DATA
          if (docs.isEmpty) {

            return Center(

              child: Text(
                "No CA Activities Added",
              ),
            );
          }

          return ListView.builder(

            itemCount: docs.length,

            itemBuilder: (context, index) {

              var data = docs[index];

              String activityId =
                  data.id;

              return FutureBuilder<bool>(

                future:
                    isSubmitted(activityId),

                builder: (context, submitSnapshot) {

                  bool submitted =
                      submitSnapshot.data ??
                          false;

                  return Card(

                    margin: EdgeInsets.all(15),

                    elevation: 5,

                    shape: RoundedRectangleBorder(

                      borderRadius:
                          BorderRadius.circular(15),
                    ),

                    child: Padding(

                      padding:
                          const EdgeInsets.all(15),

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          /// TOPIC
                          Text(

                            data['topic'],

                            style: TextStyle(

                              fontSize: 22,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 10),

                          /// DESCRIPTION
                          Text(
                            data['description'],
                          ),

                          SizedBox(height: 15),

                          /// DEADLINE
                          Text(

                            "Deadline: ${data['deadline']}",

                            style: TextStyle(

                              color: Colors.red,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 20),

                          /// STATUS
                          Container(

                            padding:
                                EdgeInsets.symmetric(

                              horizontal: 15,
                              vertical: 8,
                            ),

                            decoration:
                                BoxDecoration(

                              color: submitted
                                  ? Colors.green
                                  : Colors.orange,

                              borderRadius:
                                  BorderRadius.circular(
                                      10),
                            ),

                            child: Text(

                              submitted
                                  ? "Submitted"
                                  : "Pending",

                              style: TextStyle(

                                color: Colors.white,

                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),

                          SizedBox(height: 20),

                          /// BUTTON
                          SizedBox(

                            width:
                                double.infinity,

                            height: 50,

                            child: ElevatedButton(

                              style:
                                  ElevatedButton.styleFrom(

                                backgroundColor:

                                    submitted
                                        ? Colors.grey
                                        : Colors.indigo,

                                shape:
                                    RoundedRectangleBorder(

                                  borderRadius:
                                      BorderRadius.circular(
                                          12),
                                ),
                              ),

                              onPressed:

                                  submitted ||
                                          isUploading

                                      ? null

                                      : () {

                                          uploadPDF(

                                            activityId,

                                            data['topic'],
                                          );
                                        },

                              child: Text(

                                submitted
                                    ? "Already Submitted"
                                    : "Upload PDF",

                                style: TextStyle(

                                  color: Colors.white,

                                  fontSize: 16,

                                  fontWeight:
                                      FontWeight.bold,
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
          );
        },
      ),
    );
  }
}