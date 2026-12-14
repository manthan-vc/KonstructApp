// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class ChecklistItem {
  RxString title;
  TextEditingController controller;
  RxList<OptionModel> options;
  RxList<File> attachments;

  ChecklistItem({
    String initialTitle = '',
    List<File>? initialAttachments,
  })  : title = initialTitle.obs,
        controller = TextEditingController(text: initialTitle),
        attachments = (initialAttachments ?? <File>[]).obs,
        options = <OptionModel>[
          OptionModel(initialPrefix: 'P', initialText: 'Yes'),
          OptionModel(initialPrefix: 'N', initialText: 'No'),
          OptionModel(initialPrefix: 'P', initialText: 'N/A'),
        ].obs;

  Map<String, dynamic> toJson() {
    return {
      "title": controller.text,
      "description": "",
      "status": "pending_for_maker",
      "ignore_now": false,
      "photo_required": attachments.isNotEmpty,
      "options": options.map((o) => o.toJson()).toList(),
    };
  }
}

extension on OptionModel {
  Map<String, dynamic> toJson() {
    return {
      "name": controller.text,
      "choice": prefix.value,
    };
  }
}

class OptionModel {
  RxString prefix;
  TextEditingController controller;

  OptionModel({
    String initialPrefix = 'P',
    String initialText = '',
  })  : prefix = initialPrefix.obs,
        controller = TextEditingController(text: initialText);
}
