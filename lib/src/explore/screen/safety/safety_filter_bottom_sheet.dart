// safety_filter_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:konstruct/src/explore/screen/safety/safety_filter_model.dart';
import 'package:konstruct/src/explore/screen/safety/safety_model.dart';

class SafetyFilterBottomSheet extends StatefulWidget {
  final SafetyFilterModel currentFilter;
  final List<SafetyModel> allCompletedList;
  final Function(SafetyFilterModel) onApply;

  const SafetyFilterBottomSheet({
    super.key,
    required this.currentFilter,
    required this.allCompletedList,
    required this.onApply,
  });

  @override
  State<SafetyFilterBottomSheet> createState() =>
      _SafetyFilterBottomSheetState();
}

class _SafetyFilterBottomSheetState extends State<SafetyFilterBottomSheet> {
  late SafetyFilterModel _tempFilter;

  // Dropdown options derived from live data
  late List<String> _contractorOptions;
  late List<String> _templateOptions;

  final List<String> _statusOptions = [
    "completed",
    "closed_rejected",
  ];

  final _dateFormat = DateFormat("dd MMM yyyy");

  @override
  void initState() {
    super.initState();

    // Deep copy current filter into temp
    _tempFilter = SafetyFilterModel(
      fromDate: widget.currentFilter.fromDate,
      toDate: widget.currentFilter.toDate,
      status: widget.currentFilter.status,
      contractorName: widget.currentFilter.contractorName,
      templateTitle: widget.currentFilter.templateTitle,
    );

    // Build unique options from list
    _contractorOptions = widget.allCompletedList
        .map((e) => e.displayContractor)
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    _templateOptions = widget.allCompletedList
        .map((e) => e.templateTitle ?? "")
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  // ─── Date Picker ──────────────────────────────────────────────
  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final initialDate = isFrom
        ? (_tempFilter.fromDate ?? now)
        : (_tempFilter.toDate ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xff3D5AFE),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xff1E2432),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isFrom) {
          _tempFilter.fromDate = picked;
          // Auto-clear toDate if it's before fromDate
          if (_tempFilter.toDate != null &&
              _tempFilter.toDate!.isBefore(picked)) {
            _tempFilter.toDate = null;
          }
        } else {
          _tempFilter.toDate = picked;
        }
      });
    }
  }

  // ─── Active filter chip count ─────────────────────────────────
  int get _activeCount {
    int count = 0;
    if (_tempFilter.fromDate != null || _tempFilter.toDate != null) count++;
    if (_tempFilter.status != null && _tempFilter.status!.isNotEmpty) count++;
    if (_tempFilter.contractorName != null &&
        _tempFilter.contractorName!.isNotEmpty) count++;
    if (_tempFilter.templateTitle != null &&
        _tempFilter.templateTitle!.isNotEmpty) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Handle bar ──────────────────────────────────────
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          const SizedBox(height: 4),

          // ── Header ──────────────────────────────────────────
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.tune_rounded,
                  color: Color(0xff3D5AFE),
                  size: 22,
                ),
                const SizedBox(width: 10),
                const Text(
                  "Filter",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff1E2432),
                  ),
                ),
                if (_activeCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xff3D5AFE),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      "$_activeCount active",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                // Reset button
                if (_activeCount > 0)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _tempFilter.reset();
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xffFFF0F0),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.refresh_rounded,
                              size: 14, color: Color(0xffE63946)),
                          SizedBox(width: 4),
                          Text(
                            "Reset",
                            style: TextStyle(
                              color: Color(0xffE63946),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ── Scrollable filter body ───────────────────────────
          Flexible(
            child: SingleChildScrollView(
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Date Range ────────────────────────────
                  _SectionLabel(label: "Date Range"),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _DatePickerTile(
                          label: "From Date",
                          icon: Icons.calendar_today_outlined,
                          value: _tempFilter.fromDate != null
                              ? _dateFormat.format(_tempFilter.fromDate!)
                              : null,
                          onTap: () => _pickDate(isFrom: true),
                          onClear: _tempFilter.fromDate != null
                              ? () => setState(
                                  () => _tempFilter.fromDate = null)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DatePickerTile(
                          label: "To Date",
                          icon: Icons.calendar_today_outlined,
                          value: _tempFilter.toDate != null
                              ? _dateFormat.format(_tempFilter.toDate!)
                              : null,
                          onTap: () => _pickDate(isFrom: false),
                          onClear: _tempFilter.toDate != null
                              ? () =>
                              setState(() => _tempFilter.toDate = null)
                              : null,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // ── Status ────────────────────────────────
                  _SectionLabel(label: "Status"),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _statusOptions.map((s) {
                      final isSelected = _tempFilter.status == s;
                      return _FilterChipTile(
                        label: _capitalizeStatus(s),
                        isSelected: isSelected,
                        color: _statusChipColor(s),
                        onTap: () {
                          setState(() {
                            _tempFilter.status = isSelected ? null : s;
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 22),

                  // ── Contractor ────────────────────────────
                  _SectionLabel(label: "Contractor"),
                  const SizedBox(height: 10),
                  if (_contractorOptions.isEmpty)
                    _EmptyOptionText(text: "No contractors available")
                  else
                    _DropdownTile(
                      hint: "All Contractors",
                      value: _tempFilter.contractorName,
                      items: _contractorOptions,
                      icon: Icons.business_outlined,
                      onChanged: (val) {
                        setState(() {
                          _tempFilter.contractorName = val;
                        });
                      },
                      onClear: _tempFilter.contractorName != null
                          ? () => setState(
                              () => _tempFilter.contractorName = null)
                          : null,
                    ),

                  const SizedBox(height: 22),

                  // ── Template ──────────────────────────────
                  _SectionLabel(label: "Checklist"),
                  const SizedBox(height: 10),
                  if (_templateOptions.isEmpty)
                    _EmptyOptionText(text: "No Checklist available")
                  else
                    _DropdownTile(
                      hint: "All Checklist",
                      value: _tempFilter.templateTitle,
                      items: _templateOptions,
                      icon: Icons.description_outlined,
                      onChanged: (val) {
                        setState(() {
                          _tempFilter.templateTitle = val;
                        });
                      },
                      onClear: _tempFilter.templateTitle != null
                          ? () => setState(
                              () => _tempFilter.templateTitle = null)
                          : null,
                    ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          // ── Apply Button ─────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  widget.onApply(_tempFilter);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff3D5AFE),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _activeCount > 0
                          ? "Apply $_activeCount Filter${_activeCount > 1 ? 's' : ''}"
                          : "Apply Filter",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _capitalizeStatus(String status) {
    switch (status.toLowerCase()) {
      case "completed":
        return "Approved";

      case "closed_rejected":
        return "Rejected";

      default:
        return status
            .split("_")
            .map((w) => w.isEmpty
            ? ""
            : "${w[0].toUpperCase()}${w.substring(1).toLowerCase()}")
            .join(" ");
    }
  }

  Color _statusChipColor(String status) {
    switch (status.toLowerCase()) {
      case "completed":
        return const Color(0xff1F8A70); // Approved (green)
      case "closed_rejected":
        return const Color(0xffE53935); // Rejected (red)

      default:
        return const Color(0xff5C6BC0);
    }
  }
}

// ─────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xff1E2432),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Divider(
            color: Colors.grey.shade200,
            height: 1,
          ),
        ),
      ],
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _DatePickerTile({
    required this.label,
    required this.icon,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasValue = value != null;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: hasValue
              ? const Color(0xffEEF3FF)
              : const Color(0xffF8F9FD),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasValue
                ? const Color(0xff3D5AFE).withValues(alpha: 0.5)
                : Colors.grey.shade200,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: hasValue
                  ? const Color(0xff3D5AFE)
                  : Colors.grey.shade500,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      color: hasValue
                          ? const Color(0xff3D5AFE)
                          : Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasValue ? value! : "Select date",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: hasValue
                          ? const Color(0xff1E2432)
                          : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
            if (hasValue && onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: Colors.grey.shade500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChipTile({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : const Color(0xffF8F9FD),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade200,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              Icon(Icons.check_rounded, size: 14, color: color),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? color : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownTile extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final IconData icon;
  final Function(String?) onChanged;
  final VoidCallback? onClear;

  const _DropdownTile({
    required this.hint,
    required this.value,
    required this.items,
    required this.icon,
    required this.onChanged,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasValue = value != null && value!.isNotEmpty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: hasValue
            ? const Color(0xffEEF3FF)
            : const Color(0xffF8F9FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasValue
              ? const Color(0xff3D5AFE).withValues(alpha: 0.5)
              : Colors.grey.shade200,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: hasValue
                ? const Color(0xff3D5AFE)
                : Colors.grey.shade500,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                hint: Text(
                  hint,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade400,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                isExpanded: true,
                icon: const SizedBox.shrink(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff1E2432),
                ),
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(14),
                items: items
                    .map(
                      (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  ),
                )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
          if (hasValue && onClear != null)
            GestureDetector(
              onTap: onClear,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyOptionText extends StatelessWidget {
  final String text;

  const _EmptyOptionText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xffF8F9FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: Colors.grey.shade400),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
