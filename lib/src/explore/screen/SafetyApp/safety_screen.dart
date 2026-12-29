// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/IncidentReport/incident_report_screen.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/SafetyObservation/safety_observation_screen.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/TrainingEvent/training_event_screen.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/WorkPermit/work_permit_screen.dart';
import '../../../../widget/custom_text_t.dart';
import 'Modules/AddLabour/add_labour_screen.dart';
import 'Modules/InductionTraining/induction_training_screen.dart';

class SafetyScreen1 extends StatefulWidget {
  const SafetyScreen1({super.key});

  @override
  State<SafetyScreen1> createState() => _SafetyScreen1State();
}

class _SafetyScreen1State extends State<SafetyScreen1> {
  final String projectName = "Safety";
  final String userName = "";
  final int tbtCount = 5;
  final int workPermitCount = 3;
  final int safetyObsCount = 2;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: TText(projectName,
            style: const TextStyle(
                color: Colors.white,
                fontFamily: "Inter",
                fontSize: 20,
                fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Extended gradient container
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      ColorConstant.primary,
                      ColorConstant.primary.withValues(alpha: 0.95),
                      ColorConstant.white.withValues(alpha: 0.1),
                      ColorConstant.white
                    ],
                    stops: const [0.0, 0.20, 0.5, 2.0],
                  ),
                ),
                child: Column(
                  children: [
                    // Pending Actions section
                    Padding(
                      padding: EdgeInsets.all(padding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TText("Pending Actions",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: "Inter",
                                  color: Colors.white)),
                          const SizedBox(height: 15),
                          Row(
                            children: [
                              Expanded(
                                  child:
                                      _pendingCard("TBT", tbtCount.toString())),
                              SizedBox(width: padding * 0.5),
                              Expanded(
                                  child: _pendingCard("Work Permit",
                                      workPermitCount.toString())),
                              SizedBox(width: padding * 0.5),
                              Expanded(
                                  child: _pendingCard("Safety Obs.",
                                      safetyObsCount.toString())),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                    // Explore section with gradient backdrop
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: padding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          const TText("Explore",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: "Inter")),
                          const SizedBox(height: 15),
                          Row(children: [
                            Expanded(
                                child: _card(
                                    Icons.school,
                                    "Induction\nTraining",
                                    "Manage Sessions", () {
                              Get.to(() => InductionTrainingScreen(),
                                  transition: Transition.cupertino);
                            })),
                            SizedBox(width: padding * 0.5),
                            Expanded(
                                child: _card(
                                    Icons.visibility,
                                    "Safety\nObservation",
                                    "Log Observations", () {
                              Get.to(() => SafetyObservationScreen(),
                                  transition: Transition.cupertino);
                            })),
                          ]),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Quick Actions section (outside gradient)
              // Padding(
              //   padding: EdgeInsets.all(padding),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       const TText("Quick Actions",
              //           style: TextStyle(
              //               fontSize: 18,
              //               fontWeight: FontWeight.w600,
              //               fontFamily: "Inter")),
              //       const SizedBox(height: 15),
              //       Row(children: [
              //         Expanded(
              //             child: _quickCard(Icons.work, "Create WP", () {})),
              //         SizedBox(width: padding * 0.5),
              //         Expanded(
              //             child: _quickCard(Icons.person_add, "Add Labour", () {
              //               Navigator.push(
              //                 context,
              //                 MaterialPageRoute(
              //                     builder: (context) => AddLabourScreen()),
              //               );
              //             })),
              //         SizedBox(width: padding * 0.5),
              //         Expanded(
              //             child: _quickCard(Icons.visibility,
              //                 "Create Safety\nObservations", () {})),
              //       ]),
              //       SizedBox(height: padding * 0.5),
              //       Row(children: [
              //         Expanded(
              //             child: _quickCard(
              //                 Icons.report, "Create Incident\nReport", () {})),
              //         SizedBox(width: padding * 0.5),
              //         Expanded(
              //             child: _quickCard(
              //                 Icons.construction, "Create TBT", () {})),
              //         SizedBox(width: padding * 0.5),
              //         Expanded(
              //             child: _quickCard(
              //                 Icons.dashboard, "Project\nDashboard", () {})),
              //       ]),
              //     ],
              //   ),
              // ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pendingCard(String title, String count) {
    return Container(
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.white),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TText(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontFamily: "Inter",
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 5),
          TText(count,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontFamily: "Inter",
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _card(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15.0),
        decoration: BoxDecoration(
          color: ColorConstant.white,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 1))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: ColorConstant.black),
            const SizedBox(height: 10),
            TText(title,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: "Inter")),
            const SizedBox(height: 5),
            TText(subtitle,
                style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                    fontFamily: "Inter")),
          ],
        ),
      ),
    );
  }

  Widget _quickCard(IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
        decoration: BoxDecoration(
          color: ColorConstant.white,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 1))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: ColorConstant.black),
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: TText(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Inter",
                        height: 1.2),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
