// form_fill_screen.dart - Using Excel-style form

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/forms/form_schema_model.dart';
import 'package:konstruct/src/explore/screen/forms/forms_controller.dart';
import '../../../../widget/custom_text_t.dart';

import 'package:konstruct/src/explore/screen/forms/excel_form_widget.dart'; // Import the new widget


class FormFillScreen extends StatefulWidget {
  final FormSchema schema;
  final TemplateDetail templateDetail;
  final FormResponse form;

  const FormFillScreen({
    Key? key,
    required this.schema,
    required this.templateDetail,
    required this.form,
  }) : super(key: key);

  @override
  State<FormFillScreen> createState() => _FormFillScreenState();
}

class _FormFillScreenState extends State<FormFillScreen> {
  final FormsController controller = Get.find<FormsController>();

  @override
  void initState() {
    super.initState();
    controller.currentForm = widget.form;
    controller.formData.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: TText(
          widget.templateDetail.name ?? 'Fill Form',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ExcelFormWidget(
              schema: widget.schema,
              controller: controller,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Obx(() => ElevatedButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : () async {
                            await controller.submitForm();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstant.primary,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      disabledBackgroundColor:
                          ColorConstant.primary.withOpacity(0.6),
                    ),
                    child: controller.isSubmitting.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const TText(
                            'Submit Form',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
