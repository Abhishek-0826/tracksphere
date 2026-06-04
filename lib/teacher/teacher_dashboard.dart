import 'package:flutter/material.dart';

import 'subject_ca_page.dart';
import 'marksheet_page.dart';

class TeacherDashboardPage extends StatelessWidget {

  TeacherDashboardPage({super.key});

  final List<Map<String, dynamic>> subjects = [
    {"title": "Compiler Design", "icon": Icons.code},
    {"title": "Computer Networks", "icon": Icons.router},
    {"title": "Machine Learning", "icon": Icons.psychology},
    {"title": "Internet of Things", "icon": Icons.wifi},
    {"title": "Consumer Behaviour", "icon": Icons.people},
    {"title": "Competitive Programming", "icon": Icons.laptop},
  ];

  // Navigate to marksheet for ALL subjects combined view
  void _openAllMarksheets(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _AllSubjectsMarksheetPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Color(0xfff5f5f5),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "TrackSphere",
          style: TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
            fontSize: 32,
          ),
        ),
        actions: [
          /// GLOBAL MARKSHEET BUTTON — top right
          IconButton(
            onPressed: () => _openAllMarksheets(context),
            icon: Icon(Icons.table_chart, color: Colors.indigo, size: 30),
            tooltip: "All Marksheets",
          ),
          SizedBox(width: 8),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "Academic Subjects",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: subjects.length,
                itemBuilder: (context, index) {

                  final item = subjects[index];

                  return Container(
                    margin: EdgeInsets.only(bottom: 20),
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// ICON
                        Container(
                          padding: EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            item['icon'],
                            size: 35,
                            color: Colors.blue,
                          ),
                        ),

                        SizedBox(height: 25),

                        /// SUBJECT NAME
                        Text(
                          item['title'],
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 20),

                        /// RESEARCH + ADD CA ROW
                        Row(
                          children: [

                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade100,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Research Page Coming Soon"),
                                  ),
                                );
                              },
                              child: Text(
                                "RESEARCH",
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            SizedBox(width: 12),

                            TextButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SubjectCAPage(
                                      subjectName: item['title'],
                                    ),
                                  ),
                                );
                              },
                              icon: Icon(Icons.add, color: Colors.blue),
                              label: Text(
                                "Add CA",
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 12),

                        /// MARKSHEET BUTTON (per subject)
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MarksheetPage(
                                    subjectName: item['title'],
                                  ),
                                ),
                              );
                            },
                            icon: Icon(Icons.table_chart, color: Colors.white),
                            label: Text(
                              "Marksheet",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 12),

                        /// EXPLORE BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SubjectCAPage(
                                    subjectName: item['title'],
                                  ),
                                ),
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Explore",
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Icon(Icons.arrow_forward, color: Colors.white),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── All Subjects Marksheet Overview ─────────────────────────────────────────
// Shown when teacher taps the top-right marksheet icon
// Shows a tab for each subject
class _AllSubjectsMarksheetPage extends StatelessWidget {

  final List<String> subjects = const [
    "Compiler Design",
    "Computer Networks",
    "Machine Learning",
    "Internet of Things",
    "Consumer Behaviour",
    "Competitive Programming",
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: subjects.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.indigo,
          title: Text(
            "All Marksheets",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: subjects
                .map((s) => Tab(text: s.split(' ').first))
                .toList(),
          ),
        ),
        body: TabBarView(
          children: subjects
              .map((subject) => MarksheetPage(subjectName: subject))
              .toList(),
        ),
      ),
    );
  }
}