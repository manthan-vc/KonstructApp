// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class TaskState {
  final String description;
  bool isRunning;
  bool isCompleted;
  Duration elapsed;
  Timer? _timer;
  String? attachmentPath;

  TaskState({
    required this.description,
    this.isRunning = false,
    this.isCompleted = false,
    this.elapsed = Duration.zero,
    this.attachmentPath,
  });

  void startTimer(VoidCallback onTick) {
    if (isRunning) return;
    isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsed += const Duration(seconds: 1);
      onTick();
    });
  }

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
    isRunning = false;
    isCompleted = true;
  }

  void dispose() {
    _timer?.cancel();
  }

  String get formattedTime {
    final h = elapsed.inHours.toString().padLeft(2, '0');
    final m = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h : $m : $s';
  }
}

class MonitoringTaskController extends GetxController {
  final String milestoneCode;
  final String milestoneName;
  final int taskCount;

  MonitoringTaskController({
    required this.milestoneCode,
    required this.milestoneName,
    required this.taskCount,
  });

  final tasks = <TaskState>[].obs;
  final _picker = ImagePicker();

  // Static task descriptions — replace with API data later
  static const Map<String, List<String>> _staticTasks = {
    'MS:01': [
      'Building set out plan - Building setting out should be started using building set out plan.',
      'Open spaces - Check for all open spaces at critical points marked on the BMC plan.',
      'Building box point - Check diagonal of building box. It should be equal.',
      'BMC approved plan - Should be available at site.',
      'Reference benchmark - Establish and record reference benchmark point.',
      'Survey marking - All survey markings should be visible and verified.',
      'Level check - Ground level to be verified before commencement.',
      'Soil report - Geotechnical report to be available and reviewed.',
    ],
    'MS:02': [
      'Footing excavation - Excavation depth as per structural drawing.',
      'Footing dimensions - Width and depth to match drawing specifications.',
      'Anti-termite treatment - Applied before PCC laying.',
      'PCC laying - Plain cement concrete ratio as per specification.',
      'Footing reinforcement - Correct bar diameter and spacing as per drawing.',
      'Cover blocks - Adequate cover blocks placed before concreting.',
      'Concrete grade - M25 or as specified grade used for footings.',
      'Curing - Footing curing for minimum 7 days.',
    ],
    'MS:03': [
      'Slab thickness - Verify slab thickness as per structural drawing.',
      'Bottom reinforcement - Check bar diameter, spacing and cover.',
      'Top reinforcement - Check at supports as per drawing.',
      'Beam reinforcement - Main bars and stirrups as per schedule.',
      'Electrical conduits - Conduit placement before concreting.',
      'Plumbing inserts - Sleeves and inserts placed correctly.',
      'Shuttering check - Properly aligned and supported before pour.',
      'Concrete pump access - Ensure pump placement is accessible.',
      'Pre-pour inspection - Structural engineer sign-off required.',
      'Concrete grade - Verify design mix for correct grade.',
    ],
  };

  @override
  void onInit() {
    super.onInit();
    _loadTasks();
  }

  void _loadTasks() {
    final descriptions = _staticTasks[milestoneCode] ??
        List.generate(
          taskCount,
          (i) => 'Task ${i + 1} - Verify and confirm as per specification.',
        );
    tasks.value = descriptions.map((d) => TaskState(description: d)).toList();
  }

  void toggleTask(int index) {
    if (index >= tasks.length) return;
    final task = tasks[index];
    if (task.isCompleted) return;
    if (task.isRunning) {
      task.stopTimer();
      tasks.refresh();
    } else {
      task.startTimer(() => tasks.refresh());
      tasks.refresh();
    }
  }

  Future<void> pickAttachment(int index) async {
    if (index >= tasks.length) return;
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      tasks[index].attachmentPath = picked.path;
      tasks.refresh();
    }
  }

  @override
  void onClose() {
    for (final t in tasks) {
      t.dispose();
    }
    super.onClose();
  }
}
