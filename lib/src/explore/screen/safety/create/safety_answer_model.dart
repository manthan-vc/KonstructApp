// Dart imports:
import 'dart:io';

class SafetyAnswerModel {
  int templateQuestionId;
  int rowIndex;
  String answer;
  String makerRemarks;
  File? mediaFile;
  bool showComment;

  SafetyAnswerModel({
    required this.templateQuestionId,
    this.rowIndex = 1,
    this.answer = "",
    this.makerRemarks = "",
    this.mediaFile,
    this.showComment = false,
  });

  Map<String, dynamic> toJson() {
    return {
      "template_question_id": templateQuestionId,
      "row_index": rowIndex,
      "answer": answer,
      "maker_remarks": makerRemarks,
    };
  }
}
