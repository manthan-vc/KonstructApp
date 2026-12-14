// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/AddLabour/PersonalDetails/personal_details_controller.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/AddLabour/PersonalDetails/personal_details_screen.dart';
import '../../../../../../widget/custom_text_t.dart';
import 'Precautions/precaustions_controller.dart';
import 'Precautions/precautions_screen.dart';
import 'Submit/submit_screen.dart';
import 'Undertaking/undertaking_controller.dart';
import 'Undertaking/undertaking_screen.dart';

class AddLabourScreen extends StatefulWidget {
  const AddLabourScreen({super.key});

  @override
  State createState() => _AddLabourScreenState();
}

class _AddLabourScreenState extends State {
  int selectedStep = 0;
  PageController pageController = PageController();
  late PersonalDetailsController personalDetailsController;
  late PrecautionController precautionController;
  late UndertakingController undertakingController;

  @override
  void initState() {
    super.initState();
    personalDetailsController = Get.put(PersonalDetailsController());
    precautionController = Get.put(PrecautionController());
    undertakingController = Get.put(UndertakingController());
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).size.width * 0.04;
    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: const TText(
          "Add Labour",
          style: TextStyle(
            color: Colors.white,
            fontFamily: "Inter",
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (selectedStep < 3)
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
          if (selectedStep == 3)
            Obx(() => TextButton(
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
                )),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header with gradient background
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [ColorConstant.primary, ColorConstant.white],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  children: [
                    // Enhanced Tab Bar Container
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 8),
                      decoration: BoxDecoration(
                        color: ColorConstant.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: List.generate(4, (index) {
                          return _buildTabItem(
                            index: index,
                            icon: _getTabIcon(index),
                            title: _getTabTitle(index),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            // Main Content Area with PageView
            Expanded(
              child: PageView(
                controller: pageController,
                onPageChanged: (index) {
                  setState(() {
                    selectedStep = index;
                  });
                },
                children: [
                  const PersonalDetailsPage(),
                  const PrecautionScreen(),
                  const UndertakingScreen(),
                  const SubmitScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required int index,
    required IconData icon,
    required String title,
  }) {
    final isSelected = selectedStep == index;
    final isCompleted = _isStepCompleted(index);
    final isAccessible =
        index == 0 || _isStepCompleted(index - 1) || isSelected;

    return Expanded(
      child: GestureDetector(
        onTap: isAccessible ? () => _goToStep(index) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 60,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: isSelected ? ColorConstant.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: isSelected
                        ? Colors.white
                        : isAccessible
                            ? ColorConstant.primary
                            : Colors.grey[400],
                  ),
                  if (isCompleted && !isSelected)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 6,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              TText(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : isAccessible
                          ? Colors.grey[700]
                          : Colors.grey[400],
                  fontFamily: "Inter",
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTabIcon(int index) {
    switch (index) {
      case 0:
        return Icons.person_outline;
      case 1:
        return Icons.security_outlined;
      case 2:
        return Icons.assignment_outlined;
      case 3:
        return Icons.send_outlined;
      default:
        return Icons.circle_outlined;
    }
  }

  String _getTabTitle(int index) {
    switch (index) {
      case 0:
        return "Personal\nDetails";
      case 1:
        return "Safety\nPrecautions";
      case 2:
        return "Undertaking\nForm";
      case 3:
        return "Review &\nSubmit";
      default:
        return "";
    }
  }

  Widget _buildSubmitPage() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TText(
            "Review & Submit",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ColorConstant.primary,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.assignment_turned_in_outlined,
                  size: 80,
                  color: ColorConstant.primary,
                ),
                const SizedBox(height: 20),
                TText(
                  "Ready to Submit",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 10),
                TText(
                  "Please review all information before submitting",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 40),
                Obx(() => SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSubmitValid() ? _submitForm : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isSubmitValid()
                              ? ColorConstant.primary
                              : ColorConstant.primary.withValues(alpha: 0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const TText(
                          "Submit Application",
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: "Inter",
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Check if current step can move to next
  bool _canMoveToNextStep() {
    switch (selectedStep) {
      case 0: // Personal Details
        return personalDetailsController.isFormValid.value;
      case 1: // Precautions
        return precautionController.isFormValid.value;
      case 2: // Undertaking
        return undertakingController.isFormValid.value;
      default:
        return false;
    }
  }

  // Show validation message if step is not complete
  void _showValidationMessage() {
    String message = '';
    switch (selectedStep) {
      case 0:
        message = 'Please complete all personal details before proceeding';
        break;
      case 1:
        message = 'Please select safety equipment and induction items';
        break;
      case 2:
        message = 'Please accept all undertakings before proceeding';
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
    return personalDetailsController.isFormValid.value &&
        precautionController.isFormValid.value &&
        undertakingController.isFormValid.value;
  }

  bool _isStepCompleted(int step) {
    switch (step) {
      case 0:
        return personalDetailsController.isFormValid.value && selectedStep > 0;
      case 1:
        return precautionController.isFormValid.value && selectedStep > 1;
      case 2:
        return undertakingController.isFormValid.value && selectedStep > 2;
      case 3:
        return false;
      default:
        return false;
    }
  }

  void _goToStep(int step) {
    bool canNavigate =
        step == 0 || _isStepCompleted(step - 1) || step == selectedStep;
    if (canNavigate) {
      pageController.animateToPage(
        step,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToNextStep() {
    if (selectedStep < 3) {
      setState(() {
        selectedStep++;
      });
      pageController.animateToPage(
        selectedStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _submitForm() {
    Get.snackbar(
      "Success",
      "Labour application submitted successfully!",
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
    Get.back();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
