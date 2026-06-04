import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MarksheetPage extends StatefulWidget {

  final String subjectName;

  const MarksheetPage({

    super.key,

    required this.subjectName,
  });

  @override
  State<MarksheetPage> createState() =>
      _MarksheetPageState();
}

class _MarksheetPageState
    extends State<MarksheetPage> {

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  List<Map<String, dynamic>>
      allStudents = [];

  bool isLoading = true;

  bool isSaving = false;

  /// CONTROLLERS
  Map<String,
      Map<String,
          TextEditingController>>
      controllers = {};

  @override
  void initState() {

    super.initState();

    loadData();
  }

  /// LOAD STUDENTS + OLD MARKS
  Future<void> loadData() async {

    setState(() {
      isLoading = true;
    });

    /// FETCH STUDENTS
    final snapshot =
        await firestore
            .collection('students')
            .get();

    List<Map<String, dynamic>>
        students = [];

    for (var doc in snapshot.docs) {

      final data = doc.data();

      students.add({

        'email':
            data['email']
                    ?.toString() ??
                doc.id,

        'name':
            data['name']
                    ?.toString() ??
                "No Name",

        'roll_no':
            data['roll_no']
                    ?.toString() ??
                "N/A",
      });
    }

    /// INIT CONTROLLERS
    Map<String,
        Map<String,
            TextEditingController>>
        ctrl = {};

    for (var student
        in students) {

      String email =
          student['email'];

      ctrl[email] = {

        'ca1':
            TextEditingController(),

        'ca2':
            TextEditingController(),

        'mid':
            TextEditingController(),

        'final':
            TextEditingController(),
      };
    }

    /// LOAD EXISTING MARKS
    for (var student
        in students) {

      String email =
          student['email'];

      final doc =
          await firestore

              .collection(
                  'marksheet')

              .doc(widget
                  .subjectName)

              .collection(
                  'students')

              .doc(email)

              .get();

      if (doc.exists) {

        final data =
            doc.data()!;

        ctrl[email]!['ca1']!
                .text =
            data['ca1']
                    ?.toString() ??
                '';

        ctrl[email]!['ca2']!
                .text =
            data['ca2']
                    ?.toString() ??
                '';

        ctrl[email]!['mid']!
                .text =
            data['mid_sem']
                    ?.toString() ??
                '';

        ctrl[email]!['final']!
                .text =
            data['final_exam']
                    ?.toString() ??
                '';
      }
    }

    setState(() {

      allStudents =
          students;

      controllers =
          ctrl;

      isLoading = false;
    });
  }

  /// CALCULATE AVG
  double calcAVG(
      String email) {

    double ca1 =
        double.tryParse(

              controllers[email]
                      ?['ca1']
                  ?.text ??
                  '',
            ) ??
            0;

    double ca2 =
        double.tryParse(

              controllers[email]
                      ?['ca2']
                  ?.text ??
                  '',
            ) ??
            0;

    double mid =
        double.tryParse(

              controllers[email]
                      ?['mid']
                  ?.text ??
                  '',
            ) ??
            0;

    double finalExam =
        double.tryParse(

              controllers[email]
                      ?['final']
                  ?.text ??
                  '',
            ) ??
            0;

    /// TOTAL
    double total =

        ca1 +
        ca2 +
        mid +
        finalExam;

    /// CONVERT TO 1-10
    double avg =
        (total / 100) * 10;

    if (avg > 10) {

      avg = 10;
    }

    return double.parse(
      avg.toStringAsFixed(1),
    );
  }

  /// TOTAL MARKS
  double totalMarks(
      String email) {

    double ca1 =
        double.tryParse(

              controllers[email]
                      ?['ca1']
                  ?.text ??
                  '',
            ) ??
            0;

    double ca2 =
        double.tryParse(

              controllers[email]
                      ?['ca2']
                  ?.text ??
                  '',
            ) ??
            0;

    double mid =
        double.tryParse(

              controllers[email]
                      ?['mid']
                  ?.text ??
                  '',
            ) ??
            0;

    double finalExam =
        double.tryParse(

              controllers[email]
                      ?['final']
                  ?.text ??
                  '',
            ) ??
            0;

    return

        ca1 +
        ca2 +
        mid +
        finalExam;
  }

  /// SAVE ALL
  Future<void> saveAll()
      async {

    setState(() {
      isSaving = true;
    });

    for (var student
        in allStudents) {

      String email =
          student['email'];

      String name =
          student['name'];

      String rollNo =
          student['roll_no'];

      double avg =
          calcAVG(email);

      double total =
          totalMarks(email);

      await firestore

          .collection(
              'marksheet')

          .doc(widget
              .subjectName)

          .collection(
              'students')

          .doc(email)

          .set({

        'student_email':
            email,

        'student_name':
            name,

        'roll_no':
            rollNo,

        'subject':
            widget.subjectName,

        'ca1':
            controllers[email]![
                    'ca1']!
                .text,

        'ca2':
            controllers[email]![
                    'ca2']!
                .text,

        'mid_sem':
            controllers[email]![
                    'mid']!
                .text,

        'final_exam':
            controllers[email]![
                    'final']!
                .text,

        'total':
            total,

        'avg':
            avg,

        'updated_at':
            FieldValue
                .serverTimestamp(),
      });
    }

    setState(() {
      isSaving = false;
    });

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

  @override
  void dispose() {

    for (var ctrl
        in controllers.values) {

      for (var c
          in ctrl.values) {

        c.dispose();
      }
    }

    super.dispose();
  }

  @override
  Widget build(
      BuildContext context) {

    return Scaffold(

      backgroundColor:
          Color(0xfff5f5f5),

      appBar: AppBar(

        backgroundColor:
            Colors.indigo,

        title: Column(

          crossAxisAlignment:
              CrossAxisAlignment
                  .start,

          children: [

            Text(

              "Marksheet",

              style: TextStyle(

                color:
                    Colors.white,

                fontWeight:
                    FontWeight
                        .bold,
              ),
            ),

            Text(

              widget.subjectName,

              style: TextStyle(

                color:
                    Colors.white70,

                fontSize: 12,
              ),
            ),
          ],
        ),

        actions: [

          isSaving

              ? Padding(

                  padding:
                      EdgeInsets.all(
                          14),

                  child:
                      SizedBox(

                    width: 22,

                    height: 22,

                    child:
                        CircularProgressIndicator(

                      color:
                          Colors.white,

                      strokeWidth:
                          2,
                    ),
                  ),
                )

              : TextButton.icon(

                  onPressed:
                      saveAll,

                  icon: Icon(

                    Icons.save,

                    color:
                        Colors.white,
                  ),

                  label: Text(

                    "Save All",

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

      body: isLoading

          ? Center(
              child:
                  CircularProgressIndicator(),
            )

          : SingleChildScrollView(

              scrollDirection:
                  Axis.vertical,

              child:
                  SingleChildScrollView(

                scrollDirection:
                    Axis.horizontal,

                child: Padding(

                  padding:
                      EdgeInsets.all(
                          12),

                  child: Table(

                    border:
                        TableBorder.all(

                      color: Colors
                          .grey
                          .shade300,
                    ),

                    defaultColumnWidth:
                        IntrinsicColumnWidth(),

                    children: [

                      /// HEADER
                      TableRow(

                        decoration:
                            BoxDecoration(

                          color:
                              Colors
                                  .indigo,
                        ),

                        children: [

                          headerCell(
                              "Student"),

                          headerCell(
                              "CA1"),

                          headerCell(
                              "CA2"),

                          headerCell(
                              "Mid"),

                          headerCell(
                              "Final"),

                          headerCell(
                              "Total"),

                          headerCell(
                              "AVG"),
                        ],
                      ),

                      /// DATA ROWS
                      ...allStudents
                          .asMap()
                          .entries
                          .map((entry) {

                        int index =
                            entry.key;

                        var student =
                            entry.value;

                        String email =
                            student[
                                'email'];

                        String name =
                            student[
                                'name'];

                        String rollNo =
                            student[
                                'roll_no'];

                        double total =
                            totalMarks(
                                email);

                        double avg =
                            calcAVG(
                                email);

                        return TableRow(

                          decoration:
                              BoxDecoration(

                            color:
                                index %
                                            2 ==
                                        0
                                    ? Colors
                                        .white
                                    : Colors
                                        .grey
                                        .shade50,
                          ),

                          children: [

                            /// STUDENT
                            Padding(

                              padding:
                                  EdgeInsets
                                      .all(
                                          10),

                              child:
                                  Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  Text(

                                    name,

                                    style:
                                        TextStyle(

                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),

                                  Text(

                                    rollNo,

                                    style:
                                        TextStyle(

                                      color:
                                          Colors
                                              .grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            inputCell(
                                email,
                                'ca1'),

                            inputCell(
                                email,
                                'ca2'),

                            inputCell(
                                email,
                                'mid'),

                            inputCell(
                                email,
                                'final'),

                            /// TOTAL
                            Center(

                              child:
                                  Padding(

                                padding:
                                    EdgeInsets
                                        .all(
                                            10),

                                child:
                                    Text(

                                  total
                                      .toStringAsFixed(
                                          1),

                                  style:
                                      TextStyle(

                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),
                              ),
                            ),

                            /// AVG
                            Center(

                              child:
                                  Padding(

                                padding:
                                    EdgeInsets
                                        .all(
                                            10),

                                child:
                                    Container(

                                  padding:
                                      EdgeInsets.symmetric(

                                    horizontal:
                                        12,

                                    vertical:
                                        8,
                                  ),

                                  decoration:
                                      BoxDecoration(

                                    color:
                                        Colors
                                            .green
                                            .shade100,

                                    borderRadius:
                                        BorderRadius.circular(
                                            10),
                                  ),

                                  child:
                                      Text(

                                    avg
                                        .toStringAsFixed(
                                            1),

                                    style:
                                        TextStyle(

                                      color:
                                          Colors
                                              .green
                                              .shade800,

                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  /// HEADER CELL
  Widget headerCell(
      String text) {

    return Padding(

      padding:
          EdgeInsets.symmetric(

        horizontal: 14,

        vertical: 12,
      ),

      child: Text(

        text,

        textAlign:
            TextAlign.center,

        style: TextStyle(

          color: Colors.white,

          fontWeight:
              FontWeight.bold,
        ),
      ),
    );
  }

  /// INPUT CELL
  Widget inputCell(
      String email,
      String field) {

    return Padding(

      padding:
          EdgeInsets.all(6),

      child: SizedBox(

        width: 70,

        child: TextField(

          controller:
              controllers[email]![
                  field],

          keyboardType:
              TextInputType.number,

          textAlign:
              TextAlign.center,

          onChanged: (_) {

            setState(() {});
          },

          decoration:
              InputDecoration(

            contentPadding:
                EdgeInsets.symmetric(

              horizontal: 6,

              vertical: 8,
            ),

            border:
                OutlineInputBorder(

              borderRadius:
                  BorderRadius.circular(
                      8),
            ),
          ),
        ),
      ),
    );
  }
}