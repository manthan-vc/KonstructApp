// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/widget/custom_material_button.dart';
import '../../../../../widget/custom_text_t.dart';

class HotoQuestionsScreen extends StatefulWidget {
  const HotoQuestionsScreen({super.key});

  @override
  State<HotoQuestionsScreen> createState() => _HotoQuestionsScreenState();
}

class _HotoQuestionsScreenState extends State<HotoQuestionsScreen> {
  String? selectedOption;
  final TextEditingController commentController = TextEditingController();

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back, color: ColorConstant.white),
        ),
        title: const TText(
          "HOTO Questions",
          style: TextStyle(
            color: Colors.white,
            fontFamily: "Inter",
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Column(
            children: [
              SizedBox(height: 16),
              _buildQuestionCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question Number
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: ColorConstant.primary!.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TText(
                'Question 1',
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.primary,
                ),
              ),
            ),
            SizedBox(height: 16),
            // Question Text
            TText(
              'Is the electrical installation completed and tested according to safety standards?',
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: ColorConstant.black,
                height: 1.4,
              ),
            ),
            SizedBox(height: 20),
            // Yes/No Options
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedOption = 'Yes';
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: selectedOption == 'Yes'
                            ? ColorConstant.primary
                            : ColorConstant.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selectedOption == 'Yes'
                              ? ColorConstant.primary!
                              : Colors.grey.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selectedOption == 'Yes'
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: selectedOption == 'Yes'
                                ? ColorConstant.white
                                : Colors.grey,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          TText(
                            'Yes',
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: selectedOption == 'Yes'
                                  ? ColorConstant.white
                                  : ColorConstant.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedOption = 'No';
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: selectedOption == 'No'
                            ? Colors.red[600]
                            : ColorConstant.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selectedOption == 'No'
                              ? Colors.red[600]!
                              : Colors.grey.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selectedOption == 'No'
                                ? Icons.cancel
                                : Icons.radio_button_unchecked,
                            color: selectedOption == 'No'
                                ? ColorConstant.white
                                : Colors.grey,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          TText(
                            'No',
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: selectedOption == 'No'
                                  ? ColorConstant.white
                                  : ColorConstant.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            // Comment Text Field
            TText(
              'Add Comment',
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: ColorConstant.black,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: commentController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Add comment',
                hintStyle: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14,
                  color: Colors.grey[400],
                ),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: ColorConstant.primary!,
                    width: 1.5,
                  ),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            SizedBox(height: 24),
            // Submit Button
            SizedBox(
              width: double.infinity,
              child: CustomMaterialButton(
                title: 'Submit',
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
