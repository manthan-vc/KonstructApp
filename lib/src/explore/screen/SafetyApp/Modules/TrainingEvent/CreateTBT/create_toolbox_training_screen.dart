// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/AddLabour/Undertaking/undertaking_screen.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/TrainingEvent/CreateTBT/TBTDetails/tbt_details_screen.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/TrainingEvent/CreateTBT/TBTSubmit/tbt_submit_screen.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/TrainingEvent/CreateTBT/TBTTrainees/tbt_trainees_screen.dart';
import '../../../../../../../widget/custom_text_t.dart';
import '../../AddLabour/Undertaking/undertaking_controller.dart';
import 'TBTDetails/tbt_details_controller.dart';
import 'TBTTrainees/tbt_trainees_controller.dart';

class CreateToolboxTrainingScreen extends StatefulWidget {
  const CreateToolboxTrainingScreen({super.key});

  @override
  State<CreateToolboxTrainingScreen> createState() =>
      _CreateToolboxTrainingScreenState();
}

class _CreateToolboxTrainingScreenState
    extends State<CreateToolboxTrainingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  PageController pageController = PageController();

  // Add your controllers here when created
  late TbtDetailsController toolboxDetailsController;
  late TbtTraineesController traineesController;
  late UndertakingController attestationController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Initialize controllers here when created
    toolboxDetailsController = Get.put(TbtDetailsController());
    traineesController = Get.put(TbtTraineesController());
    attestationController = Get.put(UndertakingController());
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).size.width * 0.04;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: ColorConstant.white,
        appBar: AppBar(
          iconTheme: IconThemeData(color: ColorConstant.white),
          backgroundColor: ColorConstant.primary,
          title: const TText(
            "Toolbox Training",
            style: TextStyle(
              color: Colors.white,
              fontFamily: "Inter",
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            if (_tabController.index < 3)
              TextButton(
                onPressed: () {
                  if (_canMoveToNextStep()) {
                    _goToNextStep();
                  } else {
                    _showValidationMessage();
                  }
                },
                child: TText(
                  "Next",
                  style: TextStyle(
                    color: ColorConstant.white,
                    fontFamily: "Inter",
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (_tabController.index == 3)
              TextButton(
                onPressed: _isSubmitValid() ? _submitForm : null,
                child: TText(
                  "Submit",
                  style: TextStyle(
                    color: _isSubmitValid()
                        ? ColorConstant.white
                        : ColorConstant.white.withValues(alpha: 0.5),
                    fontFamily: "Inter",
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Header with gradient background
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(padding),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ColorConstant.primary, ColorConstant.white],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Proper TabBar (styled to look like chips)
                    Container(
                      height: 40,
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: ColorConstant.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        onTap: (index) {
                          if (_canNavigateToTab(index)) {
                            pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        indicator: BoxDecoration(
                          color: ColorConstant.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelColor: ColorConstant.white,
                        unselectedLabelColor: Colors.grey[700],
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          fontFamily: "Inter",
                        ),
                        unselectedLabelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          fontFamily: "Inter",
                        ),
                        tabs: const [
                          Tab(text: "Details"),
                          Tab(text: "Trainees"),
                          Tab(text: "Attestation"),
                          Tab(text: "Submit"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),

              // Main Content Area with PageView - SLIDE NAVIGATION DISABLED
              Expanded(
                child: PageView(
                  controller: pageController,
                  physics:
                      const NeverScrollableScrollPhysics(), // This disables slide navigation
                  onPageChanged: (index) {
                    _tabController.animateTo(index);
                    setState(() {});
                  },
                  children: const [
                    TbtDetailsScreen(),
                    TbtTraineesScreen(),
                    UndertakingScreen(),
                    TbtSubmitScreen(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Check if user can navigate to a specific tab
  bool _canNavigateToTab(int index) {
    if (index == 0) return true; // Always can go to first tab
    return _isStepCompleted(
        index - 1); // Can only go to next if previous is completed
  }

  // Check if current step can move to next - Update this when controllers are added
  bool _canMoveToNextStep() {
    switch (_tabController.index) {
      case 0: // Details
        return true; // Replace with: toolboxDetailsController.isFormValid.value;
      case 1: // Trainees
        return true; // Replace with: traineesController.isFormValid.value;
      case 2: // Attestation
        return true; // Replace with: attestationController.isFormValid.value;
      default:
        return false;
    }
  }

  // Show validation message if step is not complete
  void _showValidationMessage() {
    String message = '';
    switch (_tabController.index) {
      case 0:
        message = 'Please complete all training details before proceeding';
        break;
      case 1:
        message = 'Please select trainees for the training';
        break;
      case 2:
        message = 'Please complete attestation before proceeding';
        break;
    }

    Get.snackbar(
      "Incomplete Form",
      message,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Validation for submit button only
  bool _isSubmitValid() {
    return true; // Update this when controllers are added
    // return toolboxDetailsController.isFormValid.value &&
    //        traineesController.isFormValid.value &&
    //        attestationController.isFormValid.value;
  }

  bool _isStepCompleted(int step) {
    switch (step) {
      case 0:
        return true &&
            _tabController.index > 0; // Replace with controller validation
      case 1:
        return true &&
            _tabController.index > 1; // Replace with controller validation
      case 2:
        return true &&
            _tabController.index > 2; // Replace with controller validation
      case 3:
        return false;
      default:
        return false;
    }
  }

  void _goToNextStep() {
    if (_tabController.index < 3) {
      int nextIndex = _tabController.index + 1;
      _tabController.animateTo(nextIndex);
      pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _submitForm() {
    Get.snackbar(
      "Success",
      "Toolbox training submitted successfully!",
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
    Get.back();
  }

  @override
  void dispose() {
    _tabController.dispose();
    pageController.dispose();
    super.dispose();
  }
}
