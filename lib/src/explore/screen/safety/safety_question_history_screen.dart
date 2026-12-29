// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/constant/function_constant.dart';
import 'package:konstruct/widget/custom_image_widget.dart';
import 'package:konstruct/widget/photoView/photo_view.dart';
import '../../../../constant/color_constant.dart';
import '../../../../widget/custom_app_bar.dart';
import '../../../../widget/custom_text_t.dart';
import 'model/safety_question_history_model.dart';
import 'safety_controller.dart';

class SafetyQuestionHistoryScreen extends StatefulWidget {
  const SafetyQuestionHistoryScreen({super.key, required this.id});

  final String id;

  @override
  State<SafetyQuestionHistoryScreen> createState() =>
      _SafetyQuestionHistoryScreenState();
}

class _SafetyQuestionHistoryScreenState
    extends State<SafetyQuestionHistoryScreen> {
  final SafetyController controller = Get.find<SafetyController>();

  final RxSet<int> expandedIndexes = <int>{}.obs;

  @override
  void initState() {
    super.initState();
    controller.fetchQuestionHistory(widget.id);
  }

  void expandAll(int count) {
    expandedIndexes.value = List.generate(count, (i) => i).toSet();
  }

  void collapseAll() {
    expandedIndexes.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const CustomAppBar(title: "Safety View"),
      body: Obx(() {
        if (controller.isHistoryLoading.value) {
          return const _HistoryLoadingView();
        }

        final history = controller.questionHistory.value;

        if (history == null ||
            history.attempts == null ||
            history.attempts!.isEmpty) {
          return const _HistoryEmptyView();
        }

        final itemGroups = _groupQuestionsByItem(history.attempts!);
        final totalQuestionCount = itemGroups.fold<int>(
          0,
          (sum, g) => sum + g.questions.length,
        );

        return SingleChildScrollView(
          child: Column(
            children: [
              _HistoryHeader(
                title: history.checklist?.name ?? "Checklist History",
                status: history.checklist?.status ?? "Unknown",
                totalQuestions: totalQuestionCount,
                totalAttempts: history.summary?.attemptCount ?? 0,
              ),
              const SizedBox(
                height: 15.0,
              ),
              if ((history.checklist?.reportHeaderFields ?? []).isNotEmpty)
                _ChecklistHeaderCard(
                  fields: history.checklist!.reportHeaderFields!,
                ),
              if (history.checklist?.templateInstructionImage != null)
                instructionImage(
                    history.checklist?.templateInstructionImage ?? ""),
              if (history.checklist?.templateInstructionImage != null)
                const SizedBox(
                  height: 15.0,
                ),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: itemGroups.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final itemGroup = itemGroups[index];
                  return _ItemHistoryCard(
                    itemGroup: itemGroup,
                  );
                },
              ),
              _SignOffSection(data: history)
            ],
          ),
        );
      }),
    );
  }

  Widget instructionImage(String url) {
    final imageUrl = "${ApplicationUrl.baseUrlCheckList}$url";

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          const TText(
            "Instructions",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),

          const SizedBox(height: 6),

          // Instruction text
          const TText(
            "Please review these instructions before checking the points.",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Color(0xFF6B7280),
            ),
          ),

          const SizedBox(height: 14),

          // Image Container
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey.shade200,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: GestureDetector(
              onTap: () => Get.to(() => PhotoViewScreen(imageUrl: imageUrl)),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: double.infinity,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
                errorWidget: (context, url, error) => const SizedBox(
                  height: 150,
                  child: Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<ItemGroupHistoryUIModel> _groupQuestionsByItem(List<Attempts> attempts) {
    // 1. Ensure each question has a valid rowIndex
    for (final attempt in attempts) {
      final questionList = attempt.questions ?? [];
      final Set<int> seenItemIdsInAttempt = {};
      int currentRowIndex = 1;

      for (final q in questionList) {
        if (q.rowIndex != null && q.rowIndex! > 0) {
          continue;
        }

        final id = q.itemId ?? 0;
        if (seenItemIdsInAttempt.contains(id)) {
          currentRowIndex++;
          seenItemIdsInAttempt.clear();
        }
        seenItemIdsInAttempt.add(id);
        q.rowIndex = currentRowIndex;
      }
    }

    // 2. Group question models uniquely by itemId and rowIndex across attempts
    final Map<String, QuestionHistoryUIModel> map = {};

    for (final attempt in attempts) {
      final questionList = attempt.questions ?? [];

      for (int i = 0; i < questionList.length; i++) {
        final q = questionList[i];
        final rIndex = q.rowIndex ?? 1;
        final String key = "${q.itemId}_$rIndex";

        if (!map.containsKey(key)) {
          map[key] = QuestionHistoryUIModel(
            itemId: q.itemId,
            rowIndex: rIndex,
            question: q.question ?? "-",
            photoRequired: q.photoRequired ?? false,
            status: q.status,
            carriedForward: q.carriedForward ?? false,
            responses: [],
          );
        }

        map[key]!.responses.add(
              QuestionResponseUIModel(
                attemptNo: attempt.attemptNo,
                makerRoundNo: attempt.makerRoundNo,
                attemptStatus: attempt.status,
                submittedAt: attempt.submittedAt,
                reviewedAt: attempt.reviewedAt,
                maker: q.maker,
                checker: q.checker,
              ),
            );
      }
    }

    // 3. Group questions into Item Cards
    final Map<int, List<QuestionHistoryUIModel>> itemGroupMap = {};

    for (final qModel in map.values) {
      final rIndex = qModel.rowIndex ?? 1;
      itemGroupMap.putIfAbsent(rIndex, () => []).add(qModel);
    }

    final List<ItemGroupHistoryUIModel> result = [];
    final sortedRowIndexes = itemGroupMap.keys.toList()..sort();

    for (final rIndex in sortedRowIndexes) {
      result.add(ItemGroupHistoryUIModel(
        rowIndex: rIndex,
        questions: itemGroupMap[rIndex]!,
      ));
    }

    return result;
  }
}

class _SignOffSection extends StatelessWidget {
  final SafetyQuestionHistoryModel data;

  const _SignOffSection({
    required this.data,
  });

  String? get _makerTimestamp {
    if (data.checklist?.makerSignedAt?.isNotEmpty == true) {
      return data.checklist!.makerSignedAt;
    }
    if (data.checklist?.makerCreatedAt?.isNotEmpty == true) {
      return data.checklist!.makerCreatedAt;
    }
    if (data.checklist?.submittedAt?.isNotEmpty == true) {
      return data.checklist!.submittedAt;
    }

    final attempts = data.attempts ?? [];
    for (final attempt in attempts.reversed) {
      if (attempt.submittedAt?.isNotEmpty == true) {
        return attempt.submittedAt;
      }
      for (final q in attempt.questions ?? []) {
        if (q.maker?.createdAt?.isNotEmpty == true) {
          return q.maker!.createdAt;
        }
      }
    }

    return data.checklist?.createdAt;
  }

  String? get _checkerTimestamp {
    if (data.checklist?.contractorCheckerSignoff?.signedAt?.isNotEmpty ==
        true) {
      return data.checklist!.contractorCheckerSignoff!.signedAt;
    }
    if (data.checklist?.internalCheckerSignoff?.signedAt?.isNotEmpty == true) {
      return data.checklist!.internalCheckerSignoff!.signedAt;
    }
    if (data.checklist?.checkerSignedAt?.isNotEmpty == true) {
      return data.checklist!.checkerSignedAt;
    }
    if (data.checklist?.checkerCreatedAt?.isNotEmpty == true) {
      return data.checklist!.checkerCreatedAt;
    }
    if (data.checklist?.reviewedAt?.isNotEmpty == true) {
      return data.checklist!.reviewedAt;
    }

    final attempts = data.attempts ?? [];
    for (final attempt in attempts.reversed) {
      if (attempt.reviewedAt?.isNotEmpty == true) {
        return attempt.reviewedAt;
      }
      for (final q in attempt.questions ?? []) {
        if (q.checker?.createdAt?.isNotEmpty == true) {
          return q.checker!.createdAt;
        }
      }
    }

    return null;
  }

  static String _formatTimestamp(String? raw) {
    if (raw == null || raw.trim().isEmpty) return "";
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat("dd MMM yyyy, hh:mm a").format(dt);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final checklist = data.checklist;
    final hasMaker = (checklist?.makerName?.isNotEmpty ?? false) ||
        (checklist?.makerSignature?.isNotEmpty ?? false);

    final hasContractorChecker = checklist?.contractorCheckerSignoff != null &&
        ((checklist?.contractorCheckerSignoff?.actorName?.isNotEmpty ??
                false) ||
            (checklist?.contractorCheckerSignoff?.signature?.isNotEmpty ??
                false));

    final hasInternalChecker = checklist?.internalCheckerSignoff != null &&
        ((checklist?.internalCheckerSignoff?.actorName?.isNotEmpty ?? false) ||
            (checklist?.internalCheckerSignoff?.signature?.isNotEmpty ??
                false));

    final hasStandardChecker = !hasContractorChecker &&
        !hasInternalChecker &&
        ((checklist?.effectiveCheckerName?.isNotEmpty ?? false) ||
            (checklist?.effectiveCheckerSignature?.isNotEmpty ?? false));

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            "Sign Off",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 16),

          /// MAKER
          if (hasMaker) ...[
            _signatureTile(
              title: "CHECKED BY",
              name: checklist?.makerName ?? "-",
              color: const Color(0xffea580c),
              icon: Icons.perm_identity,
              signatureUrl: checklist?.makerSignature,
              timestamp: _makerTimestamp,
            ),
            if (hasContractorChecker ||
                hasInternalChecker ||
                hasStandardChecker)
              const SizedBox(height: 12),
          ],

          /// CONTRACTOR CHECKER
          if (hasContractorChecker) ...[
            _signatureTile(
              title:
                  hasInternalChecker ? "CONTRACTOR VERIFIED BY" : "VERIFIED BY",
              name: checklist?.contractorCheckerSignoff?.actorName ??
                  checklist?.checkerName ??
                  "-",
              color: const Color(0xff2563eb),
              icon: Icons.verified_user_outlined,
              signatureUrl: checklist?.contractorCheckerSignoff?.signature ??
                  checklist?.checkerSignature,
              timestamp: checklist?.contractorCheckerSignoff?.signedAt ??
                  _checkerTimestamp,
            ),
            if (hasInternalChecker) const SizedBox(height: 12),
          ],

          /// INTERNAL CHECKER
          if (hasInternalChecker) ...[
            _signatureTile(
              title:
                  hasContractorChecker ? "INTERNAL VERIFIED BY" : "VERIFIED BY",
              name: checklist?.internalCheckerSignoff?.actorName ?? "-",
              color: const Color(0xff0284c7),
              icon: Icons.verified_user_outlined,
              signatureUrl: checklist?.internalCheckerSignoff?.signature,
              timestamp: checklist?.internalCheckerSignoff?.signedAt ??
                  _checkerTimestamp,
            ),
          ],

          /// STANDARD / FALLBACK CHECKER
          if (hasStandardChecker) ...[
            _signatureTile(
              title: "VERIFIED BY",
              name: checklist?.effectiveCheckerName ??
                  checklist?.checkerName ??
                  "-",
              color: const Color(0xff2563eb),
              icon: Icons.verified_user_outlined,
              signatureUrl: checklist?.effectiveCheckerSignature ??
                  checklist?.checkerSignature,
              timestamp: _checkerTimestamp,
            ),
          ],
        ],
      ),
    );
  }

  Widget _signatureTile({
    required String title,
    required String name,
    required Color color,
    required IconData icon,
    String? signatureUrl,
    String? timestamp,
  }) {
    final formattedTime = _formatTimestamp(timestamp);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TText(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                TText(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (formattedTime.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: TText(
                          formattedTime,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (signatureUrl != null && signatureUrl.isNotEmpty) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () {
                FunctionConstant.showSignaturePopup(
                  title,
                  name,
                  "${ApplicationUrl.baseUrlCheckList}$signatureUrl",
                );
              },
              icon: const Icon(Icons.visibility_outlined, size: 16),
              label: const TText("View"),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChecklistHeaderCard extends StatelessWidget {
  const _ChecklistHeaderCard({
    required this.fields,
  });

  final List<ReportHeaderFields> fields;

  @override
  Widget build(BuildContext context) {
    final visibleFields =
        fields.where((e) => e.visibleInPreview == true).toList()
          ..sort(
            (a, b) => (a.orderIndex ?? 0).compareTo(
              b.orderIndex ?? 0,
            ),
          );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: visibleFields.map((field) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 140,
                  child: TText(
                    field.label ?? "-",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const TText(
                  ": ",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: TText(
                    (field.value ?? "").trim().isEmpty ? "-" : field.value!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader({
    required this.title,
    required this.status,
    required this.totalQuestions,
    required this.totalAttempts,
  });

  final String title;
  final String status;
  final int totalQuestions;
  final int totalAttempts;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TText(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              //   decoration: BoxDecoration(
              //     color: statusColor.withOpacity(.12),
              //     borderRadius: BorderRadius.circular(30),
              //   ),
              //   child: TText(
              //     status,
              //     style: TextStyle(
              //       fontSize: 12,
              //       fontWeight: FontWeight.w600,
              //       color: statusColor,
              //     ),
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: 8),
          TText(
            "$totalQuestions questions · $totalAttempts attempts",
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String value) {
    switch (value.toLowerCase()) {
      case 'submitted':
      case 'pending':
        return const Color(0xFFE58A00);
      case 'approved':
      case 'completed':
        return const Color(0xFF2E7D32);
      case 'rejected':
        return const Color(0xFFC62828);
      default:
        return Colors.blueGrey;
    }
  }
}

class ItemGroupHistoryUIModel {
  final int rowIndex;
  final List<QuestionHistoryUIModel> questions;

  ItemGroupHistoryUIModel({
    required this.rowIndex,
    required this.questions,
  });
}

class _ItemHistoryCard extends StatefulWidget {
  final ItemGroupHistoryUIModel itemGroup;

  const _ItemHistoryCard({
    required this.itemGroup,
  });

  @override
  State<_ItemHistoryCard> createState() => _ItemHistoryCardState();
}

class _ItemHistoryCardState extends State<_ItemHistoryCard> {
  bool isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final itemGroup = widget.itemGroup;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpanded ? const Color(0xFFFF7A22) : const Color(0xFFE5E7EB),
          width: isExpanded ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ──
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() {
                isExpanded = !isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isExpanded
                          ? const Color(0xFFFF7A22)
                          : const Color(0xFFF3F4F6),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: TText(
                      "${itemGroup.rowIndex}",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color:
                            isExpanded ? Colors.white : const Color(0xFF374151),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TText(
                          "Equipment ${itemGroup.rowIndex}",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: isExpanded
                                ? const Color(0xFFFF7A22)
                                : const Color(0xFF111827),
                          ),
                        ),
                        TText(
                          "${itemGroup.questions.length} question(s)",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: isExpanded
                        ? const Color(0xFFFF7A22)
                        : const Color(0xFF9CA3AF),
                  ),
                ],
              ),
            ),
          ),

          // ── Expanded content ──
          if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (int qIndex = 0;
                      qIndex < itemGroup.questions.length;
                      qIndex++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _QuestionHistoryCard(
                        index: qIndex,
                        data: itemGroup.questions[qIndex],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuestionHistoryCard extends StatelessWidget {
  const _QuestionHistoryCard({
    required this.index,
    required this.data,
  });

  final int index;
  final QuestionHistoryUIModel data;

  @override
  Widget build(BuildContext context) {
    final responses = data.responses;

    if (responses.isEmpty) {
      return const SizedBox();
    }

    final latest = responses.last;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFEAEAEA),
        ),
      ),
      child: Column(
        children: [
          /// HEADER
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// QUESTION NO / ITEM BADGE
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF58220),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TText(
                    "Q${index + 1}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// STATUS
                      // Row(
                      //   children: [
                      //     _statusChip(data.status),
                      //     const SizedBox(width: 8),
                      //     if (data.carriedForward == true)
                      //       Container(
                      //         padding: const EdgeInsets.symmetric(
                      //           horizontal: 10,
                      //           vertical: 4,
                      //         ),
                      //         decoration: BoxDecoration(
                      //           color: Colors.blue.shade50,
                      //           borderRadius: BorderRadius.circular(20),
                      //         ),
                      //         child: const TText(
                      //           "Carried Forward",
                      //           style: TextStyle(
                      //             fontSize: 10,
                      //             fontWeight: FontWeight.w600,
                      //             color: Colors.blue,
                      //           ),
                      //         ),
                      //       ),
                      //   ],
                      // ),

                      const SizedBox(height: 10),

                      /// QUESTION
                      TText(
                        data.question ?? "-",
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 14),

                      /// ANSWER CHIP
                      if ((latest.maker?.answer ?? "").isNotEmpty)
                        _answerChip(
                          latest.maker?.answer ?? "",
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          /// MAKER
          if (latest.maker != null &&
              ((latest.maker?.answer ?? "").isNotEmpty ||
                  (latest.maker?.remarks ?? "").isNotEmpty ||
                  (latest.maker?.photoUrl ?? "").isNotEmpty))
            _latestActorView(
              title: "Maker",
              actor: latest.maker!,
            ),

          /// CHECKER
          if (latest.checker != null &&
              ((latest.checker?.answer ?? "").isNotEmpty ||
                  (latest.checker?.remarks ?? "").isNotEmpty ||
                  (latest.checker?.photoUrl ?? "").isNotEmpty))
            _latestActorView(
              title: "Checker",
              actor: latest.checker!,
            ),

          // /// HISTORY BUTTON
          // InkWell(
          //   onTap: onTap,
          //   child: Padding(
          //     padding: const EdgeInsets.symmetric(
          //       horizontal: 14,
          //       vertical: 14,
          //     ),
          //     child: Row(
          //       children: [
          //         Icon(
          //           expanded
          //               ? Icons.keyboard_arrow_up
          //               : Icons.history,
          //           size: 18,
          //           color: Colors.grey.shade700,
          //         ),
          //         const SizedBox(width: 8),
          //         TText(
          //           expanded
          //               ? "Hide History"
          //               : "View Full History (${responses.length})",
          //           style: TextStyle(
          //             fontWeight: FontWeight.w600,
          //             color: Colors.grey.shade800,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
          //
          // /// TIMELINE HISTORY
          // if (expanded) ...[
          //   const Divider(height: 1),
          //
          //   Padding(
          //     padding: const EdgeInsets.all(14),
          //     child: Column(
          //       children: responses
          //           .map(
          //             (e) => _timelineItem(e),
          //       )
          //           .toList(),
          //     ),
          //   ),
          // ],
        ],
      ),
    );
  }

  Widget _latestActorView({
    required String title,
    required dynamic actor,
  }) {
    final remarks = actor.remarks ?? "";

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// HEADER
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFF58220),
                  child: TText(
                    (actor.actorName ?? "U").substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TText(
                        title,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      TText(
                        actor.actorName ?? "-",
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                TText(
                  _formatDate(actor.createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),

            /// REMARKS
            if (remarks.isNotEmpty) ...[
              const SizedBox(height: 12),
              TText(
                remarks,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],

            /// IMAGE
            if ((actor.photoUrl ?? "").isNotEmpty) ...[
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () {
                  Get.to(() => PhotoViewScreen(
                      imageUrl:
                          "${ApplicationUrl.baseUrlCheckList}${actor.photoUrl!}"));
                },
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: CustomImageWidget(
                        url:
                            "${ApplicationUrl.baseUrlCheckList}${actor.photoUrl!}",
                        width: double.infinity,
                        height: 190,
                        errorIconSize: 16.0)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String? status) {
    String value = (status ?? "").toLowerCase();

    /// CLEAN DISPLAY TEXT
    String label;

    if (value.contains("pending")) {
      label = "Pending";
    } else if (value.contains("approved")) {
      label = "Approved";
    } else if (value.contains("completed")) {
      label = "Approved";
    } else if (value.contains("rejected")) {
      label = "Rejected";
    } else if (value.contains("draft")) {
      label = "Draft";
    } else {
      label = "Unknown";
    }

    /// COLORS
    Color bg;
    Color text;

    switch (label.toLowerCase()) {
      case 'approved':
      case 'completed':
        bg = Colors.green.shade50;
        text = Colors.green.shade700;
        break;

      case 'rejected':
        bg = Colors.red.shade50;
        text = Colors.red.shade700;
        break;

      case 'pending':
        bg = Colors.orange.shade50;
        text = Colors.orange.shade700;
        break;

      case 'draft':
        bg = Colors.blue.shade50;
        text = Colors.blue.shade700;
        break;

      default:
        bg = Colors.grey.shade100;
        text = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TText(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 11,
          color: text,
        ),
      ),
    );
  }

  Widget _timelineItem(QuestionResponseUIModel item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// TIMELINE
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Color(0xFFF58220),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 2,
              height: 80,
              color: Colors.grey.shade300,
            ),
          ],
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TText(
                  "Attempt ${item.attemptNo ?? '-'}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                if (item.maker != null)
                  TText(
                    "Maker: ${item.maker?.remarks ?? '-'}",
                    style: TextStyle(
                      color: Colors.grey.shade800,
                    ),
                  ),
                const SizedBox(height: 4),
                if (item.checker != null)
                  TText(
                    "Checker: ${item.checker?.remarks ?? '-'}",
                    style: TextStyle(
                      color: Colors.grey.shade800,
                    ),
                  ),
                const SizedBox(height: 6),
                TText(
                  _formatDate(item.submittedAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _answerChip(String answer) {
    final lower = answer.toLowerCase();

    Color bg;
    Color text;

    if (lower == "yes" || lower == "ok" || lower == "fit") {
      bg = Colors.green.shade700;
      text = Colors.white;
    } else if (lower == "no" || lower == "not ok" || lower == "un fit") {
      bg = Colors.red.shade700;
      text = Colors.white;
    } else if (lower == "n/a") {
      bg = const Color(0xFFFEF3C7);
      text = const Color(0xFFFF7A22);
    } else {
      bg = Colors.white70;
      text = Colors.black;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TText(
        answer.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return "-";

    try {
      final dt = DateTime.parse(raw).toLocal();

      return DateFormat("dd MMM, hh:mm a").format(dt);
    } catch (_) {
      return raw;
    }
  }
}

// class _ResponseTile extends StatelessWidget {
//   const _ResponseTile({required this.data});
//
//   final QuestionResponseUIModel data;
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         if (data.maker != null) _ActorResponseCard(actorLabel: "Maker", actor: data.maker!, badge: data.attemptStatus),
//         if (data.maker != null && data.checker != null) const SizedBox(height: 10),
//         if (data.checker != null) _ActorResponseCard(actorLabel: "Checker", actor: data.checker!),
//       ],
//     );
//   }
// }

class _ActorResponseCard extends StatelessWidget {
  const _ActorResponseCard({
    required this.actorLabel,
    required this.actor,
    this.badge,
  });

  final String actorLabel;
  final Maker actor;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final answer = (actor.answer ?? "").trim();
    final remarks = (actor.remarks ?? "").trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: const Color(0xFFF58220),
          child:
              const Icon(Icons.person_outline, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFCFAF7),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF0E8DD)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TText(
                      "$actorLabel · ${actor.actorName ?? '-'}",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF9A5A17),
                      ),
                    ),
                    if ((actor.roundNo ?? 0) > 0)
                      TText(
                        "Round ${actor.roundNo}",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    if (badge != null && badge!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDEBD2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: TText(
                          badge!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFB26A11),
                          ),
                        ),
                      ),
                  ],
                ),
                if (answer.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5EFE6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TText(
                      answer,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: answer.toLowerCase() == "yes"
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFF5D4037),
                      ),
                    ),
                  ),
                ],
                if (remarks.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  TText(
                    remarks,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    if ((actor.createdAt ?? "").isNotEmpty)
                      TText(
                        _formatDate(actor.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    if ((actor.photoUrl ?? "").isNotEmpty)
                      _miniTag(Icons.image_outlined, "Photo"),
                    if ((actor.signatureUrl ?? "").isNotEmpty)
                      _miniTag(Icons.draw_outlined, "Signature"),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Widget _miniTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade700),
          const SizedBox(width: 4),
          TText(
            text,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return "-";
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat("MMM d, yyyy, hh:mm a").format(dt);
    } catch (_) {
      return raw;
    }
  }
}

class _HistoryLoadingView extends StatelessWidget {
  const _HistoryLoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE7E7E7)),
        ),
      ),
    );
  }
}

class _HistoryEmptyView extends StatelessWidget {
  const _HistoryEmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history_toggle_off,
                size: 54, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const TText(
              "No history available",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            TText(
              "This checklist does not have any previous response history yet.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuestionHistoryUIModel {
  final int? itemId;
  final int? rowIndex;
  final String? question;
  final bool photoRequired;
  final String? status;
  final bool carriedForward;
  final List<QuestionResponseUIModel> responses;

  QuestionHistoryUIModel({
    required this.itemId,
    this.rowIndex,
    required this.question,
    required this.photoRequired,
    required this.status,
    required this.carriedForward,
    required this.responses,
  });
}

class QuestionResponseUIModel {
  final int? attemptNo;
  final int? makerRoundNo;
  final String? attemptStatus;
  final String? submittedAt;
  final String? reviewedAt;
  final Maker? maker;
  final Checker? checker;

  QuestionResponseUIModel({
    this.attemptNo,
    this.makerRoundNo,
    this.attemptStatus,
    this.submittedAt,
    this.reviewedAt,
    this.maker,
    this.checker,
  });
}
