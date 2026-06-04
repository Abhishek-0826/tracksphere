import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'research_page.dart';

import 'explore_page.dart';

class SubjectCAPage extends StatefulWidget {

  final String subjectName;

  const SubjectCAPage({
    super.key,
    required this.subjectName,
  });

  @override
  State<SubjectCAPage> createState() =>
      _SubjectCAPageState();
}

class _SubjectCAPageState extends State<SubjectCAPage> {

  TextEditingController topicController =
      TextEditingController();

  TextEditingController descriptionController =
      TextEditingController();

  TextEditingController deadlineController =
      TextEditingController();

  bool isLoading = false;

  /// PICK DATE
  Future<void> pickDeadline() async {

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      deadlineController.text =
          "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
    }
  }

  /// ADD CA ACTIVITY
  Future<void> addCAActivity() async {

    if (topicController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        deadlineController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {

      await FirebaseFirestore.instance
          .collection('ca_activities')
          .doc(widget.subjectName)
          .collection('activities')
          .add({
        'topic': topicController.text,
        'description': descriptionController.text,
        'deadline': deadlineController.text,
        'created_at': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("CA Activity Added Successfully")),
      );

      topicController.clear();
      descriptionController.clear();
      deadlineController.clear();

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("${widget.subjectName} CA Activities"),
      ),

      body: SingleChildScrollView(

        padding: EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            /// ── ADD ACTIVITY FORM ──────────────────────────

            Text(
              "Add New Activity",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 15),

            TextField(
              controller: topicController,
              decoration: InputDecoration(
                labelText: "CA Topic",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            SizedBox(height: 20),

            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "CA Description",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            SizedBox(height: 20),

            TextField(
              controller: deadlineController,
              readOnly: true,
              onTap: pickDeadline,
              decoration: InputDecoration(
                labelText: "Deadline",
                suffixIcon: Icon(Icons.calendar_month),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: isLoading ? null : addCAActivity,
                child: isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        "Add CA Activity",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),

            SizedBox(height: 35),

            /// ── EXISTING ACTIVITIES LIST ───────────────────

            Text(
              "Existing Activities",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 10),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('ca_activities')
                  .doc(widget.subjectName)
                  .collection('activities')
                  .orderBy('created_at', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                var docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        "No activities added yet",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {

                    var data = docs[index];
                    String activityId = data.id;

                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 3,
                      child: Padding(
                        padding: EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            /// Topic
                            Text(
                              data['topic'],
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 6),

                            /// Description
                            Text(
                              data['description'],
                              style: TextStyle(color: Colors.grey.shade700),
                            ),

                            SizedBox(height: 8),

                            /// Deadline
                            Row(
                              children: [
                                Icon(Icons.calendar_today,
                                    size: 14, color: Colors.red),
                                SizedBox(width: 5),
                                Text(
                                  "Deadline: ${data['deadline']}",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 15),

                            /// View Submissions button
                            SizedBox(
                              width: double.infinity,
                              height: 45,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.indigo,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: Icon(Icons.folder_open,
                                    color: Colors.white),
                                label: Text(
                                  "View Submissions",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed: () {
                                  /// Navigate to ExplorePage with this
                                  /// subject + activity scoped exactly
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ExplorePage(
                                        subjectName: widget.subjectName,
                                        activityId: activityId,
                                      ),
                                    ),
                                  );
                                },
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
          ],
        ),
      ),
    );
  }
}