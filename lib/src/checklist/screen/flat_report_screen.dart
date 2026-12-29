// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../widget/custom_text_t.dart';
import '../../../widget/pdfView/pdf_viewer_screen.dart';
import '../controller/flat_report_controller.dart';

class FlatReportScreen extends StatelessWidget {
  final int flatId;
  const FlatReportScreen({super.key, required this.flatId});

  Future<void> downloadAndOpenPdf(BuildContext context, String url) async {
    try {
      final uri = Uri.parse(url);
      final response = await http.get(uri);
      if (response.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: TText('Failed to download PDF')),
        );
        return;
      }
      final dir = await getTemporaryDirectory();
      final fileName =
          uri.pathSegments.isNotEmpty ? uri.pathSegments.last : 'report.pdf';
      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);
      Get.to(() => PdfViewerScreen(filePath: filePath, fileName: fileName));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: TText('Error while downloading PDF')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FlatReportController>(
      init: FlatReportController(flatId: flatId),
      builder: (controller) => Scaffold(
        appBar: AppBar(
          title: const TText('Flat Report'),
          elevation: 0,
          actions: [
            Obx(() {
              final details = controller.moreFlatDetails.value;
              final hasPdf = details != null &&
                  details.pdfUrl != null &&
                  details.pdfUrl!.isNotEmpty;
              if (!hasPdf) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.download, size: 20),
                onPressed: () => downloadAndOpenPdf(context, details!.pdfUrl!),
              );
            }),
          ],
        ),
        body: SafeArea(
          child: Obx(() {
            final details = controller.moreFlatDetails.value;
            if (controller.isLoading.value) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(strokeWidth: 2),
                    const SizedBox(height: 16),
                    TText(
                      '${(controller.progress * 100).toInt()}%',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              );
            }
            if (details == null)
              return const Center(child: TText('No data available'));

            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                // Compact Header
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      TText(
                        '${details.flat.projectName} - ${details.flat.buildingName}',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      TText(
                        '${details.flat.levelName} - ${details.flat.number}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      TText(
                        'Report: ${details.reportDate}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Compact Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        '${details.summary.totalCheckpoints}',
                        'Total',
                        Colors.blue,
                        context,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        '${details.summary.completed}',
                        'Done',
                        Colors.green,
                        context,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        '${details.summary.rejected}',
                        'Issues',
                        Colors.red,
                        context,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // PDF Button
                if (details.pdfUrl != null && details.pdfUrl!.isNotEmpty)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          downloadAndOpenPdf(context, details.pdfUrl!),
                      icon: const Icon(
                        Icons.picture_as_pdf,
                        size: 18,
                        color: ColorConstant.white,
                      ),
                      label: const TText(
                        'Preview PDF',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: ColorConstant.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        backgroundColor: ColorConstant.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),

                // Rooms Section
                TText(
                  'Rooms (${details.rooms.length})',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                ...details.rooms.asMap().entries.map((entry) {
                  final index = entry.key;
                  final room = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: ColorConstant.primary.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: TText(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TText(
                            room.name,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 14),
                      ],
                    ),
                  );
                }),
              ],
            );
          }),
        ),
      ),
    );
  }
}

Widget _StatCard(
  String value,
  String label,
  Color color,
  BuildContext context,
) {
  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withOpacity(0.2)),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
      ],
    ),
    child: Column(
      children: [
        TText(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 20,
              ),
        ),
        TText(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    ),
  );
}
