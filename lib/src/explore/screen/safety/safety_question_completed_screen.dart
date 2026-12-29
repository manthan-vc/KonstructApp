// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/widget/photoView/photo_view.dart';
import '../../../../constant/function_constant.dart';
import '../../../../widget/custom_text_t.dart';
import 'model/safety_question_history_model.dart';
import 'safety_controller.dart';

class SafetyQuestionCompletedScreen extends StatefulWidget {
  const SafetyQuestionCompletedScreen({
    super.key,
    required this.id,
  });

  final String id;

  @override
  State<SafetyQuestionCompletedScreen> createState() =>
      _SafetyQuestionCompletedScreenState();
}

class _SafetyQuestionCompletedScreenState
    extends State<SafetyQuestionCompletedScreen> {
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
      appBar: const CustomAppBar(title: "Checklist History"),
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

        return ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            _HistoryHeader(
              title: history.checklist?.name ?? "Checklist History",
              status: history.checklist?.status ?? "Unknown",
              totalQuestions: totalQuestionCount,
              totalAttempts: history.summary?.attemptCount ?? 0,
            ),
            if ((history.checklist?.reportHeaderFields ?? []).isNotEmpty)
              _ChecklistHeaderCard(
                fields: history.checklist!.reportHeaderFields!,
              ),
            const SizedBox(height: 12),
            ...List.generate(
              itemGroups.length,
              (index) {
                final itemGroup = itemGroups[index];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _ItemHistoryCard(
                    itemGroup: itemGroup,
                  ),
                );
              },
            ),
            _SignOffSection(data: history)
          ],
        );
      }),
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
        if (q.carriedForward == true) continue;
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
  }) {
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
              children: [
                TText(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                TText(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (signatureUrl != null && signatureUrl.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () {
                // Get.to(() => PhotoViewScreen(
                //     imageUrl: "${ApplicationUrl.baseUrlCheckList}$signatureUrl",
                //   ),
                // );
                FunctionConstant.showSignaturePopup(
                  title,
                  name,
                  "${ApplicationUrl.baseUrlCheckList}$signatureUrl",
                );
              },
              icon: const Icon(Icons.visibility_outlined),
              label: const TText("View"),
            ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: TText(
                      field.label ?? "-",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const TText(": "),
                  Expanded(
                    child: TText(
                      (field.value ?? "").trim().isEmpty ? "-" : field.value!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ));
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TText(
                  _statusText(status),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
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
      case 'closed_rejected':
        return const Color(0xFFC62828);
      default:
        return Colors.blueGrey;
    }
  }

  String _statusText(String value) {
    switch (value.toLowerCase()) {
      case 'approved':
      case 'completed':
        return "Approved";
      case 'rejected':
      case 'closed_rejected':
        return "Rejected";
      default:
        return value;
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
    super.key,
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
                    child: Text(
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
                        Text(
                          "Item ${itemGroup.rowIndex}",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: isExpanded
                                ? const Color(0xFFFF7A22)
                                : const Color(0xFF111827),
                          ),
                        ),
                        Text(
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

class _QuestionHistoryCard extends StatefulWidget {
  const _QuestionHistoryCard({
    required this.index,
    required this.data,
  });

  final int index;
  final QuestionHistoryUIModel data;

  @override
  State<_QuestionHistoryCard> createState() => _QuestionHistoryCardState();
}

class _QuestionHistoryCardState extends State<_QuestionHistoryCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final responses = widget.data.responses;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE7E7E7)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() {
                expanded = !expanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      "Q${widget.index + 1}",
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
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
                        Text(
                          widget.data.question ?? "-",
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _statusChip(widget.data.status),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline,
                                  size: 15,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "${responses.length} response${responses.length > 1 ? 's' : ''}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            if (widget.data.carriedForward == true)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F2FF),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  "Carried Forward",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF1565C0),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: Colors.grey.shade700,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: responses
                    .map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ResponseTile(data: e),
                        ))
                    .toList(),
              ),
            ),
          ]
        ],
      ),
    );
  }

  String _friendlyStatus(String? status) {
    final value = (status ?? "").trim().toLowerCase();
    switch (value) {
      case "pending_checker":
      case "submitted":
      case "pending":
        return "Pending";

      case "approved":
      case "completed":
        return "Approved";

      case "rejected":
      case "rejected_by_checker":
      case "closed_rejected":
        return "Rejected";

      case "in_progress":
        return "In Progress";

      default:
        return status
                ?.replaceAll("_", " ")
                .split(" ")
                .map(
                  (e) =>
                      e.isEmpty ? "" : "${e[0].toUpperCase()}${e.substring(1)}",
                )
                .join(" ") ??
            "-";
    }
  }

  Widget _statusChip(String? status) {
    final value = _friendlyStatus(status);

    Color bgColor;
    Color textColor;

    switch (value.toLowerCase()) {
      case 'submitted':
        bgColor = const Color(0xFFFDEBD2);
        textColor = const Color(0xFFB26A11);
        break;
      case 'approved':
      case 'completed':
        bgColor = const Color(0xFFE4F3E6);
        textColor = const Color(0xFF2E7D32);
        break;
      case 'rejected':
        bgColor = const Color(0xFFFBE4E4);
        textColor = const Color(0xFFC62828);
        break;
      case 'pending':
        bgColor = const Color(0xFFFFF3CD);
        textColor = const Color(0xFF8A6D1D);
        break;
      default:
        bgColor = const Color(0xFFEEF1F4);
        textColor = const Color(0xFF5F6B7A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        value,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _ResponseTile extends StatelessWidget {
  const _ResponseTile({required this.data});

  final QuestionResponseUIModel data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (data.maker != null)
          _ActorResponseCard(actorLabel: "Maker", actor: data.maker!),
        if (data.maker != null && data.checker != null)
          const SizedBox(height: 10),
        if (data.checker != null &&
            ((data.checker!.remarks ?? "").trim().isNotEmpty ||
                (data.checker!.photoUrl ?? "").trim().isNotEmpty))
          _ActorResponseCard(
            actorLabel: "Checker",
            actor: data.checker!,
            attemptNo: data.attemptNo,
          ),
      ],
    );
  }
}

class _ActorResponseCard extends StatelessWidget {
  const _ActorResponseCard({
    required this.actorLabel,
    required this.actor,
    this.badge,
    this.attemptNo,
  });

  final String actorLabel;
  final dynamic actor;
  final String? badge;
  final int? attemptNo;

  @override
  Widget build(BuildContext context) {
    final answer = actorLabel == "Maker" ? (actor.answer ?? "").trim() : "";
    final remarks = (actor.remarks ?? "").trim();
    final bool isChecker = actorLabel == "Checker";

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isChecker) ...[
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFF58220),
            child: const Icon(
              Icons.person_outline,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
        ],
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
                    Text(
                      "${actor.actorName ?? '-'}",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF9A5A17),
                      ),
                    ),
                    if ((actor.roundNo ?? 0) > 0)
                      Text(
                        "Attempt ${displayAttemptNo()}",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    if (actor.action != null && actor.action!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isChecker
                              ? const Color(0xFFDBEAFE)
                              : const Color(0xFFFDEBD2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          formatAction(actor.action ?? ""),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isChecker
                                ? const Color(0xFF3B82F6)
                                : const Color(0xFFB26A11),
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
                    child: Text(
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
                  Text(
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
                      Text(
                        _formatDate(actor.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    if ((actor.photoUrl ?? "").isNotEmpty)
                      _miniTag(
                          Icons.image_outlined, "Photo", actor.photoUrl ?? ""),
                    // if ((actor.signatureUrl ?? "").isNotEmpty)
                    //   _miniTag(Icons.draw_outlined, "Signature", actor.signatureUrl ?? ""),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (isChecker) ...[
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFF1D4ED8),
            child: const Icon(
              Icons.person_outline,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      ],
    );
  }

  String formatAction(String? action) {
    if (action == null || action.isEmpty) return "";

    return action.replaceAll("_", " ").toUpperCase();
  }

  int displayAttemptNo() {
    final roundNo = actor.roundNo ?? 1;
    return ((roundNo + 1) ~/ 2);
  }

  static Widget _miniTag(IconData icon, String text, String url) {
    return GestureDetector(
      onTap: () {
        Get.to(() => PhotoViewScreen(
            imageUrl: "${ApplicationUrl.baseUrlCheckList}$url"));
      },
      child: Container(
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
            Text(
              text,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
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
            const Text(
              "No history available",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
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
