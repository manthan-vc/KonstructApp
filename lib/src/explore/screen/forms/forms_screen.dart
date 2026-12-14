// forms_screen.dart

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/explore/screen/forms/dynamic_form_widget.dart';
import 'package:konstruct/src/explore/screen/forms/forms_controller.dart';
import '../../../../constant/color_constant.dart';
import '../../../../widget/custom_text_t.dart';
import 'form_fill_screen.dart';
import 'form_schema_model.dart';

class FormsScreen extends StatefulWidget {
  const FormsScreen({super.key});

  @override
  State<FormsScreen> createState() => _FormsScreenState();
}

class _FormsScreenState extends State<FormsScreen> {
  final FormsController formsController = Get.put(FormsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: const TText(
          'Forms',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ColorConstant.primary,
              ColorConstant.primary.withOpacity(0.7),
              ColorConstant.white.withOpacity(0.9),
              ColorConstant.white,
            ],
            stops: const [0.0, 0.15, 0.3, 0.5],
          ),
        ),
        child: SafeArea(
          child: Obx(() {
            if (formsController.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (formsController.formsList.isEmpty) {
              return const Center(
                child: TText('No forms available'),
              );
            }

            return Column(
              children: [
                // Project Dropdown
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: formsController.selectedProjectID.value,
                        isExpanded: true,
                        items: formsController.projectList
                            .map((project) => DropdownMenuItem(
                                  value: project.id.toString(),
                                  child: TText(project.name ?? ''),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            formsController.selectedProjectID.value = value;
                            formsController.fetchForms();
                          }
                        },
                      ),
                    ),
                  ),
                ),

                // Forms List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: formsController.formsList.length,
                    itemBuilder: (context, index) {
                      final form = formsController.formsList[index];
                      final schema = form.templateVersionDetail?.schema;
                      final templateDetail =
                          form.templateVersionDetail?.templateDetail;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: () {
                            _openForm(context, schema, templateDetail, form);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color:
                                        ColorConstant.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.description_outlined,
                                    color: ColorConstant.primary,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      TText(
                                        templateDetail?.name ?? 'Form',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      TText(
                                        templateDetail?.code ?? '',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: Colors.grey.shade400,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

// forms_screen.dart - UPDATE TO USE NEW SCREEN
  void _openForm(
    BuildContext context,
    FormSchema? schema,
    TemplateDetail? templateDetail,
    FormResponse form,
  ) {
    if (schema == null || templateDetail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: TText('Form schema not available')),
      );
      return;
    }

    // Navigate to full screen instead of dialog
    Get.to(
      () => FormFillScreen(
        schema: schema,
        templateDetail: templateDetail,
        form: form,
      ),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 300),
    );
  }
}
