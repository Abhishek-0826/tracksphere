import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../screens/tracksphere.dart';

import '../subjects/compiler_design/compiler_design.dart';

import '../subjects/computer_networks/computer_networks.dart';

import '../subjects/machine_learning/machine_learning.dart';

import '../subjects/internet_of_things/internet_of_things.dart';

import '../subjects/consumer_behaviour/consumer_behaviour.dart';

import '../subjects/competitive_programming/competitive_programming.dart';

class StudentDashboardPage extends StatelessWidget {

  final List<String> subjects = [

    "Compiler Design",
    "Computer Networks",
    "Machine Learning",
    "Internet of Things",
    "Consumer Behaviour",
    "Competitive Programming",
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: Text("Student Dashboard"),

        backgroundColor: Colors.indigo,

        actions: [

          IconButton(

            onPressed: () async {

              await FirebaseAuth.instance.signOut();

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => TrackSpherePage(),
                ),
              );
            },

            icon: Icon(Icons.logout),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),

        child: ListView.builder(

          itemCount: subjects.length,

          itemBuilder: (context, index) {

            return Card(

              elevation: 4,

              margin: EdgeInsets.only(bottom: 15),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),

              child: ListTile(

                leading: CircleAvatar(

                  backgroundColor: Colors.indigo,

                  child: Icon(
                    Icons.book,
                    color: Colors.white,
                  ),
                ),

                title: Text(

                  subjects[index],

                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                trailing: Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.indigo,
                ),

                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) {

                        if (subjects[index] ==
                            "Compiler Design") {

                          return CompilerDesignPage();
                        }

                        else if (subjects[index] ==
                            "Computer Networks") {

                          return ComputerNetworksPage();
                        }

                        else if (subjects[index] ==
                            "Machine Learning") {

                          return MachineLearningPage();
                        }

                        else if (subjects[index] ==
                            "Internet of Things") {

                          return InternetOfThingsPage();
                        }

                        else if (subjects[index] ==
                            "Consumer Behaviour") {

                          return ConsumerBehaviourPage();
                        }

                        else {

                          return CompetitiveProgrammingPage();
                        }
                      },
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}