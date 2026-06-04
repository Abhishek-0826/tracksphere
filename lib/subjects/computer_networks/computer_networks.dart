import 'package:flutter/material.dart';

import 'submission.dart';
import 'marks.dart';

class ComputerNetworksPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Computer Networks"),
        backgroundColor: Colors.indigo,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            Card(

              child: ListTile(

                leading: Icon(Icons.upload_file),

                title: Text("Submission"),

                trailing: Icon(Icons.arrow_forward_ios),

                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ComputerNetworksSubmissionPage(),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 20),

            Card(

              child: ListTile(

                leading: Icon(Icons.assignment),

                title: Text("Marks"),

                trailing: Icon(Icons.arrow_forward_ios),

                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ComputerNetworksMarksPage(),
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