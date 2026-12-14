// dynamic_form_widget.dart - FIXED IMAGE PERSISTENCE

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart' hide FormField;

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/forms/form_schema_model.dart';
import 'package:konstruct/src/explore/screen/forms/forms_controller.dart';
import '../../../../widget/custom_text_t.dart';

class DynamicFormWidget extends StatefulWidget {
  final FormSchema schema;
  final FormsController controller;

  const DynamicFormWidget({
    Key? key,
    required this.schema,
    required this.controller,
  }) : super(key: key);

  @override
  State<DynamicFormWidget> createState() => _DynamicFormWidgetState();
}

class _DynamicFormWidgetState extends State<DynamicFormWidget> {
  final Map<String, TextEditingController> _textControllers = {};

  @override
  void dispose() {
    _textControllers.forEach((key, controller) {
      controller.dispose();
    });
    super.dispose();
  }

  TextEditingController _getOrCreateController(
      String key, String? initialValue) {
    if (!_textControllers.containsKey(key)) {
      _textControllers[key] = TextEditingController(text: initialValue);
    }
    return _textControllers[key]!;
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.controller.extractFormItems(widget.schema);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildFormItem(item, context);
      },
    );
  }

  Widget _buildFormItem(FormItem item, BuildContext context) {
    switch (item.type) {
      case FormItemType.label:
        return _buildLabel(item.label!);
      case FormItemType.field:
        return _buildFieldWithLabel(item, context);
      case FormItemType.image:
        return _buildImageUpload(item, context);
    }
  }

  Widget _buildLabel(FormBlock label) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: TText(
        label.text ?? '',
        style: TextStyle(
          fontSize: label.style == 'HEADER' ? 16 : 14,
          fontWeight:
              label.style == 'HEADER' ? FontWeight.w600 : FontWeight.w500,
          color: ColorConstant.black,
        ),
      ),
    );
  }

  Widget _buildFieldWithLabel(FormItem item, BuildContext context) {
    final field = item.field?.field;
    if (field == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.label != null && field.config?.hideLabel != true)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: item.label!.text ?? field.label ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: ColorConstant.black,
                      ),
                    ),
                    if (field.required == true)
                      TextSpan(
                        text: ' *',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          _buildFieldInput(field, context),
        ],
      ),
    );
  }

  Widget _buildImageUpload(FormItem item, BuildContext context) {
    final key = item.field?.field?.key ??
        'image_${item.label?.text?.replaceAll(' ', '_') ?? DateTime.now().millisecondsSinceEpoch}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TText(
                item.label!.text ?? 'Upload Image',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: ColorConstant.black,
                ),
              ),
            ),
          // Use GetBuilder with specific ID for isolated updates
          GetBuilder<FormsController>(
            id: key,
            builder: (ctrl) {
              final imageValue = ctrl.formData[key];

              return Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade50,
                ),
                child: imageValue != null && imageValue is String
                    ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(imageValue),
                              width: double.infinity,
                              height: 150,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                print('Error loading image: $error');
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.error, color: Colors.red),
                                      SizedBox(height: 8),
                                      TText('Error loading image',
                                          style: TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.white,
                                  radius: 18,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: Icon(Icons.edit,
                                        size: 18, color: ColorConstant.primary),
                                    onPressed: () =>
                                        _showImageSourceDialog(context, key),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                CircleAvatar(
                                  backgroundColor: Colors.white,
                                  radius: 18,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.delete,
                                        size: 18, color: Colors.red),
                                    onPressed: () {
                                      ctrl.formData.remove(key);
                                      ctrl.update([key]);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : InkWell(
                        onTap: () => _showImageSourceDialog(context, key),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 8),
                            TText(
                              'Tap to upload image',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showImageSourceDialog(BuildContext context, String key) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt, color: ColorConstant.primary),
                title: const TText('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  widget.controller.pickImage(key, fromCamera: true);
                },
              ),
              ListTile(
                leading:
                    Icon(Icons.photo_library, color: ColorConstant.primary),
                title: const TText('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  widget.controller.pickImage(key, fromCamera: false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldInput(FormField field, BuildContext context) {
    final key = field.key ?? '';

    switch (field.type?.toUpperCase()) {
      case 'TEXT':
        final controller = _getOrCreateController(
          key,
          widget.controller.formData[key]?.toString(),
        );

        return TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: field.label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          onChanged: (value) {
            widget.controller.updateFieldValue(key, value);
          },
        );

      case 'DATE':
        return Obx(() {
          final value = widget.controller.formData[key];
          String displayText = '';

          if (value != null && value is String) {
            try {
              final date = DateTime.parse(value);
              displayText = '${date.day}-${date.month}-${date.year}';
            } catch (e) {
              displayText = '';
            }
          }

          return TextFormField(
            readOnly: true,
            controller: TextEditingController(text: displayText),
            decoration: InputDecoration(
              hintText: field.label,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
              suffixIcon: const Icon(Icons.calendar_today),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: value != null && value is String
                    ? DateTime.tryParse(value) ?? DateTime.now()
                    : DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (date != null) {
                widget.controller.updateFieldValue(
                  key,
                  date.toIso8601String(),
                );
              }
            },
          );
        });

      case 'NUMBER':
        final controller = _getOrCreateController(
          key,
          widget.controller.formData[key]?.toString(),
        );

        return TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: field.label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            widget.controller.updateFieldValue(key, value);
          },
        );

      case 'DROPDOWN':
      case 'SELECT':
        return Obx(() {
          final value = widget.controller.formData[key];
          return DropdownButtonFormField<String>(
            value: value,
            decoration: InputDecoration(
              hintText: field.label,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            items: field.options
                    ?.map((option) => DropdownMenuItem(
                          value: option,
                          child: TText(option),
                        ))
                    .toList() ??
                [],
            onChanged: (newValue) {
              widget.controller.updateFieldValue(key, newValue);
            },
          );
        });

      case 'CHECKBOX':
        return Obx(() {
          final value = widget.controller.formData[key] ?? false;
          return CheckboxListTile(
            title: TText(field.label ?? ''),
            value: value,
            onChanged: (newValue) {
              widget.controller.updateFieldValue(key, newValue);
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          );
        });

      case 'TEXTAREA':
        final controller = _getOrCreateController(
          key,
          widget.controller.formData[key]?.toString(),
        );

        return TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: field.label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          maxLines: 4,
          onChanged: (value) {
            widget.controller.updateFieldValue(key, value);
          },
        );

      default:
        final controller = _getOrCreateController(
          key,
          widget.controller.formData[key]?.toString(),
        );

        return TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: field.label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          onChanged: (value) {
            widget.controller.updateFieldValue(key, value);
          },
        );
    }
  }
}
