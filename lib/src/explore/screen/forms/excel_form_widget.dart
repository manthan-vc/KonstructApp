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

// ─────────────────────────────────────────────────────────────────────────────
// Internal item types
// ─────────────────────────────────────────────────────────────────────────────

enum _ItemKind { field, image }

class _FormItem {
  final _ItemKind kind;

  // for FIELD
  final FormField? field;

  // for IMAGE
  final String? imageKey;

  const _FormItem.field(this.field)
      : kind = _ItemKind.field,
        imageKey = null;

  const _FormItem.image(this.imageKey)
      : kind = _ItemKind.image,
        field = null;
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget
// ─────────────────────────────────────────────────────────────────────────────

class ExcelFormWidget extends StatefulWidget {
  final FormSchema schema;
  final FormsController controller;

  const ExcelFormWidget({
    Key? key,
    required this.schema,
    required this.controller,
  }) : super(key: key);

  @override
  State<ExcelFormWidget> createState() => _ExcelFormWidgetState();
}

class _ExcelFormWidgetState extends State<ExcelFormWidget> {
  final Map<String, TextEditingController> _text = {};

  @override
  void dispose() {
    for (final c in _text.values) c.dispose();
    super.dispose();
  }

  TextEditingController _ctrl(String key, String? initial) =>
      _text.putIfAbsent(key, () => TextEditingController(text: initial));

  // ── Extract all inputs in schema order ──────────────────────────────────────

  List<_FormItem> _extractItems() {
    final seenKeys = <String>{};
    final items = <_FormItem>[];

    for (final section in widget.schema.sections ?? []) {
      for (final row in section.rows ?? []) {
        for (final col in row.columns ?? []) {
          for (final block in col.blocks ?? []) {
            if (block.blockType == 'FIELD' && block.field != null) {
              final key = block.field!.key ?? '';
              if (key.isNotEmpty && seenKeys.add(key)) {
                items.add(_FormItem.field(block.field));
              }
            } else if (block.blockType == 'IMAGE') {
              final imgKey = 'img_r${col.excelRow}_c${col.excelCol}';
              if (seenKeys.add(imgKey)) {
                items.add(_FormItem.image(imgKey));
              }
            }
          }
        }
      }
    }

    return items;
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final items = _extractItems();

    if (items.isEmpty) {
      return const Center(child: TText('No form fields available'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final item = items[i];
        return item.kind == _ItemKind.field
            ? _buildFieldCard(item.field!)
            : _buildImageCard(item.imageKey!);
      },
    );
  }

  // ── Field card ───────────────────────────────────────────────────────────────

  Widget _buildFieldCard(FormField field) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label
          if ((field.label ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: TText(
                field.label!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
            ),
          // Required badge
          if (field.required == true)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const TText(
                  'Required',
                  style: TextStyle(fontSize: 10, color: Colors.red),
                ),
              ),
            ),
          // Input
          _buildInput(field),
        ],
      ),
    );
  }

  Widget _buildInput(FormField field) {
    final key = field.key ?? '';

    switch (field.type?.toUpperCase()) {
      // ── TEXT / NUMBER ──────────────────────────────────────────────────────
      case 'TEXT':
      case 'NUMBER':
        final ctrl = _ctrl(key, widget.controller.formData[key]?.toString());
        return TextField(
          controller: ctrl,
          keyboardType: field.type?.toUpperCase() == 'NUMBER'
              ? TextInputType.number
              : TextInputType.multiline,
          maxLines: null,
          decoration: _dec(field.type?.toUpperCase() == 'NUMBER'
              ? 'Enter number'
              : 'Enter text'),
          style: const TextStyle(fontSize: 14),
          onChanged: (v) => widget.controller.updateFieldValue(key, v),
        );

      // ── DATE ──────────────────────────────────────────────────────────────
      case 'DATE':
        return Obx(() {
          final val = widget.controller.formData[key];
          String display = '';
          if (val is String) {
            final d = DateTime.tryParse(val);
            if (d != null) {
              display =
                  '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
            }
          }
          return TextField(
            readOnly: true,
            controller: TextEditingController(text: display),
            decoration: _dec('Select date').copyWith(
              suffixIcon: Icon(Icons.calendar_today,
                  size: 18, color: ColorConstant.primary),
            ),
            style: const TextStyle(fontSize: 14),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: (val is String ? DateTime.tryParse(val) : null) ??
                    DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                widget.controller
                    .updateFieldValue(key, picked.toIso8601String());
              }
            },
          );
        });

      // ── DROPDOWN / SELECT ─────────────────────────────────────────────────
      case 'DROPDOWN':
      case 'SELECT':
        return Obx(() {
          final val = widget.controller.formData[key];
          return DropdownButtonFormField<String>(
            value: val,
            decoration: _dec('Select option'),
            style: const TextStyle(fontSize: 14, color: Colors.black),
            items: field.options
                    ?.map((o) => DropdownMenuItem(value: o, child: TText(o)))
                    .toList() ??
                [],
            onChanged: (v) => widget.controller.updateFieldValue(key, v),
          );
        });

      // ── CHECKBOX ──────────────────────────────────────────────────────────
      case 'CHECKBOX':
        return Obx(() {
          final val = widget.controller.formData[key] ?? false;
          return SwitchListTile(
            value: val,
            onChanged: (v) => widget.controller.updateFieldValue(key, v),
            contentPadding: EdgeInsets.zero,
            activeColor: ColorConstant.primary,
            title: const TText(''),
          );
        });

      // ── TEXTAREA ──────────────────────────────────────────────────────────
      case 'TEXTAREA':
        final ctrl = _ctrl(key, widget.controller.formData[key]?.toString());
        return TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: _dec('Enter text'),
          style: const TextStyle(fontSize: 14),
          onChanged: (v) => widget.controller.updateFieldValue(key, v),
        );

      // ── DEFAULT ──────────────────────────────────────────────────────────
      default:
        final ctrl = _ctrl(key, widget.controller.formData[key]?.toString());
        return TextField(
          controller: ctrl,
          maxLines: null,
          decoration: _dec('Enter value'),
          style: const TextStyle(fontSize: 14),
          onChanged: (v) => widget.controller.updateFieldValue(key, v),
        );
    }
  }

  // ── Image card ────────────────────────────────────────────────────────────

  Widget _buildImageCard(String imgKey) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TText(
            'Upload Image',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ColorConstant.black,
            ),
          ),
          const SizedBox(height: 8),
          _ImagePicker(
            imgKey: imgKey,
            controller: widget.controller,
            onPick: _pickImage,
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(String key) async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: ColorConstant.primary.withOpacity(0.1),
                child: Icon(Icons.camera_alt, color: ColorConstant.primary),
              ),
              title: const TText('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                await widget.controller.pickImage(key, fromCamera: true);
                setState(() {});
              },
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: ColorConstant.primary.withOpacity(0.1),
                child: Icon(Icons.photo_library, color: ColorConstant.primary),
              ),
              title: const TText('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                await widget.controller.pickImage(key, fromCamera: false);
                setState(() {});
              },
            ),
          ]),
        ),
      ),
    );
  }

  // ── Shared InputDecoration ────────────────────────────────────────────────

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: ColorConstant.primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Image Picker tile (self-managed state)
// ─────────────────────────────────────────────────────────────────────────────

class _ImagePicker extends StatefulWidget {
  final String imgKey;
  final FormsController controller;
  final Future<void> Function(String) onPick;

  const _ImagePicker({
    required this.imgKey,
    required this.controller,
    required this.onPick,
  });

  @override
  State<_ImagePicker> createState() => _ImagePickerState();
}

class _ImagePickerState extends State<_ImagePicker> {
  @override
  Widget build(BuildContext context) {
    final path = widget.controller.formData[widget.imgKey];

    if (path != null && path is String) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(children: [
          Image.file(
            File(path),
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 160,
              color: Colors.grey.shade100,
              child: const Center(child: Icon(Icons.broken_image)),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _pill(Icons.edit, 'Change', ColorConstant.primary, () async {
                await widget.onPick(widget.imgKey);
                setState(() {});
              }),
              const SizedBox(width: 6),
              _pill(Icons.delete, 'Remove', Colors.red, () {
                widget.controller.formData.remove(widget.imgKey);
                setState(() {});
              }),
            ]),
          ),
        ]),
      );
    }

    return GestureDetector(
      onTap: () async {
        await widget.onPick(widget.imgKey);
        setState(() {});
      },
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border:
              Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined,
                size: 36, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            TText('Tap to upload',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }

  Widget _pill(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: const Offset(0, 1))
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          TText(label,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }
}
