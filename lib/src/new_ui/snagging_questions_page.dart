// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:konstruct/widget/custom_app_bar.dart';

class SnaggingQuestionsPage extends StatelessWidget {
  const SnaggingQuestionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final questions = [
      const SnagQuestionData(
        number: '01',
        question: 'All quality NCR and observations related to RCC closed',
        selectedAnswer: 'YES',
      ),
      const SnagQuestionData(
        number: '02',
        question:
            'Verify surface finish and alignment of all exposed concrete surfaces as per project specs.',
        selectedAnswer: 'NO',
        showEvidence: true,
        evidenceLabel: 'EVIDENCE REQUIRED',
        snagLabel: '1 SNAG RAISED',
      ),
      const SnagQuestionData(
        number: '03',
        question:
            'Expansion joint fillers and sealants are properly installed.',
        selectedAnswer: '',
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5FA),
      appBar: CustomAppBar(title: "Questions"),
      body: SafeArea(
        child: Column(
          children: [
            // const _PageTopTitle(title: 'Snagging Questions'),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      children: [
                        // const _HeaderUserBar(
                        //   name: 'Field Ops',
                        //   subtitle: '',
                        //   showAvatarBadge: false,
                        // ),
                        // const SizedBox(height: 16),
                        Row(
                          children: const [
                            Expanded(
                              child: Text(
                                'Snagging Questions',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF3E5F99),
                                ),
                              ),
                            ),
                            _MiniStatusChip(text: '1 OF 12 DONE'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'RCC Completion Checklist - Unit 402',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF98A2B3),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: const [
                            Expanded(
                              child: _BulkActionButton(
                                icon: Icons.check_rounded,
                                text: 'PASS ALL',
                                active: false,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _BulkActionButton(
                                icon: Icons.close_rounded,
                                text: 'FAIL ALL',
                                active: false,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ...questions.map(
                          (q) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _SnagQuestionCard(data: q),
                          ),
                        ),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                  const _BottomSubmitBar(),
                  // const _BottomNav(selected: 'Snags'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageTopTitle extends StatelessWidget {
  final String title;
  const _PageTopTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Row(
        children: [
          const Icon(Icons.dashboard_customize_outlined,
              color: Colors.white, size: 22),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderUserBar extends StatelessWidget {
  final String name;
  final String subtitle;
  final bool showAvatarBadge;

  const _HeaderUserBar({
    required this.name,
    required this.subtitle,
    required this.showAvatarBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFE9EEF7),
            child: const Icon(
              Icons.person,
              size: 18,
              color: Color(0xFF35507A),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2B3140),
              ),
            ),
          ),
          const Icon(
            Icons.notifications_none_rounded,
            size: 22,
            color: Color(0xFF8590A3),
          ),
        ],
      ),
    );
  }
}

class _SnagQuestionCard extends StatelessWidget {
  final SnagQuestionData data;
  const _SnagQuestionCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.number,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFFD2A548),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data.question,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF475467),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _AnswerBox(
                  label: 'YES',
                  selected: data.selectedAnswer == 'YES',
                  selectedColor: const Color(0xFF0B5ED7),
                  icon: Icons.check_circle_outline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AnswerBox(
                  label: 'NO',
                  selected: data.selectedAnswer == 'NO',
                  selectedColor: const Color(0xFFD94141),
                  icon: Icons.cancel_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AnswerBox(
                  label: 'NA',
                  selected: data.selectedAnswer == 'NA',
                  selectedColor: const Color(0xFF8E97A8),
                  icon: Icons.remove_circle_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!data.showEvidence)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                _InlineAction(
                  icon: Icons.add_photo_alternate_outlined,
                  label: 'Add Image',
                ),
                _InlineAction(
                  icon: Icons.mode_comment_outlined,
                  label: 'Add Comment',
                ),
              ],
            ),
          if (data.showEvidence) ...[
            Row(
              children: [
                Text(
                  data.evidenceLabel!,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB0B8C6),
                  ),
                ),
                const Spacer(),
                Text(
                  data.snagLabel!,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFD94141),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F8FC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE7EAF1)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFF201B18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.image_outlined,
                      color: Colors.white70,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Significant honeycombing observed at the north wall column joint. Structural review required.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: Color(0xFF8E97A8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Center(
              child: _InlineAction(
                icon: Icons.edit_outlined,
                label: 'Edit Snag',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomSubmitBar extends StatelessWidget {
  const _BottomSubmitBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: const Color(0xFF0B5ED7),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.cloud_upload_outlined, size: 18),
                SizedBox(width: 6),
                Text(
                  'Submit Report',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final String selected;
  const _BottomNav({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE8ECF3))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavTile(
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
            selected: selected == 'Dashboard',
          ),
          _NavTile(
            icon: Icons.local_offer_outlined,
            label: 'HOTO',
            selected: selected == 'HOTO',
          ),
          _NavTile(
            icon: Icons.fact_check_outlined,
            label: 'Checklist',
            selected: selected == 'Checklist',
          ),
          _NavTile(
            icon: Icons.change_history_outlined,
            label: 'Snags',
            selected: selected == 'Snags',
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF0B5ED7) : const Color(0xFF99A2B2);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _MiniStatusChip extends StatelessWidget {
  final String text;
  const _MiniStatusChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          color: Color(0xFF5E7BB3),
        ),
      ),
    );
  }
}

class _BulkActionButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool active;

  const _BulkActionButton({
    required this.icon,
    required this.text,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF0B5ED7) : const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E9F1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color: active ? Colors.white : const Color(0xFFA7B0BF),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : const Color(0xFF98A1B2),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerBox extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final IconData icon;

  const _AnswerBox({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      decoration: BoxDecoration(
        color: selected
            ? selectedColor.withValues(alpha: 0.06)
            : const Color(0xFFF9FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? selectedColor : const Color(0xFFE6EAF1),
          width: selected ? 1.4 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 22,
            color: selected ? selectedColor : const Color(0xFF98A1B2),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: selected ? selectedColor : const Color(0xFF7D8798),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineAction extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InlineAction({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: const Color(0xFF8E97A8)),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF8E97A8),
          ),
        ),
      ],
    );
  }
}

class SnagQuestionData {
  final String number;
  final String question;
  final String selectedAnswer;
  final bool showEvidence;
  final String? evidenceLabel;
  final String? snagLabel;

  const SnagQuestionData({
    required this.number,
    required this.question,
    required this.selectedAnswer,
    this.showEvidence = false,
    this.evidenceLabel,
    this.snagLabel,
  });
}
