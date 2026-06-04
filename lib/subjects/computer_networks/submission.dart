import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ComputerNetworksSubmissionPage
    extends StatefulWidget {

  const ComputerNetworksSubmissionPage({
    super.key,
  });

  @override
  State<ComputerNetworksSubmissionPage>
      createState() =>
          _ComputerNetworksSubmissionPageState();
}

class _ComputerNetworksSubmissionPageState
    extends State<ComputerNetworksSubmissionPage> {

  bool isUploading = false;

  final String cloudName =
      "dezd5aemw";

  final String uploadPreset =
      "student_pdf_upload";

  final String studentEmail =
      FirebaseAuth.instance.currentUser!.email!;

  Future<bool> isSubmitted(
      String activityId) async {

    final doc = await FirebaseFirestore.instance

        .collection('submissions')

        .doc('Computer Networks')

        .collection(activityId)

        .doc(studentEmail)

        .get();

    return doc.exists;
  }

  Future<void> uploadPDF(

      String activityId,
      String topic) async {

    try {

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

      String url =
"https://api.cloudinary.com/v1_1/$cloudName/raw/upload";

      var request =
          http.MultipartRequest(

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

      var response =
          await request.send();

      var responseData =
          await response.stream.bytesToString();

      var data =
          jsonDecode(responseData);

      String pdfUrl =
          data['secure_url'];

      await FirebaseFirestore.instance

          .collection('submissions')

          .doc('Computer Networks')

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
          "Computer Networks Submission",
        ),

        backgroundColor: Colors.indigo,
      ),

      body: StreamBuilder(

        stream: FirebaseFirestore.instance

            .collection('ca_activities')

            .doc('Computer Networks')

            .collection('activities')

            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {

            return Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          var docs =
              snapshot.data!.docs;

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

                    margin:
                        EdgeInsets.all(15),

                    child: Padding(

                      padding:
                          EdgeInsets.all(15),

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Text(

                            data['topic'],

                            style: TextStyle(

                              fontSize: 22,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 10),

                          Text(
                            data['description'],
                          ),

                          SizedBox(height: 15),

                          Text(

                            "Deadline: ${data['deadline']}",

                            style: TextStyle(

                              color: Colors.red,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 20),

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
                                  color:
                                      Colors.white,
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