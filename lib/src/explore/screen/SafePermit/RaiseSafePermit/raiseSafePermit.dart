// Dart imports:
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/safety/create/contractor_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_question_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_template_model.dart';
import '../safePermitController.dart';
import 'raiseSafePermitController.dart';

class _SectionGroup {
  final dynamic sectionKey;
  final String title;
  final String letter;
  final List<Questions> questions;

  _SectionGroup({
    required this.sectionKey,
    required this.title,
    required this.letter,
    required this.questions,
  });
}

class RaiseSafePermit extends StatefulWidget {
  final List<SafetyTemplateModel>? templates;
  final List<ContractorModel>? contractors;
  const RaiseSafePermit({super.key, this.templates, this.contractors});

  @override
  State<RaiseSafePermit> createState() => _RaiseSafePermitState();
}

class _RaiseSafePermitState extends State<RaiseSafePermit> {
  final RaiseSafePermitController controller =
      Get.isRegistered<RaiseSafePermitController>()
          ? Get.find<RaiseSafePermitController>()
          : Get.put(RaiseSafePermitController());

  final ImagePicker _picker = ImagePicker();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  // Field keys for auto-scrolling to the first missing mandatory field
  final GlobalKey _templateKey = GlobalKey();
  final GlobalKey _typeScopeKey = GlobalKey();
  final GlobalKey _wingKey = GlobalKey();
  final GlobalKey _floorKey = GlobalKey();
  final GlobalKey _areaFlatKey = GlobalKey();
  final GlobalKey _workmenKey = GlobalKey();
  final GlobalKey _contractorKey = GlobalKey();
  final GlobalKey _otherContractorKey = GlobalKey();
  final GlobalKey _startTimeKey = GlobalKey();
  final GlobalKey _endTimeKey = GlobalKey();
  final GlobalKey _ppeKey = GlobalKey();
  final Map<int, GlobalKey> _questionKeys = {};
  final Map<String, GlobalKey> _extraFieldKeys = {};
  final Map<String, GlobalKey> _specialFieldKeys = {};
  final Map<String, GlobalKey> _specialRowKeys = {};

  GlobalKey _getExtraFieldKey(String key) {
    return _extraFieldKeys.putIfAbsent(key, () => GlobalKey());
  }

  GlobalKey _getSpecialFieldKey(String key) {
    return _specialFieldKeys.putIfAbsent(key, () => GlobalKey());
  }

  GlobalKey _getSpecialRowKey(String key) {
    return _specialRowKeys.putIfAbsent(key, () => GlobalKey());
  }
  final GlobalKey _consentKey = GlobalKey();
  final GlobalKey _signatureKey = GlobalKey();

  // Focus nodes for text fields
  final FocusNode _typeScopeFocus = FocusNode();
  final FocusNode _floorFocus = FocusNode();
  final FocusNode _areaFlatFocus = FocusNode();
  final FocusNode _workmenFocus = FocusNode();
  final FocusNode _otherContractorFocus = FocusNode();

  @override
  void dispose() {
    _scrollController.dispose();
    _typeScopeFocus.dispose();
    _floorFocus.dispose();
    _areaFlatFocus.dispose();
    _workmenFocus.dispose();
    _otherContractorFocus.dispose();
    super.dispose();
  }

  GlobalKey _getQuestionKey(int qId) {
    return _questionKeys.putIfAbsent(qId, () => GlobalKey());
  }

  void _expandSectionForQuestion(int qId) {
    final sections =
        _buildSectionGroups(controller.selectedTemplateDetail.value);
    if (sections.isEmpty) return;

    String? targetSecKey;
    for (final sec in sections) {
      for (int i = 0; i < sec.questions.length; i++) {
        final q = sec.questions[i];
        final effectiveId = q.id ?? (i + 1);
        if (effectiveId == qId || q.id == qId) {
          targetSecKey = sec.sectionKey.toString();
          break;
        }
      }
      if (targetSecKey != null) break;
    }

    if (targetSecKey != null) {
      if (controller.isAllSectionsCollapsed.value) {
        for (final sec in sections) {
          final k = sec.sectionKey.toString();
          controller.collapsedSections[k] = (k != targetSecKey);
        }
        controller.isAllSectionsCollapsed.value = false;
      } else {
        controller.collapsedSections[targetSecKey] = false;
      }
    }
  }

  GlobalKey? _resolveFieldKey(String fieldKey) {
    switch (fieldKey) {
      case 'template':
        return _templateKey;
      case 'type_scope':
        return _typeScopeKey;
      case 'wing':
        return _wingKey;
      case 'floor':
        return _floorKey;
      case 'area_flat':
        return _areaFlatKey;
      case 'workmen_count':
        return _workmenKey;
      case 'contractor':
        return _contractorKey;
      case 'other_contractor':
        return _otherContractorKey;
      case 'start_time':
        return _startTimeKey;
      case 'end_time':
        return _endTimeKey;
      case 'ppes':
        return _ppeKey;
      case 'consent':
        return _consentKey;
      case 'signature':
        return _signatureKey;
      default:
        if (fieldKey.startsWith('question_')) {
          final qId = int.tryParse(fieldKey.replaceFirst('question_', ''));
          if (qId != null) {
            return _questionKeys[qId];
          }
        } else if (fieldKey.startsWith('extra_field_')) {
          return _extraFieldKeys[fieldKey.replaceFirst('extra_field_', '')];
        } else if (fieldKey.startsWith('special_row_')) {
          return _specialRowKeys[fieldKey];
        } else if (fieldKey.startsWith('special_')) {
          return _specialFieldKeys[fieldKey];
        }
        return null;
    }
  }

  void _focusInvalidTextField(String fieldKey) {
    switch (fieldKey) {
      case 'type_scope':
        _typeScopeFocus.requestFocus();
        break;
      case 'floor':
        _floorFocus.requestFocus();
        break;
      case 'area_flat':
        _areaFlatFocus.requestFocus();
        break;
      case 'workmen_count':
        _workmenFocus.requestFocus();
        break;
      case 'other_contractor':
        _otherContractorFocus.requestFocus();
        break;
    }
  }

  void _scrollToInvalidField(String fieldKey, {int retryCount = 0}) {
    if (fieldKey.isEmpty) return;

    if (fieldKey.startsWith('question_')) {
      final qId = int.tryParse(fieldKey.replaceFirst('question_', ''));
      if (qId != null) {
        _expandSectionForQuestion(qId);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetContext = _resolveFieldKey(fieldKey)?.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          alignment: 0.18,
        );
        _focusInvalidTextField(fieldKey);
      } else if (retryCount < 2) {
        // Wait one extra frame if an expanded section or conditional field is still mounting
        _scrollToInvalidField(fieldKey, retryCount: retryCount + 1);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.templates != null && widget.templates!.isNotEmpty) {
      controller.templatesList.assignAll(widget.templates!);
    } else if (Get.isRegistered<SafePermitController>()) {
      final safeCtrl = Get.find<SafePermitController>();
      if (safeCtrl.templatesList.isNotEmpty) {
        controller.templatesList.assignAll(safeCtrl.templatesList);
      }
    }
    if (widget.contractors != null && widget.contractors!.isNotEmpty) {
      controller.contractorList.assignAll(widget.contractors!);
    } else if (Get.isRegistered<SafePermitController>()) {
      final safeCtrl = Get.find<SafePermitController>();
      if (safeCtrl.apiContractorsList.isNotEmpty) {
        controller.contractorList.assignAll(safeCtrl.apiContractorsList);
      }
    }
  }

  String _getPermitName(SafetyTemplateModel? item) {
    if (item == null) return '-- Select type of Permit --';
    if (item.name != null && item.name!.trim().isNotEmpty) {
      return item.name!.trim();
    }
    if (item.title != null && item.title!.trim().isNotEmpty) {
      return item.title!.trim();
    }
    if (item.rawJson != null) {
      final raw = item.rawJson!;
      final candidate = (raw['name'] ??
              raw['template_name'] ??
              raw['title'] ??
              raw['category_name'] ??
              raw['display_name'])
          ?.toString();
      if (candidate != null && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    if (item.categoryName != null && item.categoryName!.trim().isNotEmpty) {
      return item.categoryName!.trim();
    }
    if (item.templateCode != null && item.templateCode!.trim().isNotEmpty) {
      return item.templateCode!.trim();
    }
    return '';
  }

  Future<void> _pickImage(int questionId, ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (image != null) {
        if (!controller.questionPhotos.containsKey(questionId)) {
          controller.questionPhotos[questionId] = [];
        }
        controller.questionPhotos[questionId]!.add(File(image.path));
        controller.questionPhotos.refresh();
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F9),
        appBar: AppBar(
          backgroundColor: ColorConstant.primary,
          elevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: 76,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  ColorConstant.primary,
                  ColorConstant.primary.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
          title: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back,
                      color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.security_outlined,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Raise Safe Permit',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Obx(
                      () => Text(
                        controller.projectName.value.isNotEmpty
                            ? controller.projectName.value
                            : 'Safety Checklist & Compliance',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: Obx(() {
          Widget bodyChild;
          if (controller.isRoleLoading.value) {
            bodyChild = KeyedSubtree(
              key: const ValueKey('raise_role_shimmer'),
              child: _buildFullScreenShimmer(),
            );
          } else if (!controller.isMaker.value) {
            bodyChild = KeyedSubtree(
              key: const ValueKey('raise_restricted'),
              child: _buildAccessRestrictedView(),
            );
          } else {
            bodyChild = Form(
              key: _formKey,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ─── Step A: Permit Type Selection ────────────────────
                    _buildFadeSlideIn(
                      id: 'step_a',
                      delayMs: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSectionHeaderCard(
                            letter: 'A',
                            title: 'PERMIT CATEGORY & TYPE',
                            subtitle:
                                'Select the type of work permit to raise',
                            isRequired: true,
                          ),
                          const SizedBox(height: 8),
                          _buildSelectPermitCard(),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ─── Dynamic Detail Content ───────────────────────────
                    Obx(() {
                      Widget detailChild;
                      if (controller.isTemplateDetailLoading.value) {
                        detailChild = KeyedSubtree(
                          key: const ValueKey('tpl_detail_shimmer'),
                          child: _buildTemplateDetailShimmer(),
                        );
                      } else if (controller.selectedTemplate.value == null) {
                        detailChild = KeyedSubtree(
                          key: const ValueKey('tpl_detail_empty'),
                          child: _buildFadeSlideIn(
                            id: 'empty_prompt',
                            delayMs: 60,
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.assignment_turned_in_outlined,
                                      size: 40, color: Color(0xFF94A3B8)),
                                  SizedBox(height: 10),
                                  Text(
                                    'Select a Permit to Begin',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Choose the permit type above to load location details, PPE requirements, and safety checkpoints.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF94A3B8),
                                      height: 1.35,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      } else {
                        final detail = controller.selectedTemplateDetail.value;
                        final permitDesc = _resolvePermitDescription(
                            detail, controller.selectedTemplate.value);
                        final tplIdKey =
                            controller.selectedTemplate.value?.id ?? 0;

                        detailChild = KeyedSubtree(
                          key: ValueKey('tpl_detail_loaded_$tplIdKey'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Permit Details Card (FORMAT NO, REVISION NO, ISSUED DATE, REF NO, PROJECT, PTW NO)
                              _buildFadeSlideIn(
                                id: 'meta_$tplIdKey',
                                delayMs: 0,
                                child: _buildPermitMetaCard(detail),
                              ),

                              // Permit Information Banner
                              if (permitDesc.isNotEmpty)
                                _buildFadeSlideIn(
                                  id: 'desc_$tplIdKey',
                                  delayMs: 50,
                                  child: _buildPermitDescriptionCard(permitDesc),
                                ),

                              // ─── Step B: Work Details & Location ──────────────
                              _buildFadeSlideIn(
                                id: 'step_b_$tplIdKey',
                                delayMs: 90,
                                child: _buildSectionHeaderCard(
                                  letter: 'B',
                                  title: 'WORK DETAILS & LOCATION',
                                  subtitle:
                                      'Provide scope of work, wing, floor & workforce',
                                  isRequired: true,
                                ),
                              ),
                        const SizedBox(height: 8),
                        _buildPermitDetailsCard(detail),

                        const SizedBox(height: 16),

                        // ─── Step C: Safety Checklist ───────────────────
                        _buildSectionHeaderCard(
                          letter: 'C',
                          title: 'SAFETY CHECKPOINTS',
                          subtitle:
                              'Inspect and respond to all compliance questions',
                          isRequired: true,
                          trailing: InkWell(
                            onTap: () {
                              controller.isAllSectionsCollapsed.toggle();
                            },
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 3),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.unfold_less_rounded,
                                      size: 14, color: Color(0xFFFF7A22)),
                                  const SizedBox(width: 4),
                                  Obx(
                                    () => Text(
                                      controller.isAllSectionsCollapsed.value
                                          ? 'Expand All'
                                          : 'Collapse All',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFFF7A22),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildChecklistPointsCard(detail),

                        // ─── Step D: Special Sections (if available) ────
                        if (_hasSpecialSections(detail)) ...[
                          const SizedBox(height: 16),
                          _buildSectionHeaderCard(
                            letter: 'D',
                            title: 'SPECIAL SECTIONS & CONTROLS',
                            subtitle:
                                'Atmospheric monitoring, isolation & special requirements',
                            isRequired: false,
                          ),
                          const SizedBox(height: 8),
                          _buildSpecialSectionsCard(detail),
                        ],

                        const SizedBox(height: 16),

                        // ─── Step D/E: Permit Declaration & Maker Signature ────
                        _buildSectionHeaderCard(
                          letter: _hasSpecialSections(detail) ? 'E' : 'D',
                          title: 'PERMIT DECLARATION & MAKER SIGNATURE',
                          subtitle:
                              'Confirm safety verifications & provide digital signature',
                          isRequired: true,
                        ),
                        const SizedBox(height: 8),
                        _buildMakerDeclarationAndSignatureCard(),

                        const SizedBox(height: 32),
                      ],
                    ),
                  );
                }

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: detailChild,
                );
              }),
            ],
          ),
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: bodyChild,
    );
  }),
  bottomNavigationBar: Obx(() {
    final bool visible = controller.isMaker.value &&
        controller.selectedTemplate.value != null &&
        !controller.isTemplateDetailLoading.value;
    if (!visible) {
      return const AnimatedSwitcher(
        duration: Duration(milliseconds: 220),
        child: SizedBox.shrink(key: ValueKey('bottom_empty')),
      );
    }
    final isSubmitting = controller.isSubmitting.value;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      child: Container(
        key: const ValueKey('bottom_actions'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              child: isSubmitting
                  ? Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF7A22).withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Processing Permit...',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Row(
                      children: [
                        // Save as Draft Button
                        Expanded(
                          flex: 1,
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final ok = await controller.submitSafePermit(
                                  context: context,
                                  isDraft: true,
                                );
                                if (!ok &&
                                    controller
                                        .invalidFieldKey.value.isNotEmpty) {
                                  _scrollToInvalidField(
                                      controller.invalidFieldKey.value);
                                }
                              },
                              icon: const Icon(
                                Icons.save_outlined,
                                size: 18,
                                color: Color(0xFF475569),
                              ),
                              label: const Text(
                                'Save Draft',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFFCBD5E1),
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Submit Permit Button
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final ok = await controller.submitSafePermit(
                                  context: context,
                                  isDraft: false,
                                );
                                if (!ok &&
                                    controller
                                        .invalidFieldKey.value.isNotEmpty) {
                                  _scrollToInvalidField(
                                      controller.invalidFieldKey.value);
                                }
                              },
                              icon: const Icon(
                                Icons.send_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Submit Permit',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF7A22),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
        }),
      ),
    );
  }

  // ─── Section Header Card ──────────────────────────────────────
  Widget _buildSectionHeaderCard({
    required String letter,
    required String title,
    required String subtitle,
    bool isRequired = false,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF4169F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                letter,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    text: title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                      letterSpacing: 0.3,
                    ),
                    children: [
                      if (isRequired)
                        const TextSpan(
                          text: '\u00A0*',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
    );
  }

  // ─── Resolve Permit Description ──────────────────────────────
  String _resolvePermitDescription(
      SafetyQuestionModel? detail, SafetyTemplateModel? template) {
    final desc = detail?.description ??
        template?.description ??
        detail?.rawJson?['description']?.toString() ??
        template?.rawJson?['description']?.toString();
    if (desc != null && desc.trim().isNotEmpty) {
      return desc.trim();
    }
    final name = (template?.name ?? detail?.title ?? '').toLowerCase();
    if (name.contains('blast')) {
      return 'Blasting permit covers surface preparation, cutting, and removal using propelled abrasive or explosives. All safety checks must be verified before and after operations.';
    } else if (name.contains('hot')) {
      return 'Hot Work permit covers welding, cutting, grinding, and brazing with potential spark/fire hazards.';
    } else if (name.contains('height')) {
      return 'Height Work permit covers any work at elevated locations requiring fall arrest and scaffolding inspection.';
    } else if (name.contains('confined')) {
      return 'Confined space entry requiring gas testing, ventilation, and access control.';
    }
    return '';
  }

  // ─── Permit Description Banner ───────────────────────────────
  Widget _buildPermitDescriptionCard(String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 18, color: Color(0xFFD97706)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF92400E),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getFormatNo(SafetyQuestionModel? detail) {
    final val = detail?.reportHeaderMeta?.formatNo ??
        detail?.rawJson?['format_no']?.toString() ??
        detail?.rawJson?['report_header_meta']?['format_no']?.toString() ??
        controller.selectedTemplate.value?.rawJson?['format_no']?.toString();
    if (val != null && val.trim().isNotEmpty) return val.trim();
    return 'ADL-OH&S-P008';
  }

  String _getRevisionNo(SafetyQuestionModel? detail) {
    final val = detail?.reportHeaderMeta?.revisionNo ??
        detail?.rawJson?['revision_no']?.toString() ??
        detail?.rawJson?['report_header_meta']?['revision_no']?.toString() ??
        controller.selectedTemplate.value?.rawJson?['revision_no']?.toString();
    if (val != null && val.trim().isNotEmpty) return val.trim();
    return 'R0';
  }

  String _getIssuedDate(SafetyQuestionModel? detail) {
    final val = detail?.reportHeaderMeta?.issuedDate ??
        detail?.rawJson?['issued_date_text']?.toString() ??
        detail?.rawJson?['issued_date']?.toString() ??
        detail?.rawJson?['report_header_meta']?['issued_date']?.toString() ??
        controller.selectedTemplate.value?.rawJson?['issued_date_text']
            ?.toString();
    if (val != null && val.trim().isNotEmpty) return val.trim();
    return '1st September 25';
  }

  String _getRefNo(SafetyQuestionModel? detail) {
    final val = detail?.reportHeaderMeta?.customField13 ??
        detail?.reportHeaderMeta?.inspectionReportPrefix ??
        detail?.rawJson?['ref_no']?.toString() ??
        detail?.rawJson?['sop_no']?.toString() ??
        detail?.rawJson?['reference_no']?.toString() ??
        detail?.rawJson?['report_header_meta']?['ref_no']?.toString() ??
        controller.selectedTemplate.value?.rawJson?['ref_no']?.toString();
    if (val != null && val.trim().isNotEmpty) return val.trim();
    return 'ADL-OH&S-SOP-04';
  }

  Widget _buildMetaRow(Widget left, Widget right) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 8),
          Expanded(child: right),
        ],
      ),
    );
  }

  Widget _buildFadeSlideIn({
      required Widget child,
      required String id,
      int delayMs = 0,
    }) {
      final int totalMs = 300 + delayMs;
      final double start = (delayMs / totalMs).clamp(0.0, 0.45);
      return TweenAnimationBuilder<double>(
        key: ValueKey('anim_$id'),
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: totalMs),
        curve: Interval(start, 1.0, curve: Curves.easeOutCubic),
        builder: (context, value, widgetChild) {
          return Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, (1.0 - value) * 12),
              child: widgetChild,
            ),
          );
        },
        child: child,
      );
    }

    Widget _shimmerBox({
      double? width,
      required double height,
      double radius = 8,
    }) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    Widget _buildFullScreenShimmer() {
      return Shimmer.fromColors(
        baseColor: const Color(0xFFE2E8F0),
        highlightColor: const Color(0xFFF8FAFC),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Step A Header Skeleton
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    _shimmerBox(width: 34, height: 34, radius: 10),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _shimmerBox(width: 170, height: 13, radius: 6),
                          const SizedBox(height: 6),
                          _shimmerBox(width: 220, height: 10, radius: 5),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Permit Type Dropdown Card Skeleton
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBox(width: 120, height: 12, radius: 5),
                    const SizedBox(height: 8),
                    _shimmerBox(height: 46, radius: 10),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildTemplateDetailShimmerContent(),
            ],
          ),
        ),
      );
    }

    Widget _buildTemplateDetailShimmer() {
      return Shimmer.fromColors(
        baseColor: const Color(0xFFE2E8F0),
        highlightColor: const Color(0xFFF8FAFC),
        child: _buildTemplateDetailShimmerContent(),
      );
    }

    Widget _buildTemplateDetailShimmerContent() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Permit Details Meta Card Skeleton
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBox(width: 105, height: 13, radius: 6),
                const SizedBox(height: 12),
                for (int r = 0; r < 3; r++) ...[
                  if (r > 0) const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _shimmerBox(height: 46, radius: 8)),
                      const SizedBox(width: 8),
                      Expanded(child: _shimmerBox(height: 46, radius: 8)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Description Banner Skeleton
          _shimmerBox(height: 62, radius: 12),
          const SizedBox(height: 14),
          // Step B Header Skeleton
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _shimmerBox(width: 34, height: 34, radius: 10),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shimmerBox(width: 185, height: 13, radius: 6),
                      const SizedBox(height: 6),
                      _shimmerBox(width: 230, height: 10, radius: 5),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Work Details Form Card Skeleton
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: _shimmerBox(height: 44, radius: 10)),
                    const SizedBox(width: 10),
                    Expanded(child: _shimmerBox(height: 44, radius: 10)),
                  ],
                ),
                const SizedBox(height: 12),
                _shimmerBox(height: 44, radius: 10),
                const SizedBox(height: 12),
                _shimmerBox(height: 68, radius: 10),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Checklist Question Cards Skeleton
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBox(width: 160, height: 13, radius: 6),
                const SizedBox(height: 12),
                _shimmerBox(height: 74, radius: 10),
                const SizedBox(height: 10),
                _shimmerBox(height: 74, radius: 10),
              ],
            ),
          ),
        ],
      );
    }

  Widget _buildMetaTile(String label, String value, {bool isLoading = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF94A3B8),
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          isLoading
              ? Shimmer.fromColors(
                  baseColor: const Color(0xFFE2E8F0),
                  highlightColor: const Color(0xFFF8FAFC),
                  child: Container(
                    width: 110,
                    height: 13,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    height: 1.25,
                  ),
                  softWrap: true,
                ),
        ],
      ),
    );
  }

  // ─── Permit Details Header Card ──────────────────────────────
  Widget _buildPermitMetaCard(SafetyQuestionModel? detail) {
    final formatNo = _getFormatNo(detail);
    final revisionNo = _getRevisionNo(detail);
    final issuedDate = _getIssuedDate(detail);
    final refNo = _getRefNo(detail);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Permit Details',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          _buildMetaRow(
            _buildMetaTile('FORMAT NO.', formatNo),
            _buildMetaTile('REVISION NO.', revisionNo),
          ),
          const SizedBox(height: 8),
          _buildMetaRow(
            _buildMetaTile('ISSUED DATE', issuedDate),
            _buildMetaTile('REF NO.', refNo),
          ),
          const SizedBox(height: 8),
          Obx(
            () => _buildMetaRow(
              _buildMetaTile(
                'PROJECT',
                controller.projectName.value.isNotEmpty
                    ? controller.projectName.value
                    : 'Project A',
              ),
              _buildMetaTile(
                'PTW NO.',
                controller.reservedPtwNo.value,
                isLoading: controller.isReserveNumberLoading.value,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── 1. Select Permit Dropdown Card ───────────────────────────
  Widget _buildSelectPermitCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel('Work Permit Type *'),
          const SizedBox(height: 6),
          Obx(() {
            final isLoading = controller.isTemplatesLoading.value;
            final selected = controller.selectedTemplate.value;
            final list = controller.templatesList;

            SafetyTemplateModel? currentValue;
            if (selected != null) {
              try {
                currentValue =
                    list.firstWhere((item) => item.id == selected.id);
              } catch (_) {
                currentValue = null;
              }
            }

            final bool isInvalid =
                controller.invalidFieldKey.value == 'template';
            return Container(
              key: _templateKey,
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isInvalid
                      ? const Color(0xFFEF4444)
                      : const Color(0xFFE2E8F0),
                  width: isInvalid ? 1.6 : 1.1,
                ),
              ),
              child: isLoading
                  ? Shimmer.fromColors(
                      baseColor: const Color(0xFFE2E8F0),
                      highlightColor: const Color(0xFFF8FAFC),
                      child: Row(
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              height: 14,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : DropdownButtonHideUnderline(
                      child: DropdownButton<SafetyTemplateModel>(
                        isExpanded: true,
                        value: currentValue,
                        hint: const Text(
                          '-- Select type of Permit --',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 22,
                          color: Color(0xFF64748B),
                        ),
                        items: list.map((SafetyTemplateModel item) {
                          final displayName = _getPermitName(item);
                          return DropdownMenuItem<SafetyTemplateModel>(
                            value: item,
                            child: Row(
                              children: [
                                const Icon(Icons.verified_outlined,
                                    size: 16, color: Color(0xFFFF7A22)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    displayName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF0F172A),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (SafetyTemplateModel? newValue) {
                          controller.clearValidationError('template');
                          controller.selectedTemplate.value = newValue;
                          if (newValue?.id != null) {
                            controller.fetchTemplateDetail(newValue!.id!);
                          }
                        },
                      ),
                    ),
            );
          }),
        ],
      ),
    );
  }

  // ─── 2. Permit Details Card ───────────────────────────────────
  Widget _buildPermitDetailsCard(SafetyQuestionModel? detail) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Permit Applicant & Organization / Contractor (Non-editable Auto-filled Fields)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Permit Applicant *
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: const TextSpan(
                        text: 'Permit Applicant',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                        children: [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: Color(0xFFEF4444),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Obx(
                        () => Text(
                          controller.applicantName.value.isNotEmpty
                              ? controller.applicantName.value
                              : 'Safety Maker',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Auto-filled from your profile',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Organization / Contractor *
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: const TextSpan(
                        text: 'Organization / Contractor',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                        children: [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: Color(0xFFEF4444),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Obx(
                        () => Text(
                          controller.projectName.value.isNotEmpty
                              ? controller.projectName.value
                              : (controller.contractorName.value.isNotEmpty
                                  ? controller.contractorName.value
                                  : 'Project A'),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Contractor',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Type & Scope of Work
          Obx(() {
            final scopeLabel =
                controller.configuredLabels['scope_of_work'] ??
                    'Type & Scope of Work';
            return _buildFieldLabel('$scopeLabel *');
          }),
          const SizedBox(height: 6),
          Obx(() {
            final isInvalid =
                controller.invalidFieldKey.value == 'type_scope';
            return Container(
              key: _typeScopeKey,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isInvalid
                      ? const Color(0xFFEF4444)
                      : const Color(0xFFE2E8F0),
                  width: isInvalid ? 1.6 : 1.0,
                ),
              ),
              child: TextField(
                controller: controller.typeAndScopeCtrl,
                focusNode: _typeScopeFocus,
                maxLines: 2,
                style:
                    const TextStyle(fontSize: 12.5, color: Color(0xFF0F172A)),
                decoration: const InputDecoration(
                  hintText: 'Enter description & scope of work...',
                  hintStyle:
                      TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  contentPadding: EdgeInsets.all(10),
                  border: InputBorder.none,
                ),
              ),
            );
          }),

          // Template-configured Extra Fields (e.g. equipment_machineries)
          Obx(() {
            final extraFields = controller.configuredExtraFields;
            if (extraFields.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: extraFields
                  .map((field) => _buildConfiguredExtraField(field))
                  .toList(),
            );
          }),

          const SizedBox(height: 14),

          // Location Row (Wing, Floor, Area/Flat)
          _buildFieldLabel('Work Location *'),
          const SizedBox(height: 6),
          Row(
            children: [
              // Wing Dropdown
              Expanded(
                flex: 4,
                child: Obx(
                  () {
                    final isInvalid =
                        controller.invalidFieldKey.value == 'wing';
                    return Container(
                      key: _wingKey,
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isInvalid
                              ? const Color(0xFFEF4444)
                              : const Color(0xFFE2E8F0),
                          width: isInvalid ? 1.6 : 1.0,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: () {
                          if (controller.isProjectBuildingLoading.value) {
                            return Row(
                              children: const [
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFFF7A22),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Loading...',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            );
                          }

                          String currentValue = controller.selectedWing.value;
                          if (!controller.wingsList.contains(currentValue)) {
                            currentValue = controller.wingsList.isNotEmpty
                                ? controller.wingsList.first
                                : 'Select Wing';
                          }

                          return DropdownButton<String>(
                            isExpanded: true,
                            value: currentValue,
                            icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: Color(0xFF64748B)),
                            items: controller.wingsList.map((String wing) {
                              return DropdownMenuItem<String>(
                                value: wing,
                                child: Text(
                                  wing,
                                  style: const TextStyle(
                                      fontSize: 12, color: Color(0xFF334155)),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                controller.selectedWing.value = val;
                                if (val != 'Select Wing' &&
                                    val.trim().isNotEmpty &&
                                    val != 'No buildings available') {
                                  controller.clearValidationError('wing');
                                }
                              }
                            },
                          );
                        }(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Floor
              Expanded(
                flex: 3,
                child: Obx(() => Container(
                      key: _floorKey,
                      child: _buildTextInput(
                        controller: controller.floorCtrl,
                        focusNode: _floorFocus,
                        hint: 'Floor',
                        icon: Icons.stairs_outlined,
                        height: 44,
                        hasError:
                            controller.invalidFieldKey.value == 'floor',
                      ),
                    )),
              ),
              const SizedBox(width: 8),
              // Area / Flat
              Expanded(
                flex: 4,
                child: Obx(() => Container(
                      key: _areaFlatKey,
                      child: _buildTextInput(
                        controller: controller.areaFlatCtrl,
                        focusNode: _areaFlatFocus,
                        hint: 'Area / Flat',
                        icon: Icons.meeting_room_outlined,
                        height: 44,
                        hasError:
                            controller.invalidFieldKey.value == 'area_flat',
                      ),
                    )),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Row 3: Workmen Count * & Contractor *
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Workmen Count *
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('Workmen Count *'),
                    const SizedBox(height: 6),
                    Obx(() => Container(
                          key: _workmenKey,
                          child: _buildTextInput(
                            controller: controller.workmenCountCtrl,
                            focusNode: _workmenFocus,
                            hint: '0',
                            icon: Icons.groups_outlined,
                            keyboardType: TextInputType.number,
                            height: 44,
                            hasError: controller.invalidFieldKey.value ==
                                'workmen_count',
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Right: Contractor *
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('Contractor *'),
                    const SizedBox(height: 6),
                    Obx(() {
                      final bool lockToPrefContractor =
                          controller.isLockedContractor;
                      final String lockedName =
                          controller.rawContractorPref.value.trim();

                      final List<String> dropdownOptions;
                      if (lockToPrefContractor) {
                        dropdownOptions = [lockedName];
                      } else {
                        dropdownOptions = [
                          'Internal (Assigned to Internal Team)',
                        ];
                        for (final c in controller.contractorList) {
                          final name = c.name?.trim() ?? '';
                          if (name.isNotEmpty &&
                              !dropdownOptions.contains(name) &&
                              name.toLowerCase() != 'other') {
                            dropdownOptions.add(name);
                          }
                        }
                        dropdownOptions.add('Other');
                      }

                      final bool isOther = !lockToPrefContractor &&
                          controller.selectedContractor.value == 'Other';

                      String currentVal = lockToPrefContractor
                          ? lockedName
                          : controller.selectedContractor.value;
                      if (!dropdownOptions.contains(currentVal)) {
                        currentVal = dropdownOptions.first;
                      }

                      final bool isContractorInvalid =
                          controller.invalidFieldKey.value == 'contractor';
                      return Container(
                        key: _contractorKey,
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isContractorInvalid
                                ? const Color(0xFFEF4444)
                                : (isOther
                                    ? const Color(0xFFFF7A22)
                                    : const Color(0xFFE2E8F0)),
                            width: isContractorInvalid
                                ? 1.6
                                : (isOther ? 1.4 : 1.0),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: currentVal,
                            disabledHint: Text(
                              lockedName,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF334155),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: Color(0xFF64748B),
                            ),
                            items: dropdownOptions.map((String opt) {
                              return DropdownMenuItem<String>(
                                value: opt,
                                child: Text(
                                  opt,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF334155),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: lockToPrefContractor
                                ? null
                                : (val) {
                                    if (val != null) {
                                      controller.selectedContractor.value = val;
                                      controller
                                          .clearValidationError('contractor');
                                      if (val != 'Other') {
                                        controller.clearValidationError(
                                            'other_contractor');
                                      }
                                    }
                                  },
                          ),
                        ),
                      );
                    }),
                    Obx(() {
                      if (controller.isLockedContractor ||
                          controller.selectedContractor.value != 'Other') {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          _buildFieldLabel('Enter Contractor Name *'),
                          const SizedBox(height: 6),
                          Container(
                            key: _otherContractorKey,
                            child: _buildTextInput(
                              controller: controller.otherContractorCtrl,
                              focusNode: _otherContractorFocus,
                              hint: 'Enter Contractor Name',
                              icon: Icons.business_outlined,
                              height: 44,
                              hasError: controller.invalidFieldKey.value ==
                                  'other_contractor',
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Permit Start Time * & Permit End Time *
          _buildPermitTimeRow(),

          const SizedBox(height: 16),

          // Required PPEs
          _buildFieldLabel('Required PPEs *'),
          const SizedBox(height: 8),
          Obx(() {
            final isPpeInvalid = controller.invalidFieldKey.value == 'ppes';
            return Container(
              key: _ppeKey,
              width: double.infinity,
              padding: isPpeInvalid ? const EdgeInsets.all(8) : EdgeInsets.zero,
              decoration: isPpeInvalid
                  ? BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFEF4444),
                        width: 1.5,
                      ),
                    )
                  : null,
              child: _buildPpeChips(),
            );
          }),
        ],
      ),
    );
  }

  // ─── 3. Checklist Points Card ─────────────────────────────────
  Widget _buildChecklistPointsCard(SafetyQuestionModel? detail) {
    final sections = _buildSectionGroups(detail);

    if (sections.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text(
            'No checklist questions available for this permit.',
            style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Section badges bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: sections.map((sec) {
              return Container(
                margin: const EdgeInsets.only(right: 6, bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Text(
                  '${sec.title} (${sec.questions.length})',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 4),

        // Accordion Sections List
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sections.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, sIdx) {
            final section = sections[sIdx];
            return _buildSectionContainer(section, sIdx);
          },
        ),
      ],
    );
  }

  // ─── Build Section Container ──────────────────────────────────
  Widget _buildSectionContainer(_SectionGroup section, int sectionIndex) {
    final secKey = section.sectionKey.toString();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Title Header
          InkWell(
            onTap: () {
              final current = controller.collapsedSections[secKey] ?? false;
              controller.collapsedSections[secKey] = !current;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0), width: 0.8),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7A22).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        section.letter,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFFF7A22),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      section.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${section.questions.length}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Obx(() {
                    final isGlobalCollapsed =
                        controller.isAllSectionsCollapsed.value;
                    final isSecCollapsed = isGlobalCollapsed ||
                        (controller.collapsedSections[secKey] ?? false);

                    return Icon(
                      isSecCollapsed
                          ? Icons.keyboard_arrow_right_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: const Color(0xFF64748B),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Questions inside this section
          Obx(() {
            final isGlobalCollapsed = controller.isAllSectionsCollapsed.value;
            final isSecCollapsed = isGlobalCollapsed ||
                (controller.collapsedSections[secKey] ?? false);

            if (isSecCollapsed) {
              return const SizedBox.shrink();
            }

            if (section.questions.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(14),
                child: Center(
                  child: Text(
                    'No questions in this section.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: section.questions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, qIndex) {
                final q = section.questions[qIndex];
                final displayNum = qIndex + 1;
                final bool showTbt = (sectionIndex == 0 && qIndex == 0);
                return _buildQuestionItem(q, displayNum, showTbt: showTbt);
              },
            );
          }),
        ],
      ),
    );
  }

  // ─── Dynamic Section Helper ──────────────────────────────────
  List<_SectionGroup> _buildSectionGroups(SafetyQuestionModel? detail) {
    final allQuestions = detail?.questions ?? [];
    if (allQuestions.isEmpty) return [];

    final definedSections = detail?.sections ?? [];
    final List<_SectionGroup> result = [];
    final letters = [
      'A',
      'B',
      'C',
      'D',
      'E',
      'F',
      'G',
      'H',
      'I',
      'J',
      'K',
      'L',
      'M'
    ];

    // Group questions by section ID or name
    final Map<dynamic, List<Questions>> groups = {};
    for (final q in allQuestions) {
      final key = q.sectionId ?? q.section ?? 'default';
      if (!groups.containsKey(key)) {
        groups[key] = [];
      }
      groups[key]!.add(q);
    }

    final Set<dynamic> processedKeys = {};

    // 1. Process sections defined in detail.sections first
    for (int i = 0; i < definedSections.length; i++) {
      final sec = definedSections[i];
      final secId = sec.id;
      final qList = groups[secId] ??
          groups[secId?.toString()] ??
          (secId is int ? groups[int.tryParse(secId.toString())] : null) ??
          [];

      processedKeys.add(secId);
      processedKeys.add(secId?.toString());
      if (secId is int) processedKeys.add(secId);

      final letter = i < letters.length ? letters[i] : '${i + 1}';
      String rawTitle = sec.title ?? sec.name ?? 'Section $letter';

      String finalTitle = rawTitle.trim();
      final hasLetterPrefix =
          RegExp(r'^[A-Z0-9][\.\-\:]\s*', caseSensitive: false)
              .hasMatch(finalTitle);
      if (!hasLetterPrefix) {
        finalTitle = '$letter. $finalTitle';
      }

      qList.sort((a, b) {
        final orderA = a.sortOrder ?? a.orderIndex ?? a.id ?? 0;
        final orderB = b.sortOrder ?? b.orderIndex ?? b.id ?? 0;
        return orderA.compareTo(orderB);
      });

      result.add(_SectionGroup(
        sectionKey: secId ?? 'sec_$i',
        title: finalTitle,
        letter: letter,
        questions: qList,
      ));
    }

    // 2. Process any remaining question groups
    int remainingIndex = result.length;
    groups.forEach((key, qList) {
      if (processedKeys.contains(key) ||
          processedKeys.contains(key.toString())) {
        return;
      }

      final letter = remainingIndex < letters.length
          ? letters[remainingIndex]
          : '${remainingIndex + 1}';

      String secTitle = '';
      if (qList
          .any((q) => q.sectionName != null && q.sectionName!.isNotEmpty)) {
        secTitle = qList
            .firstWhere(
                (q) => q.sectionName != null && q.sectionName!.isNotEmpty)
            .sectionName!;
      }
      if (secTitle.isEmpty) {
        secTitle = 'Section $letter';
      }

      String finalTitle = secTitle.trim();
      final hasLetterPrefix =
          RegExp(r'^[A-Z0-9][\.\-\:]\s*', caseSensitive: false)
              .hasMatch(finalTitle);
      if (!hasLetterPrefix) {
        finalTitle = '$letter. $finalTitle';
      }

      qList.sort((a, b) {
        final orderA = a.sortOrder ?? a.orderIndex ?? a.id ?? 0;
        final orderB = b.sortOrder ?? b.orderIndex ?? b.id ?? 0;
        return orderA.compareTo(orderB);
      });

      result.add(_SectionGroup(
        sectionKey: key,
        title: finalTitle,
        letter: letter,
        questions: qList,
      ));
      remainingIndex++;
    });

    return result;
  }

  TextEditingController _getCommentController(int qId) {
    if (!controller.questionComments.containsKey(qId)) {
      controller.questionComments[qId] = TextEditingController();
    }
    return controller.questionComments[qId]!;
  }

  TextEditingController _getTextAnswerController(int qId) {
    if (!controller.questionTextAnswers.containsKey(qId)) {
      controller.questionTextAnswers[qId] =
          TextEditingController(text: controller.questionAnswers[qId] ?? '');
    }
    return controller.questionTextAnswers[qId]!;
  }

  // ─── Single Question Card Item ────────────────────────────────
  Widget _buildQuestionItem(Questions q, int index, {bool showTbt = false}) {
    final qId = q.id ?? index;
    final questionText = q.text ?? q.question ?? 'Checklist Point';
    final options = (q.options != null && q.options!.isNotEmpty)
        ? q.options!
        : ['YES', 'NO', 'N/A'];
    final String qInputType = (q.rawJson?['input_type'] ??
            q.inputType ??
            q.type ??
            'single_choice')
        .toString()
        .trim()
        .toLowerCase();
    final bool isTextQuestion =
        qInputType == 'text' || qInputType == 'textarea';

    final commentCtrl = _getCommentController(qId);
    final textAnswerCtrl =
        isTextQuestion ? _getTextAnswerController(qId) : null;

    return Obx(() {
      final isInvalid =
          controller.invalidFieldKey.value == 'question_$qId';
      return Container(
        key: _getQuestionKey(qId),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isInvalid
                ? const Color(0xFFEF4444)
                : const Color(0xFFE2E8F0),
            width: isInvalid ? 1.6 : 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── 1. Question Header: Circle number + Text ──────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF7A22),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  questionText,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    height: 1.35,
                  ),
                ),
              ),
              if (showTbt) ...[
                const SizedBox(width: 8),
                Obx(() {
                  final isSaved = controller.isTbtAttendanceSaved.value;
                  return InkWell(
                    onTap: () {
                      controller.initTbtAttendance(
                        detail: controller.selectedTemplateDetail.value,
                        template: controller.selectedTemplate.value,
                      );
                      _showTbtAttendanceDialog(context);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSaved ? const Color(0xFFFFF7ED) : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFFF7A22),
                          width: 1.1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSaved) ...[
                            const Icon(Icons.check_circle_rounded,
                                size: 12, color: Color(0xFFFF7A22)),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            isSaved
                                ? 'TBT Attendance (Saved)'
                                : 'TBT Attendance',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFF7A22),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),

          const SizedBox(height: 14),

          // ─── 2. Answer Input (Text Box or Single-Choice Options) ─────
          if (isTextQuestion) ...[
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isInvalid
                      ? const Color(0xFFEF4444)
                      : const Color(0xFFCBD5E1),
                  width: isInvalid ? 1.4 : 1.0,
                ),
              ),
              child: TextField(
                controller: textAnswerCtrl,
                minLines: 2,
                maxLines: 4,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF0F172A),
                ),
                onChanged: (val) {
                  controller.questionAnswers[qId] = val;
                  if (val.trim().isNotEmpty) {
                    controller.clearValidationError('question_$qId');
                  }
                },
                decoration: const InputDecoration(
                  isDense: true,
                  hintText: 'Enter your answer...',
                  hintStyle: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: InputBorder.none,
                ),
              ),
            ),
          ] else ...[
            Obx(() {
              final currentAnswer = controller.questionAnswers[qId];

              return Row(
                children: options.map((opt) {
                  final upper = opt.toUpperCase();
                  final isSelected = currentAnswer != null &&
                      currentAnswer.toUpperCase() == upper;

                  Color activeColor = const Color(0xFF10B981);
                  Color unselectedBg = const Color(0xFFF0FDF4);
                  Color unselectedBorder = const Color(0xFFBBF7D0);

                  if (upper == 'NO') {
                    activeColor = const Color(0xFFEF4444);
                    unselectedBg = const Color(0xFFFEF2F2);
                    unselectedBorder = const Color(0xFFFECACA);
                  } else if (upper == 'N/A' || upper == 'NA') {
                    activeColor = const Color(0xFFF59E0B);
                    unselectedBg = const Color(0xFFFFFBEB);
                    unselectedBorder = const Color(0xFFFDE68A);
                  }

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        controller.questionAnswers[qId] = opt;
                        controller.clearValidationError('question_$qId');
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? activeColor : unselectedBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? activeColor : unselectedBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          opt,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : (upper == 'NO'
                                    ? const Color(0xFFDC2626)
                                    : upper == 'YES'
                                        ? const Color(0xFF059669)
                                        : const Color(0xFFD97706)),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ],

          const SizedBox(height: 14),

          // ─── 3. Comment Field ──────────────────────────────────────────
          const Text(
            'Comment',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TextField(
              controller: commentCtrl,
              maxLines: null,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF0F172A)),
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'Add comment...',
                hintStyle: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: InputBorder.none,
              ),
            ),
          ),

          const SizedBox(height: 14),

          // ─── 4. Photo Attachment Section ──────────────────────────────
          const Text(
            'Attach permit checklist photo',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Select from Gallery Button
              InkWell(
                onTap: () => _pickImage(qId, ImageSource.gallery),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFED7AA)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.cloud_upload_outlined,
                          size: 16, color: Color(0xFFFF7A22)),
                      SizedBox(width: 6),
                      Text(
                        'Select from Gallery',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFF7A22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Take Photo Button
              InkWell(
                onTap: () => _pickImage(qId, ImageSource.camera),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7A22),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.camera_alt_rounded,
                          size: 16, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        'Take Photo',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Attached Photos Preview Tray
          Obx(() {
            final photos = controller.questionPhotos[qId] ?? [];
            if (photos.isEmpty) return const SizedBox.shrink();

            return Container(
              margin: const EdgeInsets.only(top: 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: photos.map((file) {
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: 52,
                      height: 52,
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              file,
                              width: 52,
                              height: 52,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: InkWell(
                              onTap: () {
                                controller.questionPhotos[qId]?.remove(file);
                                controller.questionPhotos.refresh();
                              },
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close,
                                    size: 10, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          }),

          const SizedBox(height: 14),

          // ─── 5. Discussion & Logs Box ─────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.chat_bubble_outline_rounded,
                        size: 14, color: Color(0xFFFF7A22)),
                    SizedBox(width: 6),
                    Text(
                      'Discussion & Logs',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildDiscussionContent(q, qId),
              ],
            ),
          ),
        ],
      ),
    );
    });
  }

  // ─── Discussion & Logs Content Helper ─────────────────────────
  Widget _buildDiscussionContent(Questions q, int qId) {
    final List<Widget> items = [];
    final raw = q.rawJson ?? {};

    // 1. Discussions / Logs from Model or rawJson
    final rawDiscussions = q.discussions ??
        raw['discussions'] ??
        raw['discussion_logs'] ??
        raw['logs'] ??
        raw['comments'];

    if (rawDiscussions != null && rawDiscussions is List) {
      for (final d in rawDiscussions) {
        String author = 'User';
        String role = '';
        String message = '';
        String time = '';

        if (d is Map) {
          author = (d['user_name'] ??
                  d['author'] ??
                  d['name'] ??
                  d['user'] ??
                  'User')
              .toString();
          role = (d['role'] ?? d['user_role'] ?? '').toString();
          message =
              (d['message'] ?? d['comment'] ?? d['text'] ?? d['remark'] ?? '')
                  .toString();
          time =
              (d['created_at'] ?? d['timestamp'] ?? d['time'] ?? '').toString();
        } else {
          message = d.toString();
        }

        if (message.trim().isNotEmpty) {
          items.add(_buildDiscussionBubble(
            author: author,
            role: role.isNotEmpty
                ? role
                : (author.toLowerCase().contains('checker')
                    ? 'Checker'
                    : 'Maker'),
            message: message.trim(),
            time: time,
          ));
        }
      }
    }

    // 2. Checker comments from API
    final checkerMsg = q.checkerComment ??
        raw['checker_comment']?.toString() ??
        raw['checker_remarks']?.toString() ??
        raw['checker_remark']?.toString();
    if (checkerMsg != null && checkerMsg.trim().isNotEmpty) {
      items.add(_buildDiscussionBubble(
        author: 'Safety Checker',
        role: 'Checker',
        message: checkerMsg.trim(),
        time: '',
      ));
    }

    // 3. Maker comments from API
    final makerMsg = q.makerComment ??
        raw['maker_comment']?.toString() ??
        raw['maker_remarks']?.toString() ??
        raw['maker_remark']?.toString();
    if (makerMsg != null && makerMsg.trim().isNotEmpty) {
      items.add(_buildDiscussionBubble(
        author: 'Safety Maker',
        role: 'Maker',
        message: makerMsg.trim(),
        time: '',
      ));
    }

    if (items.isEmpty) {
      return const Text(
        'No discussion yet.',
        style: TextStyle(
          fontSize: 11.5,
          fontStyle: FontStyle.italic,
          color: Color(0xFF94A3B8),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items,
    );
  }

  Widget _buildDiscussionBubble({
    required String author,
    required String role,
    required String message,
    String time = '',
  }) {
    final isChecker = role.toLowerCase().contains('checker') ||
        author.toLowerCase().contains('checker');
    final tagBg = isChecker ? const Color(0xFFEFF6FF) : const Color(0xFFFFF7ED);
    final tagBorder =
        isChecker ? const Color(0xFFBFDBFE) : const Color(0xFFFED7AA);
    final tagText =
        isChecker ? const Color(0xFF1D4ED8) : const Color(0xFFC2410C);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: tagBg,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: tagBorder),
                    ),
                    child: Text(
                      role.isNotEmpty
                          ? role
                          : (isChecker ? 'Checker' : 'Maker'),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: tagText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    author,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              if (time.isNotEmpty)
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF94A3B8),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF334155),
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  // ─── PPE Mobile Chips ─────────────────────────────────────────
  Widget _buildConfiguredExtraField(Map<String, dynamic> field) {
    final String key = field['key'].toString();
    final String label = field['label'].toString();
    final String fieldType = field['field_type'].toString();
    final bool isRequired = field['required'] == true;
    final String placeholder = field['placeholder'].toString();
    final List<Map<String, String>> options =
        (field['options'] as List? ?? [])
            .whereType<Map>()
            .map((e) => {
                  'value': (e['value'] ?? '').toString(),
                  'label': (e['label'] ?? e['value'] ?? '').toString(),
                })
            .toList();

    final ctrl = controller.extraFieldControllers.putIfAbsent(
      key,
      () => TextEditingController(
          text: (field['default_value'] ?? '').toString()),
    );

    return Padding(
      key: _getExtraFieldKey(key),
      padding: const EdgeInsets.only(top: 14),
      child: Obx(() {
        final bool isInvalid =
            controller.invalidFieldKey.value == 'extra_field_$key';

        if (fieldType == 'select' || fieldType == 'dropdown') {
          final currentVal = controller.extraFieldSelectValues[key] ?? '';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldLabel(isRequired ? '$label *' : label),
              const SizedBox(height: 6),
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isInvalid
                        ? const Color(0xFFEF4444)
                        : const Color(0xFFE2E8F0),
                    width: isInvalid ? 1.6 : 1.0,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: options.any((o) => o['value'] == currentVal)
                        ? currentVal
                        : null,
                    hint: Text(
                      placeholder.isNotEmpty
                          ? placeholder
                          : 'Select $label',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF94A3B8)),
                    ),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 20, color: Color(0xFF64748B)),
                    items: options.map((opt) {
                      return DropdownMenuItem<String>(
                        value: opt['value'],
                        child: Text(
                          opt['label'] ?? '',
                          style: const TextStyle(
                              fontSize: 12.5, color: Color(0xFF0F172A)),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        ctrl.text = val;
                        controller.extraFieldSelectValues[key] = val;
                        controller.clearValidationError('extra_field_$key');
                      }
                    },
                  ),
                ),
              ),
            ],
          );
        }

        final bool isNumber = fieldType == 'number' ||
            fieldType == 'integer' ||
            fieldType == 'decimal';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel(isRequired ? '$label *' : label),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isInvalid
                      ? const Color(0xFFEF4444)
                      : const Color(0xFFE2E8F0),
                  width: isInvalid ? 1.6 : 1.0,
                ),
              ),
              child: TextField(
                controller: ctrl,
                keyboardType: isNumber
                    ? TextInputType.number
                    : TextInputType.text,
                maxLines: isNumber ? 1 : 2,
                minLines: 1,
                style:
                    const TextStyle(fontSize: 12.5, color: Color(0xFF0F172A)),
                onChanged: (val) {
                  if (val.trim().isNotEmpty) {
                    controller.clearValidationError('extra_field_$key');
                  }
                },
                decoration: InputDecoration(
                  hintText: placeholder.isNotEmpty
                      ? placeholder
                      : 'Enter $label...',
                  hintStyle:
                      const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildPpeChips() {
    return Obx(() {
      final list = controller.activePpeList.isNotEmpty
          ? controller.activePpeList
          : controller.defaultPpeList;
      return Wrap(
        spacing: 6,
        runSpacing: 6,
        children: list.map((ppe) {
          final isChecked = controller.selectedPpes[ppe] ?? false;

          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              final next = !isChecked;
              controller.selectedPpes[ppe] = next;
              if (next) {
                controller.clearValidationError('ppes');
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isChecked
                    ? const Color(0xFFFFF7ED)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isChecked
                      ? const Color(0xFFFF7A22)
                      : const Color(0xFFE2E8F0),
                  width: isChecked ? 1.2 : 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isChecked
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 13,
                    color: isChecked
                        ? const Color(0xFFFF7A22)
                        : const Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    ppe,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isChecked ? FontWeight.w700 : FontWeight.w500,
                      color: isChecked
                          ? const Color(0xFFFF7A22)
                          : const Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  // ─── Permit Start Time & End Time Row ─────────────────────────
  Widget _buildPermitTimeRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 320;
        final startWidget = Container(
          key: _startTimeKey,
          child: _buildTimeField(
            label: 'Permit Start Time *',
            hintSubtitle: 'Time when permit work will commence',
            onTap: () async {
              final initial =
                  controller.permitStartTime.value ?? TimeOfDay.now();
              final picked = await showTimePicker(
                context: context,
                initialTime: initial,
              );
              if (picked != null) {
                controller.permitStartTime.value = picked;
                controller.clearValidationError('start_time');
              }
            },
          ),
        );

        final endWidget = Container(
          key: _endTimeKey,
          child: _buildTimeField(
            label: 'Permit End Time *',
            hintSubtitle: 'Time when permit work will conclude',
            onTap: () async {
              final initial = controller.permitEndTime.value ??
                  (controller.permitStartTime.value ?? TimeOfDay.now());
              final picked = await showTimePicker(
                context: context,
                initialTime: initial,
              );
              if (picked != null) {
                controller.permitEndTime.value = picked;
                controller.clearValidationError('end_time');
              }
            },
          ),
        );

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              startWidget,
              const SizedBox(height: 12),
              endWidget,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: startWidget),
            const SizedBox(width: 12),
            Expanded(child: endWidget),
          ],
        );
      },
    );
  }

  Widget _buildTimeField({
    required String label,
    required String hintSubtitle,
    required VoidCallback onTap,
  }) {
    final isStart = label.contains('Start');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label.replaceAll('*', '').trim(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
            children: const [
              TextSpan(text: ' '),
              TextSpan(
                text: '*',
                style: TextStyle(
                  color: Color(0xFFEF4444),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Obx(() {
            final isSet = isStart
                ? controller.permitStartTime.value != null
                : controller.permitEndTime.value != null;
            final display = isStart
                ? controller.displayStartTime
                : controller.displayEndTime;

            final isInvalid = controller.invalidFieldKey.value ==
                (isStart ? 'start_time' : 'end_time');

            return Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isInvalid
                      ? const Color(0xFFEF4444)
                      : (isSet
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFE2E8F0)),
                  width: isInvalid ? 1.6 : (isSet ? 1.2 : 1.0),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      display,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isSet ? FontWeight.w600 : FontWeight.w500,
                        color: isSet
                            ? const Color(0xFF0F172A)
                            : const Color(0xFF94A3B8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: isSet
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF64748B),
                  ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        Text(
          hintSubtitle,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  // ─── Helper Inputs & Labels ───────────────────────────────────
  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Color(0xFF334155),
      ),
    );
  }

  Widget _buildTextInput({
    required TextEditingController controller,
    required String hint,
    FocusNode? focusNode,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    double height = 44,
    bool hasError = false,
  }) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasError ? const Color(0xFFEF4444) : const Color(0xFFE2E8F0),
          width: hasError ? 1.6 : 1.0,
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 12, color: Color(0xFF0F172A)),
        decoration: InputDecoration(
          isDense: true,
          prefixIcon: icon != null
              ? Icon(icon, size: 16, color: const Color(0xFF94A3B8))
              : null,
          prefixIconConstraints:
              const BoxConstraints(minWidth: 22, minHeight: 22),
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  // ─── Special Sections Helpers & UI ───────────────────────────
  bool _hasSpecialSections(SafetyQuestionModel? detail) {
    if (detail?.specialSections != null &&
        detail!.specialSections!.isNotEmpty) {
      return true;
    }
    final raw = detail?.rawJson ?? controller.selectedTemplate.value?.rawJson;
    if (raw != null) {
      if (raw['special_sections'] is List &&
          (raw['special_sections'] as List).isNotEmpty) {
        return true;
      }
      if (raw['specialSections'] is List &&
          (raw['specialSections'] as List).isNotEmpty) {
        return true;
      }
    }
    final templateName =
        (controller.selectedTemplate.value?.name ?? detail?.title ?? '')
            .toUpperCase();
    if (templateName.contains('CONFINED') || templateName.contains('SPACE')) {
      return true;
    }
    return false;
  }

  List<SpecialSection> _resolveSpecialSections(SafetyQuestionModel? detail) {
    if (detail?.specialSections != null &&
        detail!.specialSections!.isNotEmpty) {
      return detail.specialSections!;
    }
    final raw = detail?.rawJson ?? controller.selectedTemplate.value?.rawJson;
    final List<SpecialSection> list = [];

    dynamic rawList = raw?['special_sections'] ?? raw?['specialSections'];
    if (rawList == null && raw?['data'] is Map) {
      rawList = (raw!['data'] as Map)['special_sections'] ??
          (raw['data'] as Map)['specialSections'];
    }

    if (rawList != null && rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(SpecialSection.fromJson(item));
        } else if (item is Map) {
          list.add(SpecialSection.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    // Default Confined Space gas testing section if not already populated
    final templateName =
        (controller.selectedTemplate.value?.name ?? detail?.title ?? '')
            .toUpperCase();
    if (list.isEmpty &&
        (templateName.contains('CONFINED') || templateName.contains('SPACE'))) {
      list.add(SpecialSection(
        id: 101,
        title: 'Special Permit Requirements',
        name: 'Special Permit Requirements',
        sectionType: 'gas_testing',
        description:
            'Test Required - Atmospheric & Gas Monitoring before and during entry',
        headers: [
          'S.No',
          'Gas Test Result',
          'Permissible Limit (Without BA)',
          'Reading',
          'Remark',
          'Carried Out By Contractor EHS Coordinator'
        ],
        rows: [
          {
            's_no': 1,
            'gas_name': 'Explosivity',
            'permissible_limit': '1% LEL',
            'reading': '',
            'remark': '',
            'carried_out_by': '-',
          },
          {
            's_no': 2,
            'gas_name': 'Carbon Monoxide (CO)',
            'permissible_limit': '50ppm Max',
            'reading': '',
            'remark': '',
            'carried_out_by': '-',
          },
          {
            's_no': 3,
            'gas_name': 'Oxygen (O2)',
            'permissible_limit': '19.5 – 21%',
            'reading': '',
            'remark': '',
            'carried_out_by': '-',
          },
          {
            's_no': 4,
            'gas_name': 'Carbon Dioxide',
            'permissible_limit': '1200ppm Max',
            'reading': '',
            'remark': '',
            'carried_out_by': '-',
          },
          {
            's_no': 5,
            'gas_name': 'Others (H2S)',
            'permissible_limit': '10ppm Max',
            'reading': '',
            'remark': '',
            'carried_out_by': '-',
          },
          {
            's_no': 6,
            'gas_name': 'Temperature',
            'permissible_limit': '-',
            'reading': '',
            'remark': '',
            'carried_out_by': '-',
          },
        ],
      ));
    }

    return list;
  }

  TextEditingController _getSpecialSectionTextController(String key,
      {String defaultValue = ''}) {
    if (!controller.specialSectionValues.containsKey(key)) {
      controller.specialSectionValues[key] =
          TextEditingController(text: defaultValue);
    }
    return controller.specialSectionValues[key]!;
  }

  Widget _buildSpecialSectionsCard(SafetyQuestionModel? detail) {
    final sections = _resolveSpecialSections(detail);

    if (sections.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sections.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, idx) {
        final sec = sections[idx];
        return _buildSingleSpecialSectionContainer(sec, idx);
      },
    );
  }

  Widget _buildSingleSpecialSectionContainer(SpecialSection sec, int secIdx) {
    final secKey = (sec.key != null && sec.key!.trim().isNotEmpty)
        ? sec.key!.trim()
        : 'spec_sec_${sec.id ?? secIdx}';
    final title = sec.title ?? sec.name ?? 'Special Permit Requirements';

    final isConditionalGroup = (sec.sectionType == 'conditional_group') ||
        (sec.rawJson?['type'] == 'conditional_group') ||
        (sec.rawJson?['condition_field'] != null);

    // Extract table rows if available (only for actual table / gas test sections)
    final rows = _resolveSectionRows(sec, secKey);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ─── Header ─────────────────────────────────────────────
          InkWell(
            onTap: () {
              final current = controller.collapsedSections[secKey] ?? false;
              controller.collapsedSections[secKey] = !current;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0), width: 0.8),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Center(
                      child: Icon(
                        isConditionalGroup
                            ? Icons.electric_bolt_outlined
                            : Icons.science_outlined,
                        size: 17,
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isConditionalGroup
                                ? 'ISOLATION CONTROLS'
                                : (sec.sectionType != null &&
                                        sec.sectionType!.isNotEmpty
                                    ? sec.sectionType!
                                        .toUpperCase()
                                        .replaceAll('_', ' ')
                                    : 'TEST REQUIRED'),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Obx(() {
                    final isCollapsed =
                        controller.collapsedSections[secKey] ?? false;
                    return Icon(
                      isCollapsed
                          ? Icons.keyboard_arrow_right_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 22,
                      color: const Color(0xFF64748B),
                    );
                  }),
                ],
              ),
            ),
          ),

          // ─── Body ───────────────────────────────────────────────
          Obx(() {
            final isCollapsed = controller.collapsedSections[secKey] ?? false;
            if (isCollapsed) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Conditional Group Section (Component to be Isolated, etc.)
                  if (isConditionalGroup)
                    _buildConditionalGroupSection(sec, secKey)
                  // 2. Gas Test / Table Section
                  else if (rows.isNotEmpty) ...[
                    // Sub-header: "Test Required" banner
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFDBEAFE)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.biotech_rounded,
                              size: 16, color: Color(0xFF2563EB)),
                          const SizedBox(width: 8),
                          const Text(
                            'Test Required',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E40AF),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border:
                                  Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Text(
                              '${rows.length} Parameters',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, rIdx) {
                        final row = rows[rIdx];
                        return _buildGasTestMobileCard(row, rIdx, secKey);
                      },
                    ),
                  ]
                  // 3. Regular Fields
                  else if (sec.fields != null && sec.fields!.isNotEmpty)
                    _buildSpecialSectionFields(sec, secKey)
                  // 4. Sub-questions
                  else if (sec.questions != null &&
                      sec.questions!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildSpecialSectionQuestions(sec, secKey),
                  ]
                  // 5. Fallback Generic JSON
                  else if (sec.rawJson != null)
                    _buildSpecialSectionGenericJson(sec.rawJson!, secKey),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Conditional Group Special Section Renderer ───────────────
  Widget _buildConditionalGroupSection(SpecialSection sec, String secKey) {
    final raw = sec.rawJson ?? {};
    final conditionField = (raw['condition_field'] as Map<String, dynamic>?) ??
        (raw['conditionField'] as Map<String, dynamic>?) ??
        {};
    final conditionKey =
        conditionField['key']?.toString() ?? 'isolation_required';
    final fullConditionKey = '${secKey}_$conditionKey';
    final leftLabel = (raw['left_label'] ??
            raw['leftLabel'] ??
            conditionField['label'] ??
            sec.title ??
            'Component to be isolated:')
        .toString();
    final isRequired = conditionField['required'] == true;
    final conditionalTitle = (raw['conditional_title'] ??
            raw['conditionalTitle'] ??
            'If Yes - Special measure/requirements:')
        .toString();

    // Parse options: YES / NO
    final rawOptions = (conditionField['options'] as List?) ??
        [
          {'label': 'YES', 'value': 'yes'},
          {'label': 'NO', 'value': 'no'},
        ];

    final conditionCtrl =
        _getSpecialSectionTextController(fullConditionKey, defaultValue: 'no');

    // Read the Rx observable so the surrounding Obx automatically updates
    final isToggleYes = controller.specialSectionToggles[fullConditionKey] ??
        (conditionCtrl.text.toLowerCase() == 'yes');
    final currentSelected = isToggleYes ? 'yes' : 'no';

    // Check condition match
    final showWhen = (raw['show_when'] as Map<String, dynamic>?) ??
        (raw['showWhen'] as Map<String, dynamic>?);
    final showWhenValue =
        (showWhen?['value'] ?? 'yes').toString().toLowerCase().trim();
    final isConditionMet = currentSelected == showWhenValue;

    // Fields list
    final fieldsList = (raw['fields'] as List? ?? []).map((f) {
      if (f is Map<String, dynamic>) return f;
      if (f is Map) return Map<String, dynamic>.from(f);
      return <String, dynamic>{};
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Top Condition Row ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: leftLabel,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                      children: [
                        if (isRequired)
                          const TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: Color(0xFFEF4444),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Radio buttons for YES / NO
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: rawOptions.map((opt) {
                    final optMap = opt is Map
                        ? Map<String, dynamic>.from(opt)
                        : {'label': opt.toString(), 'value': opt.toString()};
                    final optLabel =
                        (optMap['label'] ?? optMap['value'] ?? '').toString();
                    final optVal = (optMap['value'] ?? optMap['label'] ?? '')
                        .toString()
                        .toLowerCase();
                    final isSelected = currentSelected == optVal;

                    return InkWell(
                      onTap: () {
                        conditionCtrl.text = optVal;
                        controller.specialSectionValues[fullConditionKey] =
                            conditionCtrl;
                        controller.specialSectionToggles[fullConditionKey] =
                            (optVal == 'yes');
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              optLabel,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? const Color(0xFF0F172A)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFFF7A22)
                                      : const Color(0xFF94A3B8),
                                  width: 2,
                                ),
                              ),
                              child: isSelected
                                  ? Center(
                                      child: Container(
                                        width: 9,
                                        height: 9,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFFFF7A22),
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // ─── If Yes: Render Conditional Fields inside same container ───
          if (isConditionMet) ...[
            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (conditionalTitle.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        conditionalTitle,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),

                  // Render each field in conditional fields list
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: fieldsList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, fIdx) {
                      final field = fieldsList[fIdx];
                      return _buildConditionalFieldItem(field, secKey);
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Individual Conditional Field Item Renderer ──────────────
  Widget _buildConditionalFieldItem(Map<String, dynamic> field, String secKey) {
    final key = field['key']?.toString() ?? '';
    final rawLabel = (field['label'] ?? key).toString().trim();
    final cleanLabel = rawLabel.endsWith('*')
        ? rawLabel.substring(0, rawLabel.length - 1).trim()
        : rawLabel;
    final bool isRequired = field['required'] == true;
    final fieldType = (field['field_type'] ?? field['type'] ?? 'text')
        .toString()
        .toLowerCase();
    final placeholder = field['placeholder']?.toString() ?? '';
    final fullFieldKey = '${secKey}_$key';
    final String errKey = 'special_${secKey}_$key';

    final ctrl = _getSpecialSectionTextController(fullFieldKey,
        defaultValue: field['default_value']?.toString() ?? '');

    return Obx(() {
      // Sub-conditional check (e.g. show_when: energy_to_be_isolated == 'other')
      final showWhen = (field['show_when'] as Map<String, dynamic>?) ??
          (field['showWhen'] as Map<String, dynamic>?);
      if (showWhen != null) {
        final targetField = showWhen['field']?.toString() ?? '';
        final targetValue =
            (showWhen['value'] ?? '').toString().toLowerCase().trim();
        final parentVal = (controller
                    .specialSectionSelectValues['${secKey}_$targetField'] ??
                controller.specialSectionValues['${secKey}_$targetField']?.text ??
                '')
            .toLowerCase()
            .trim();
        if (parentVal != targetValue) {
          return const SizedBox.shrink();
        }
      }

      final String backendErrMsg =
          controller.backendFieldErrors[errKey] ?? '';
      final bool isInvalid =
          controller.invalidFieldKey.value == errKey || backendErrMsg.isNotEmpty;

      // 1. Select / Dropdown
      if (fieldType == 'select' ||
          fieldType == 'dropdown' ||
          (field['options'] is List && (field['options'] as List).isNotEmpty)) {
        final rawOptions = field['options'] as List? ?? [];
        final List<Map<String, String>> optionsList = [];
        for (final opt in rawOptions) {
          if (opt is Map) {
            optionsList.add({
              'label': (opt['label'] ?? opt['value'] ?? '').toString(),
              'value': (opt['value'] ?? opt['label'] ?? '').toString(),
            });
          } else if (opt != null) {
            optionsList.add({
              'label': opt.toString(),
              'value': opt.toString(),
            });
          }
        }

        final selectedVal =
            controller.specialSectionSelectValues[fullFieldKey] ?? ctrl.text;

        return Column(
          key: _getSpecialFieldKey(errKey),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                text: cleanLabel,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
                children: [
                  if (isRequired)
                    const TextSpan(
                      text: '\u00A0*',
                      style: TextStyle(
                        color: Color(0xFFEF4444),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isInvalid
                      ? const Color(0xFFEF4444)
                      : const Color(0xFFCBD5E1),
                  width: isInvalid ? 1.5 : 1.0,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: optionsList.any((e) => e['value'] == selectedVal)
                      ? selectedVal
                      : null,
                  hint: Text(
                    placeholder.isNotEmpty ? placeholder : 'Select Option',
                    style: const TextStyle(
                        fontSize: 12.5, color: Color(0xFF64748B)),
                  ),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded,
                      size: 20, color: Color(0xFF64748B)),
                  items: optionsList.map((opt) {
                    return DropdownMenuItem<String>(
                      value: opt['value'],
                      child: Text(
                        opt['label']!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      ctrl.text = val;
                      controller.specialSectionValues[fullFieldKey] = ctrl;
                      controller.specialSectionSelectValues[fullFieldKey] = val;
                      controller.specialSectionToggles['${fullFieldKey}_toggle'] =
                          true;
                      controller.clearValidationError(errKey);
                    }
                  },
                ),
              ),
            ),
          ],
        );
      }

      // 2. Text Input (including name_signature, text, etc.)
      return Column(
        key: _getSpecialFieldKey(errKey),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: cleanLabel,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
              children: [
                if (isRequired)
                  const TextSpan(
                    text: '\u00A0*',
                    style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isInvalid
                    ? const Color(0xFFEF4444)
                    : const Color(0xFFCBD5E1),
                width: isInvalid ? 1.5 : 1.0,
              ),
            ),
            child: TextField(
              controller: ctrl,
              onChanged: (val) {
                if (val.trim().isNotEmpty) {
                  controller.clearValidationError(errKey);
                }
              },
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: placeholder.isNotEmpty ? placeholder : null,
                hintStyle:
                    const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
          if (backendErrMsg.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              backendErrMsg,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFFDC2626),
              ),
            ),
          ],
        ],
      );
    });
  }

  // ─── Helper to Resolve Gas / Special Section Rows ────────────
  List<Map<String, dynamic>> _resolveSectionRows(
      SpecialSection sec, String secKey) {
    // If section is a conditional_group, do NOT treat as rows
    final isConditionalGroup = (sec.sectionType == 'conditional_group') ||
        (sec.rawJson?['type'] == 'conditional_group') ||
        (sec.rawJson?['condition_field'] != null);
    if (isConditionalGroup) {
      return [];
    }

    if (controller.specialSectionRows.containsKey(secKey) &&
        controller.specialSectionRows[secKey]!.isNotEmpty) {
      return controller.specialSectionRows[secKey]!;
    }

    if (sec.rows != null && sec.rows!.isNotEmpty) {
      return sec.rows!;
    }

    final raw = sec.rawJson;
    if (raw != null) {
      final rawList = raw['rows'] ??
          raw['data'] ??
          raw['items'] ??
          raw['gas_tests'] ??
          raw['parameters'] ??
          raw['tests'];
      if (rawList != null && rawList is List && rawList.isNotEmpty) {
        final List<Map<String, dynamic>> list = [];
        for (final item in rawList) {
          if (item is Map) {
            list.add(Map<String, dynamic>.from(item));
          }
        }
        return list;
      }
    }

    return [];
  }

  // ─── Mobile Gas Test Card Renderer ───────────────────────────
  Widget _buildGasTestMobileCard(
      Map<String, dynamic> row, int index, String secKey) {
    final sNo =
        row['s_no'] ?? row['S.No'] ?? row['sno'] ?? row['id'] ?? (index + 1);

    // Standard Confined Space gas tests list matching web
    const standardGasTests = [
      {'name': 'Explosivity', 'limit': '1% LEL'},
      {'name': 'Carbon Monoxide (CO)', 'limit': '50ppm Max'},
      {'name': 'Oxygen (O2)', 'limit': '19.5 – 21%'},
      {'name': 'Carbon Dioxide', 'limit': '1200ppm Max'},
      {'name': 'Others (H2S)', 'limit': '10ppm Max'},
      {'name': 'Temperature', 'limit': '-'},
    ];
    final defaultItem =
        index < standardGasTests.length ? standardGasTests[index] : null;

    String gasName = (row['gas_test_result'] ??
            row['Gas Test Result'] ??
            row['gas_name'] ??
            row['Gas Name'] ??
            row['gas_test'] ??
            row['Gas Test'] ??
            row['test_name'] ??
            row['Test Name'] ??
            row['test_required'] ??
            row['Test Required'] ??
            row['parameter_name'] ??
            row['Parameter Name'] ??
            row['parameter'] ??
            row['Parameter'] ??
            row['name'] ??
            row['Name'] ??
            row['label'] ??
            row['Label'] ??
            row['title'] ??
            row['Title'] ??
            row['test'] ??
            row['gas'] ??
            '')
        .toString()
        .trim();

    if (gasName.isEmpty ||
        gasName == 'null' ||
        gasName.toLowerCase().startsWith('parameter #') ||
        gasName.toLowerCase().startsWith('param #')) {
      gasName = defaultItem != null
          ? defaultItem['name']!
          : 'Parameter #${index + 1}';
    }

    String limit = (row['permissible_limit_without_ba'] ??
            row['Permissible Limit (Without BA)'] ??
            row['permissible_limit'] ??
            row['Permissible Limit'] ??
            row['limit'] ??
            row['Limit'] ??
            row['standard'] ??
            row['Standard'] ??
            row['acceptable_range'] ??
            row['range'] ??
            '')
        .toString()
        .trim();

    if ((limit.isEmpty || limit == 'null') && defaultItem != null) {
      limit = defaultItem['limit']!;
    }
    if (limit.isEmpty || limit == 'null') {
      limit = '-';
    }

    final carriedBy = (row['carried_out_by_contractor_ehs_coordinator'] ??
            row['Carried Out By Contractor EHS Coordinator'] ??
            row['carried_out_by'] ??
            row['Carried Out By'] ??
            row['coordinator'] ??
            row['tested_by'] ??
            '-')
        .toString();

    const standardGasKeys = [
      'explosivity',
      'carbon_monoxide',
      'oxygen',
      'carbon_dioxide',
      'h2s',
      'temperature',
    ];
    final String rowKey = (row['key'] ??
            (index < standardGasKeys.length
                ? standardGasKeys[index]
                : 'row_$index'))
        .toString()
        .trim();
    final String rowErrKey = 'special_row_${secKey}_$rowKey';

    final readingKey = '${secKey}_gas_${index}_reading';
    final remarkKey = '${secKey}_gas_${index}_remark';

    final readingCtrl = _getSpecialSectionTextController(readingKey,
        defaultValue: (row['reading'] ?? row['Reading'])?.toString() ?? '');
    final remarkCtrl = _getSpecialSectionTextController(remarkKey,
        defaultValue: (row['remark'] ?? row['Remark'])?.toString() ?? '');

    final hasLimit = limit.isNotEmpty && limit != '-';

    return Obx(() {
      final String backendErrMsg = controller.backendFieldErrors[rowErrKey] ??
          controller.backendFieldErrors['special_row_gas_test_$rowKey'] ??
          '';
      final bool isRowInvalid =
          controller.invalidFieldKey.value == rowErrKey ||
              controller.invalidFieldKey.value ==
                  'special_row_gas_test_$rowKey' ||
              backendErrMsg.isNotEmpty;

      return Container(
        key: _getSpecialRowKey(rowErrKey),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isRowInvalid ? const Color(0xFFFFF5F5) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isRowInvalid
                ? const Color(0xFFEF4444)
                : const Color(0xFFE2E8F0),
            width: isRowInvalid ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.015),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Top Row: Number, Gas Name & Limit Chip ─────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isRowInvalid
                        ? const Color(0xFFDC2626)
                        : const Color(0xFFFF7A22),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$sNo',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    gasName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: hasLimit
                        ? const Color(0xFFEFF6FF)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: hasLimit
                          ? const Color(0xFFBFDBFE)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasLimit) ...[
                        const Icon(Icons.verified_outlined,
                            size: 11, color: Color(0xFF1D4ED8)),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        hasLimit ? 'Limit: $limit' : 'Limit: -',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: hasLimit
                              ? const Color(0xFF1D4ED8)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ─── Inputs: Reading & Remark ──────────────────────────
            Row(
              children: [
                // Reading Input
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reading *',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: isRowInvalid
                              ? Colors.white
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isRowInvalid
                                ? const Color(0xFFEF4444)
                                : const Color(0xFFCBD5E1),
                            width: isRowInvalid ? 1.4 : 1.0,
                          ),
                        ),
                        child: TextField(
                          controller: readingCtrl,
                          onChanged: (_) {
                            controller.clearValidationError(rowErrKey);
                            controller.clearValidationError(
                                'special_row_gas_test_$rowKey');
                          },
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            hintText: 'e.g. 0% / 20.8%',
                            hintStyle: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF94A3B8),
                              fontWeight: FontWeight.normal,
                            ),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Remark Input
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Remark',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: TextField(
                          controller: remarkCtrl,
                          onChanged: (_) {
                            controller.clearValidationError(rowErrKey);
                            controller.clearValidationError(
                                'special_row_gas_test_$rowKey');
                          },
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF0F172A),
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            hintText: 'Add remark...',
                            hintStyle: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF94A3B8),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (backendErrMsg.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 14,
                      color: Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        backendErrMsg,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF991B1B),
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 8),

            // ─── Carried Out By Contractor EHS Coordinator ─────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined,
                      size: 12, color: Color(0xFF64748B)),
                  const SizedBox(width: 5),
                  const Text(
                    'Carried Out By Contractor EHS Coordinator: ',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    carriedBy.isNotEmpty ? carriedBy : '-',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ─── Special Section Fields Renderer ──────────────────────────
  Widget _buildSpecialSectionFields(SpecialSection sec, String secKey) {
    final fields = sec.fields ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: fields.map((field) {
        final fieldKey =
            '${secKey}_field_${field.id ?? field.key ?? field.label}';
        final label = field.label ?? field.title ?? 'Parameter';
        final unit = field.unit ?? '';
        final range = field.acceptableRange ?? field.standardValue ?? '';
        final fieldType =
            (field.type ?? field.inputType ?? 'text').toLowerCase();
        final ctrl = _getSpecialSectionTextController(fieldKey,
            defaultValue: field.defaultValue ?? '');

        if (fieldType == 'boolean' ||
            fieldType == 'bool' ||
            fieldType == 'checkbox') {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      if (range.isNotEmpty)
                        Text(
                          'Standard: $range',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                    ],
                  ),
                ),
                Obx(() {
                  final isChecked =
                      controller.specialSectionToggles[fieldKey] ??
                          (field.defaultValue == 'true' ||
                              field.defaultValue == '1');
                  return Switch.adaptive(
                    value: isChecked,
                    activeColor: const Color(0xFFFF7A22),
                    onChanged: (val) {
                      controller.specialSectionToggles[fieldKey] = val;
                    },
                  );
                }),
              ],
            ),
          );
        }

        if (field.options != null && field.options!.isNotEmpty) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Obx(() {
                    final selectedVal = controller
                            .specialSectionValues[fieldKey]?.text ??
                        (field.options!.isNotEmpty ? field.options!.first : '');
                    return DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: field.options!.contains(selectedVal)
                            ? selectedVal
                            : null,
                        hint: Text(
                          field.placeholder ?? '-- Select --',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF94A3B8)),
                        ),
                        items: field.options!.map((opt) {
                          return DropdownMenuItem<String>(
                            value: opt,
                            child: Text(
                              opt,
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF0F172A)),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            ctrl.text = val;
                            controller.specialSectionValues[fieldKey] = ctrl;
                          }
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        }

        final isNumber = fieldType == 'number' ||
            fieldType == 'decimal' ||
            fieldType == 'integer' ||
            unit.isNotEmpty;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  if (range.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Text(
                        'Limit: $range',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        keyboardType: isNumber
                            ? const TextInputType.numberWithOptions(
                                decimal: true)
                            : TextInputType.text,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: field.placeholder ??
                              'Enter measurement reading...',
                          hintStyle: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.normal,
                          ),
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    if (unit.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          unit,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ─── Special Section Sub-Questions ────────────────────────────
  Widget _buildSpecialSectionQuestions(SpecialSection sec, String secKey) {
    final questions = sec.questions ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Specific Checks & Verifications',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: questions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, qIdx) {
            final q = questions[qIdx];
            final displayNum = qIdx + 1;
            return _buildQuestionItem(q, displayNum, showTbt: false);
          },
        ),
      ],
    );
  }

  // ─── Special Section Generic JSON Fallback ─────────────────────
  Widget _buildSpecialSectionGenericJson(
      Map<String, dynamic> raw, String secKey) {
    final entries = raw.entries.where((e) {
      final k = e.key.toLowerCase();
      return k != 'id' &&
          k != 'title' &&
          k != 'name' &&
          k != 'description' &&
          k != 'section_type' &&
          k != 'type';
    }).toList();

    if (entries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: entries.map((e) {
        final fieldKey = '${secKey}_raw_${e.key}';
        final val = e.value;
        final ctrl = _getSpecialSectionTextController(fieldKey,
            defaultValue:
                val is String ? val : (val is num ? val.toString() : ''));

        final label = e.key
            .replaceAll('_', ' ')
            .split(' ')
            .map((w) =>
                w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
            .join(' ');

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 6),
              _buildTextInput(
                controller: ctrl,
                hint: 'Enter $label...',
                height: 42,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ─── TBT Attendance Dialog / Modal ────────────────────────────
  void _showTbtAttendanceDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 580, maxHeight: 780),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ─── Dialog Header ────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFED7AA)),
                          ),
                          child: const Icon(Icons.groups_rounded,
                              size: 19, color: Color(0xFFFF7A22)),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'TBT Attendance',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Tool Box Talk Training & Verification',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(ctx),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded,
                            size: 18, color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 12),

                // ─── Scrollable Dialog Content ────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. TBT Header Details Card
                        _buildTbtHeaderDetailsCard(ctx),

                        const SizedBox(height: 14),

                        // 2. Attendance List Section Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.badge_outlined,
                                    size: 16, color: Color(0xFFFF7A22)),
                                SizedBox(width: 6),
                                Text(
                                  'Workmen Attendance List',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                            Obx(
                              () => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0)),
                                ),
                                child: Text(
                                  '${controller.tbtAttendanceRows.length} Person(s)',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // List of Attendance Persons
                        Obx(() {
                          final rows = controller.tbtAttendanceRows;
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: rows.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, rIdx) {
                              return _buildTbtAttendanceRowCard(ctx, rIdx);
                            },
                          );
                        }),

                        const SizedBox(height: 12),

                        // + Add Workman Button
                        InkWell(
                          onTap: () {
                            controller.tbtAttendanceRows.add({
                              'name': '',
                              'contractor': '',
                              'designation': '',
                              'has_signature': false,
                              'signature_bytes': null,
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 11),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFFED7AA),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.person_add_alt_1_rounded,
                                    size: 16, color: Color(0xFFFF7A22)),
                                SizedBox(width: 8),
                                Text(
                                  '+ Add Workman Row',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFFF7A22),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 12),

                // ─── Dialog Footer Buttons ────────────────────────
                Row(
                  children: [
                    // Cancel Button
                    Expanded(
                      flex: 4,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Save Attendance Button
                    Expanded(
                      flex: 6,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          for (int i = 0;
                              i < controller.tbtAttendanceRows.length;
                              i++) {
                            final ctrlName = controller
                                .specialSectionValues['tbt_person_${i}_name']
                                ?.text
                                .trim();
                            if (ctrlName != null && ctrlName.isNotEmpty) {
                              controller.tbtAttendanceRows[i]['name'] =
                                  ctrlName;
                            }
                            final ctrlDesig = controller
                                .specialSectionValues['tbt_person_${i}_desig']
                                ?.text
                                .trim();
                            if (ctrlDesig != null) {
                              controller.tbtAttendanceRows[i]['designation'] =
                                  ctrlDesig;
                            }
                            final ctrlContractor = controller
                                .specialSectionValues[
                                    'tbt_person_${i}_contractor']
                                ?.text
                                .trim();
                            if (ctrlContractor != null) {
                              controller.tbtAttendanceRows[i]['contractor'] =
                                  ctrlContractor;
                            }
                          }
                          controller.tbtAttendanceRows.refresh();
                          controller.isTbtAttendanceSaved.value = true;
                          Navigator.pop(ctx);
                          Get.snackbar(
                            'TBT Attendance Saved',
                            'Attendance with ${controller.tbtAttendanceRows.length} workmen recorded successfully.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: const Color(0xFF10B981),
                            colorText: Colors.white,
                            margin: const EdgeInsets.all(12),
                            borderRadius: 10,
                            duration: const Duration(seconds: 2),
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline_rounded,
                            size: 17, color: Colors.white),
                        label: const Text(
                          'Save Attendance',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEA580C),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── TBT Header Details Card Widget ───────────────────────────
  Widget _buildTbtHeaderDetailsCard(BuildContext ctx) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Format No., Revision, Issued Date
          Row(
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Format No.',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B))),
                    const SizedBox(height: 3),
                    Obx(
                      () => Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            controller.tbtFormatNo.value,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rev.',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B))),
                    const SizedBox(height: 3),
                    Obx(
                      () => Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Center(
                          child: Text(
                            controller.tbtRevisionNo.value,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Issued Date',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B))),
                    const SizedBox(height: 3),
                    Obx(
                      () => Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            controller.tbtIssuedDate.value,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Row 2: Date of Training * & Project
          Row(
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Date of Training *',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569))),
                    const SizedBox(height: 3),
                    Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Obx(
                            () => Text(
                              controller.tbtDateOfTraining.value.isNotEmpty
                                  ? controller.tbtDateOfTraining.value
                                  : 'DD/MM/YYYY',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          const Icon(Icons.calendar_today_rounded,
                              size: 14, color: Color(0xFFFF7A22)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Project',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569))),
                    const SizedBox(height: 3),
                    Obx(
                      () => Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            controller.projectName.value,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Row 3: Topic Discussed *
          const Text(
            'Topic Discussed *',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: TextField(
              controller: controller.tbtTopicDiscussedCtrl,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'e.g. Height Safety',
                hintStyle: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                contentPadding: EdgeInsets.symmetric(vertical: 9),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── TBT Attendance Row Card Widget ───────────────────────────
  Widget _buildTbtAttendanceRowCard(BuildContext ctx, int index) {
    final row = controller.tbtAttendanceRows[index];

    final nameCtrl = _getSpecialSectionTextController(
        'tbt_person_${index}_name',
        defaultValue: row['name']?.toString() ?? '');
    final desigCtrl = _getSpecialSectionTextController(
        'tbt_person_${index}_desig',
        defaultValue: row['designation']?.toString() ?? '');
    final contractorCtrl = _getSpecialSectionTextController(
        'tbt_person_${index}_contractor',
        defaultValue: row['contractor']?.toString() ?? '');

    final bool hasSig = row['has_signature'] == true;
    final Uint8List? sigBytes = row['signature_bytes'] as Uint8List?;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasSig ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0),
          width: hasSig ? 1.2 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: SN & Remove Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Text(
                  'Workman #${index + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFF7A22),
                  ),
                ),
              ),
              if (controller.tbtAttendanceRows.length > 1)
                InkWell(
                  onTap: () {
                    controller.tbtAttendanceRows.removeAt(index);
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.delete_outline_rounded,
                            size: 14, color: Color(0xFFEF4444)),
                        SizedBox(width: 3),
                        Text(
                          'Remove',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),

          // Inputs Row: Name of person & Designation
          Row(
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Name of Person *',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B))),
                    const SizedBox(height: 3),
                    Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: TextField(
                        controller: nameCtrl,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A)),
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'Enter name',
                          hintStyle:
                              TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                          contentPadding: EdgeInsets.symmetric(vertical: 9),
                          border: InputBorder.none,
                        ),
                        onChanged: (val) {
                          row['name'] = val;
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Designation',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B))),
                    const SizedBox(height: 3),
                    Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: TextField(
                        controller: desigCtrl,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A)),
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'Enter designation',
                          hintStyle:
                              TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                          contentPadding: EdgeInsets.symmetric(vertical: 9),
                          border: InputBorder.none,
                        ),
                        onChanged: (val) {
                          row['designation'] = val;
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Name of Contractor Field (Manual Entry)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Name of Contractor',
                  style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B))),
              const SizedBox(height: 3),
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: TextField(
                  controller: contractorCtrl,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A)),
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: 'Enter contractor name',
                    hintStyle:
                        TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                    contentPadding: EdgeInsets.symmetric(vertical: 9),
                    border: InputBorder.none,
                  ),
                  onChanged: (val) {
                    row['contractor'] = val;
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Signature Section: Display Signature Pad Trigger / Signature Image Preview
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Signature *',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  if (hasSig)
                    InkWell(
                      onTap: () {
                        row['has_signature'] = false;
                        row['signature_bytes'] = null;
                        controller.tbtAttendanceRows.refresh();
                      },
                      child: const Text(
                        'Clear Signature',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              if (hasSig && sigBytes != null)
                // Signature Preview Card with responsive layout (zero overflow)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 38,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF86EFAC)),
                        ),
                        child: Image.memory(
                          sigBytes,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    size: 13, color: Color(0xFF16A34A)),
                                SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    'Signature Added',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF16A34A),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1),
                            Text(
                              'Tap edit to redraw',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: Color(0xFF64748B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _showSignatureDialog(ctx, index),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF86EFAC)),
                          ),
                          child: const Text(
                            'Edit',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                // Add Signature Button
                InkWell(
                  onTap: () => _showSignatureDialog(ctx, index),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFFED7AA),
                        width: 1.1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.draw_rounded,
                            size: 16, color: Color(0xFFFF7A22)),
                        SizedBox(width: 6),
                        Text(
                          'Add Signature',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFF7A22),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Interactive Signature Pad Dialog ──────────────────────────
  void _showSignatureDialog(BuildContext context, int index) {
    final row = controller.tbtAttendanceRows[index];

    final SignatureController sigController = SignatureController(
      penStrokeWidth: 3.0,
      penColor: const Color(0xFF0F172A),
      exportBackgroundColor: Colors.transparent,
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dlgContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 520),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Title & Close X
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Text(
                        'Provide Signature for Submit Action',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        sigController.dispose();
                        Navigator.pop(dlgContext);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: const Icon(Icons.close_rounded,
                            size: 19, color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  'Draw your signature below and submit to complete this action.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 14),

                // Signature Canvas Container
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Signature(
                        controller: sigController,
                        height: 220,
                        backgroundColor: Colors.white,
                      ),
                      Positioned(
                        bottom: 8,
                        right: 12,
                        child: Row(
                          children: const [
                            Icon(Icons.draw_outlined,
                                size: 12, color: Color(0xFF94A3B8)),
                            SizedBox(width: 4),
                            Text(
                              'Sign above',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF94A3B8),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Bottom Action Buttons: Clear on left, Cancel & Confirm Submit on right
                Row(
                  children: [
                    // Clear button
                    OutlinedButton.icon(
                      onPressed: () {
                        sigController.clear();
                      },
                      icon: const Icon(Icons.refresh_rounded,
                          size: 14, color: Color(0xFF475569)),
                      label: const Text(
                        'Clear',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Cancel button
                    OutlinedButton(
                      onPressed: () {
                        sigController.dispose();
                        Navigator.pop(dlgContext);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Confirm Submit button
                    ElevatedButton(
                      onPressed: () async {
                        if (sigController.isEmpty) {
                          Get.snackbar(
                            'Signature Required',
                            'Please draw your signature before submitting.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: const Color(0xFFEF4444),
                            colorText: Colors.white,
                            margin: const EdgeInsets.all(12),
                            borderRadius: 8,
                            duration: const Duration(seconds: 2),
                          );
                          return;
                        }
                        final Uint8List? signatureBytes =
                            await sigController.toPngBytes();
                        if (signatureBytes != null) {
                          row['signature_bytes'] = signatureBytes;
                          row['has_signature'] = true;
                          controller.tbtAttendanceRows.refresh();
                        }
                        sigController.dispose();
                        if (dlgContext.mounted) {
                          Navigator.pop(dlgContext);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEA580C),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Confirm Submit',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Maker Declaration & Signature Card ────────────────────────
  Widget _buildMakerDeclarationAndSignatureCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Declaration / Consent Tile
          Obx(
            () {
              final bool isAccepted = controller.consentAccepted.value;
              final bool isConsentInvalid =
                  controller.invalidFieldKey.value == 'consent';

              final Color tileBg = isConsentInvalid
                  ? const Color(0xFFFEF2F2)
                  : (isAccepted
                      ? const Color(0xFFF0FDF4)
                      : const Color(0xFFF8FAFC));
              final Color tileBorder = isConsentInvalid
                  ? const Color(0xFFEF4444)
                  : (isAccepted
                      ? const Color(0xFFBBF7D0)
                      : const Color(0xFFE2E8F0));

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  key: _consentKey,
                  onTap: () {
                    controller.consentAccepted.toggle();
                    if (controller.consentAccepted.value) {
                      controller.clearValidationError('consent');
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: tileBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: tileBorder,
                        width: isConsentInvalid ? 1.5 : 1.1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 22,
                          height: 22,
                          margin: const EdgeInsets.only(top: 1),
                          decoration: BoxDecoration(
                            color: isAccepted
                                ? const Color(0xFFFF7A22)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isAccepted
                                  ? const Color(0xFFFF7A22)
                                  : (isConsentInvalid
                                      ? const Color(0xFFEF4444)
                                      : const Color(0xFFCBD5E1)),
                              width: 1.5,
                            ),
                          ),
                          child: isAccepted
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 13,
                                    color: isAccepted
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isAccepted
                                        ? 'Safety Declaration Confirmed'
                                        : 'Safety Declaration',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isAccepted
                                          ? const Color(0xFF15803D)
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text.rich(
                                TextSpan(
                                  text:
                                      'I hereby confirm and declare that all the required safety equipment, site precautions, and hazard controls have been physically checked and verified at site.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E293B),
                                    height: 1.4,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '\u00A0*',
                                      style: TextStyle(
                                        color: Color(0xFFEF4444),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 14),

          // 2. Maker Signature Section
          Row(
            children: [
              const Icon(Icons.draw_outlined,
                  size: 15, color: Color(0xFF475569)),
              const SizedBox(width: 6),
              const Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Applicant / Maker Signature',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                    children: [
                      TextSpan(
                        text: '\u00A0*',
                        style: TextStyle(
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Obx(() {
                if (controller.makerSignatureBytes.value != null) {
                  return InkWell(
                    onTap: () {
                      controller.makerSignatureBytes.value = null;
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline_rounded,
                              size: 12, color: Color(0xFFDC2626)),
                          SizedBox(width: 4),
                          Text(
                            'Clear',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Text(
                    'Required',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFB45309),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 10),

          Obx(() {
            final sigBytes = controller.makerSignatureBytes.value;
            if (sigBytes != null) {
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 104,
                      height: 54,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: Image.memory(
                        sigBytes,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.check_circle_rounded,
                                  size: 14, color: Color(0xFF16A34A)),
                              SizedBox(width: 5),
                              Text(
                                'Signature Added',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF15803D),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Tap Edit to re-sign',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => _showMakerSignatureDialog(context),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF86EFAC)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit_outlined,
                                size: 13, color: Color(0xFF16A34A)),
                            SizedBox(width: 4),
                            Text(
                              'Edit',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF16A34A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            final isSignatureInvalid =
                controller.invalidFieldKey.value == 'signature';
            return Material(
              color: Colors.transparent,
              child: InkWell(
                key: _signatureKey,
                onTap: () => _showMakerSignatureDialog(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isSignatureInvalid
                          ? const [Color(0xFFFEF2F2), Color(0xFFFFF5F5)]
                          : const [Color(0xFFFFF7ED), Color(0xFFFFFBF7)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSignatureInvalid
                          ? const Color(0xFFEF4444)
                          : const Color(0xFFFED7AA),
                      width: isSignatureInvalid ? 1.6 : 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isSignatureInvalid
                              ? const Color(0xFFFEE2E2)
                              : const Color(0xFFFFEDD5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.draw_rounded,
                          size: 19,
                          color: isSignatureInvalid
                              ? const Color(0xFFDC2626)
                              : const Color(0xFFEA580C),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Provide Maker Signature',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isSignatureInvalid
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFFEA580C),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tap to open digital signature pad',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: isSignatureInvalid
                                    ? const Color(0xFF991B1B)
                                    : const Color(0xFF9A3412)
                                        .withValues(alpha: 0.75),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: isSignatureInvalid
                            ? const Color(0xFFDC2626)
                            : const Color(0xFFEA580C),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Interactive Maker Signature Pad Dialog ────────────────────
  void _showMakerSignatureDialog(BuildContext context) {
    final SignatureController sigController = SignatureController(
      penStrokeWidth: 3.0,
      penColor: const Color(0xFF0F172A),
      exportBackgroundColor: Colors.transparent,
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dlgContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 0.94 + (0.06 * value),
                  child: child,
                ),
              );
            },
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 520),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Header Banner
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFFF7ED), Color(0xFFFFFFFF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFF1F5F9)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEDD5),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: const Color(0xFFFED7AA)),
                          ),
                          child: const Icon(
                            Icons.draw_rounded,
                            size: 20,
                            color: Color(0xFFEA580C),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Applicant / Maker Signature',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.1,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Draw your signature inside the pad below',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            sigController.dispose();
                            Navigator.pop(dlgContext);
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Signature Canvas Area
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Container(
                        height: 220,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFCBD5E1), width: 1.2),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 12, 16, 36),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Row(
                                        children: [
                                          const Text(
                                            'X',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFFCBD5E1),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Container(
                                              height: 1,
                                              color: const Color(0xFFE2E8F0),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      const Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'Sign above the line',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF94A3B8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Signature(
                              controller: sigController,
                              height: 220,
                              backgroundColor: Colors.transparent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Footer Actions
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFAFAFA),
                      border: Border(
                        top: BorderSide(color: Color(0xFFF1F5F9)),
                      ),
                    ),
                    child: Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => sigController.clear(),
                          icon: const Icon(Icons.refresh_rounded, size: 14),
                          label: const Text(
                            'Clear',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF475569),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            minimumSize: const Size(0, 38),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const Spacer(),
                        OutlinedButton(
                          onPressed: () {
                            sigController.dispose();
                            Navigator.pop(dlgContext);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF475569),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            minimumSize: const Size(0, 38),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () async {
                            if (sigController.isEmpty) {
                              Get.snackbar(
                                'Signature Required',
                                'Please draw your signature before saving.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }
                            final Uint8List? signatureBytes =
                                await sigController.toPngBytes();
                            if (signatureBytes != null) {
                              controller.makerSignatureBytes.value =
                                  signatureBytes;
                              controller.clearValidationError('signature');
                            }
                            sigController.dispose();
                            if (dlgContext.mounted) {
                              Navigator.pop(dlgContext);
                            }
                          },
                          icon: const Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Save Signature',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF7A22),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            minimumSize: const Size(0, 38),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAccessRestrictedView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF7ED),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_person_rounded,
                  size: 48,
                  color: Color(0xFFEA580C),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Maker Profile Required',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => Text(
                  'Permit to Work (PTW) can only be raised by users with an active Maker profile.\n\nYour current active profile is: ${controller.userRole.value.isNotEmpty ? controller.userRole.value : "Non-Maker"}.\n\nPlease switch your profile to Maker in the Role Switcher or contact your site administrator.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text(
                    'Go Back',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEA580C),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
