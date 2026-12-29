// lib/src/explore/my_wirs/my_wirs_controller.dart

// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' hide PdfDocument;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfx/pdfx.dart';
import 'package:printing/printing.dart';

// Project imports:
import '../../../apiServices/core_http.dart';
import '../../../constant/application_url.dart';
import '../../../widget/pdfView/pdf_viewer_screen.dart';
import '../MIRForm/users_model.dart';
import 'wir_model.dart';

class MyWirsController extends GetxController {
  var isLoading = false.obs;
  var wirs = <WirModel>[].obs;
  var errorMessage = ''.obs;

  // For WIR Detail
  var isLoadingDetail = false.obs;
  var wirDetail = Rxn<WirModel>();
  var detailErrorMessage = ''.obs;
  var users = <UserModel>[].obs;
  var isLoadingUsers = false.obs;
  var selectedUser = Rxn<UserModel>();

  @override
  void onInit() {
    super.onInit();
    fetchWirs();
  }

  Future<void> fetchWirs() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final url = '${ApplicationUrl.baseUrl}users/wir/?only_assigned=1';
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        wirs.value = data.map((json) => WirModel.fromJson(json)).toList();
      } else {
        errorMessage.value =
            'Failed to load WIRs. Status code: ${response.statusCode}';
      }
    } catch (e) {
      errorMessage.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchWirDetail(int wirId) async {
    isLoadingDetail.value = true;
    detailErrorMessage.value = '';
    wirDetail.value = null;
    try {
      final url = '${ApplicationUrl.baseUrl}users/wir/$wirId/';
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        wirDetail.value = WirModel.fromJson(data);
      } else {
        detailErrorMessage.value =
            'Failed to load WIR details. Status code: ${response.statusCode}';
      }
    } catch (e) {
      detailErrorMessage.value = 'Error: $e';
    } finally {
      isLoadingDetail.value = false;
    }
  }

  // Add forwardWir method
  Future<void> forwardWir(int wirId, int toUserId,
      {String comment = ""}) async {
    try {
      final url = "${ApplicationUrl.baseUrl}users/wir/$wirId/forward/";
      final body = jsonEncode({
        "comment": comment.isNotEmpty ? comment : "Forwarded via app",
        "to_user_id": toUserId
      });
      final response = await postHttpToken(url, body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar("Success", "WIR forwarded successfully",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.blue,
            colorText: Colors.white);
        await refreshWirDetail(wirId);
      } else {
        Get.snackbar("Error", "Failed to forward WIR: ${response.statusCode}",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Error forwarding WIR: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

// Add fetchUsers method (if not already present)
  Future<void> fetchUsers(int projectId) async {
    try {
      isLoadingUsers.value = true;
      users.clear();
      selectedUser.value = null;

      String url =
          "${ApplicationUrl.baseUrl}users/by-project/?project_id=$projectId";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        users.value = data.map((json) => UserModel.fromJson(json)).toList();
      } else {
        Get.snackbar("Error", "Failed to load users",
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar("Error", "Error loading users: $e",
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoadingUsers.value = false;
    }
  }

  Future<void> downloadWIR(int wirId) async {
    try {
      // Show loading indicator
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final url =
          '${ApplicationUrl.baseUrl}users/wir/$wirId/export-pdf/?include_attachments=1';
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        // Get the directory to save the file
        final directory = await getApplicationDocumentsDirectory();
        final fileName =
            'WIR_${wirId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final filePath = '${directory.path}/$fileName';

        // Write the file
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        // Close loading dialog
        Get.back();

        // Navigate to PDF viewer screen
        Get.to(
          () => PdfViewerScreen(
            filePath: filePath,
            fileName: 'WIR_$wirId.pdf',
          ),
        );

        // Show success message
        Get.snackbar(
          'Success',
          'PDF downloaded successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 2),
        );
      } else {
        Get.back();
        Get.snackbar(
          'Error',
          'Failed to download PDF. Status: ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      // Close loading dialog if open
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Get.snackbar(
        'Error',
        'Failed to download PDF: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> refreshWirs() async {
    await fetchWirs();
  }

  Future<void> refreshWirDetail(int wirId) async {
    await fetchWirDetail(wirId);
  }

  // Helper method to format date
  String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

//   Future<void> generateWirPdf(int wirId) async {
//     try {
//       if (wirDetail.value == null) {
//         Get.snackbar('Error', 'No WIR details available',
//             snackPosition: SnackPosition.BOTTOM,
//             backgroundColor: Colors.red,
//             colorText: Colors.white);
//         return;
//       }
//
//       // Show loading indicator
//       Get.dialog(
//         Center(child: CircularProgressIndicator()),
//         barrierDismissible: false,
//       );
//
//       final wir = wirDetail.value!;
//       final pdf = pw.Document();
//
//       // Load logo if available
//       pw.ImageProvider? logoImage;
//       if (wir.clientLogo != null && wir.clientLogo!.isNotEmpty) {
//         try {
//           final imageData = await networkImage(wir.clientLogo!);
//           logoImage = imageData;
//         } catch (e) {
//           // Logo loading failed, continue without logo
//         }
//       }
//
//       // Load signature images if available
//       pw.ImageProvider? contractorSignImage;
//       pw.ImageProvider? inspectorSignImage;
//
//       if (wir.contractorRepSign != null && wir.contractorRepSign!.isNotEmpty) {
//         try {
//           contractorSignImage = await networkImage(wir.contractorRepSign!);
//         } catch (e) {
//           // Signature loading failed
//         }
//       }
//
//       if (wir.inspectorSign != null && wir.inspectorSign!.isNotEmpty) {
//         try {
//           inspectorSignImage = await networkImage(wir.inspectorSign!);
//         } catch (e) {
//           // Signature loading failed
//         }
//       }
//
//       // Check which attachments exist
//       bool hasAttachment1 = wir.attachments.any((a) => a.name.toLowerCase().contains('key plan') || a.name.contains('1'));
//       bool hasAttachment2 = wir.attachments.any((a) => a.name.toLowerCase().contains('method statement') || a.name.toLowerCase().contains('checklist') || a.name.contains('2'));
//       bool hasAttachment3 = wir.attachments.any((a) => a.name.toLowerCase().contains('mep') || a.name.toLowerCase().contains('interface') || a.name.contains('3'));
//       bool hasAttachment4 = wir.attachments.any((a) => a.name.toLowerCase().contains('gfc') || a.name.toLowerCase().contains('shop drawing') || a.name.contains('4'));
//       bool hasAttachment5 = wir.attachments.any((a) => a.name.toLowerCase().contains('other') || a.name.contains('5'));
//
//       // ADD FIRST PAGE (WIR Details - your existing page code)
//       pdf.addPage(
//         pw.Page(
//           pageFormat: PdfPageFormat.a4,
//           margin: pw.EdgeInsets.all(20),
//           build: (context) {
//             return pw.Column(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 // Header
//                 pw.Container(
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Column(
//                     children: [
//                       // Top row with logo space
//                       pw.Container(
//                         padding: pw.EdgeInsets.all(10),
//                         decoration: pw.BoxDecoration(
//                           border: pw.Border(
//                               bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
//                         ),
//                         child: pw.Row(
//                           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                           children: [
//                             pw.Container(
//                               width: 150,
//                               child: logoImage != null
//                                   ? pw.Image(logoImage, height: 40)
//                                   : pw.TText('HORIZON\nINDUSTRIAL PARKS',
//                                   style: pw.TextStyle(
//                                       fontSize: 12, fontWeight: pw.FontWeight.bold)),
//                             ),
//                             pw.Container(width: 150),
//                             pw.Container(width: 150),
//                           ],
//                         ),
//                       ),
//                       // Project and WIR info row
//                       pw.Container(
//                         decoration: pw.BoxDecoration(
//                           border: pw.Border(
//                               bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
//                         ),
//                         child: pw.Row(
//                           children: [
//                             pw.Expanded(
//                               child: pw.Container(
//                                 padding: pw.EdgeInsets.all(8),
//                                 decoration: pw.BoxDecoration(
//                                   border: pw.Border(
//                                       right: pw.BorderSide(color: PdfColors.black, width: 1)),
//                                 ),
//                                 child: pw.Column(
//                                   crossAxisAlignment: pw.CrossAxisAlignment.start,
//                                   children: [
//                                     pw.TText('Project: ${wir.descriptionOfWork.isNotEmpty ? wir.descriptionOfWork : ""}',
//                                         style: pw.TextStyle(
//                                             fontSize: 10, fontWeight: pw.FontWeight.bold)),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             pw.Expanded(
//                               child: pw.Container(
//                                 padding: pw.EdgeInsets.all(8),
//                                 child: pw.Center(
//                                   child: pw.TText('WORK INSPECTION REQUEST (WIR)',
//                                       style: pw.TextStyle(
//                                           fontSize: 10, fontWeight: pw.FontWeight.bold)),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       // Date and Inspection info
//                       pw.Container(
//                         decoration: pw.BoxDecoration(
//                           border: pw.Border(
//                               bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
//                         ),
//                         child: pw.Row(
//                           children: [
//                             _buildPdfCell('Date of Submission:', formatDate(wir.dateOfSubmission)),
//                             _buildPdfCell('Inspection Request No.:', wir.inspectionRequestNo),
//                           ],
//                         ),
//                       ),
//                       pw.Container(
//                         decoration: pw.BoxDecoration(
//                           border: pw.Border(
//                               bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
//                         ),
//                         child: pw.Row(
//                           children: [
//                             _buildPdfCell('Date Of Inspection:', formatDate(wir.dateOfInspection)),
//                             _buildPdfCell('Time Of Inspection:', wir.timeOfInspection),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // Description of Work
//                 pw.Container(
//                   width: double.infinity,
//                   padding: pw.EdgeInsets.all(8),
//                   margin: pw.EdgeInsets.only(top: 2),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.TText('Description of Work to be Inspected',
//                           style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
//                       pw.SizedBox(height: 20),
//                       pw.TText(wir.descriptionOfWork.isNotEmpty ? wir.descriptionOfWork : '',
//                           style: pw.TextStyle(fontSize: 10)),
//                       pw.SizedBox(height: 20),
//                     ],
//                   ),
//                 ),
//
//                 // Location and other details
//                 pw.Container(
//                   margin: pw.EdgeInsets.only(top: 2),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Column(
//                     children: [
//                       pw.Row(
//                         children: [
//                           _buildPdfCell('Location/Gridlines:', wir.locationGridlines),
//                           _buildPdfCell('Approved WMS Ref. No:', wir.approvedWmsRefNo),
//                         ],
//                       ),
//                       pw.Container(
//                         decoration: pw.BoxDecoration(
//                           border: pw.Border(
//                               top: pw.BorderSide(color: PdfColors.black, width: 1)),
//                         ),
//                         child: pw.Row(
//                           children: [
//                             _buildPdfCell('Zone/Area:', wir.zoneArea),
//                             _buildPdfCell('Element:', wir.element),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // Work Types Section - HORIZONTAL LAYOUT
//                 pw.Container(
//                   width: double.infinity,
//                   padding: pw.EdgeInsets.all(8),
//                   margin: pw.EdgeInsets.only(top: 2),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.TText('Work Types:',
//                           style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
//                       pw.SizedBox(height: 8),
//                       if (wir.workTypes.isNotEmpty)
//                         pw.Wrap(
//                           spacing: 8,
//                           runSpacing: 6,
//                           children: wir.workTypes.map((type) {
//                             return pw.Row(
//                               mainAxisSize: pw.MainAxisSize.min,
//                               children: [
//                                 _buildCheckbox(true),
//                                 pw.SizedBox(width: 4),
//                                 pw.TText(type, style: pw.TextStyle(fontSize: 9)),
//                               ],
//                             );
//                           }).toList(),
//                         )
//                       else
//                         pw.SizedBox(height: 20),
//                       pw.SizedBox(height: 8),
//                     ],
//                   ),
//                 ),
//
//                 // We request for inspection section
//                 pw.Container(
//                   width: double.infinity,
//                   padding: pw.EdgeInsets.all(8),
//                   margin: pw.EdgeInsets.only(top: 2),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.TText('We request for inspection (note):', style: pw.TextStyle(fontSize: 9)),
//                       pw.SizedBox(height: 15),
//                     ],
//                   ),
//                 ),
//
//                 // Attachments section with checkboxes
//                 pw.Container(
//                   width: double.infinity,
//                   padding: pw.EdgeInsets.all(8),
//                   margin: pw.EdgeInsets.only(top: 2),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.TText('Attachments:',
//                           style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
//                       pw.SizedBox(height: 4),
//                       _buildCheckboxRow(hasAttachment1, '1. Area of Inspection Requested, Marked in Key Plan'),
//                       _buildCheckboxRow(hasAttachment2, '2. Inspection Request/Method Statement/Construction Checklist'),
//                       _buildCheckboxRow(hasAttachment3, '3. MEP / Interface / Area Clearance Form'),
//                       _buildCheckboxRow(hasAttachment4, '4. GFC/Shop Drawing (Attached or Referred)'),
//                       _buildCheckboxRow(hasAttachment5, '5. Other Documents'),
//                       pw.SizedBox(height: 10),
//                     ],
//                   ),
//                 ),
//
//                 // Contractor signature section with image
//                 pw.Container(
//                   margin: pw.EdgeInsets.only(top: 2),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Row(
//                     children: [
//                       pw.Expanded(
//                         flex: 3,
//                         child: pw.Container(
//                           padding: pw.EdgeInsets.all(8),
//                           decoration: pw.BoxDecoration(
//                             border: pw.Border(right: pw.BorderSide(color: PdfColors.black, width: 1)),
//                           ),
//                           child: pw.Column(
//                             crossAxisAlignment: pw.CrossAxisAlignment.start,
//                             children: [
//                               pw.TText('Contractor Rep Name(Signature)',
//                                   style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
//                               pw.SizedBox(height: 8),
//                               pw.TText(wir.contractorRepName.isNotEmpty ? wir.contractorRepName : '',
//                                   style: pw.TextStyle(fontSize: 8)),
//                               if (contractorSignImage != null) ...[
//                                 pw.SizedBox(height: 8),
//                                 pw.Image(contractorSignImage, height: 40, width: 80, fit: pw.BoxFit.contain),
//                               ] else ...[
//                                 pw.SizedBox(height: 25),
//                               ],
//                             ],
//                           ),
//                         ),
//                       ),
//                       pw.Expanded(
//                         flex: 1,
//                         child: pw.Container(
//                           padding: pw.EdgeInsets.all(8),
//                           child: pw.Column(
//                             crossAxisAlignment: pw.CrossAxisAlignment.start,
//                             children: [
//                               pw.TText('Date', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
//                               pw.SizedBox(height: 5),
//                               pw.TText(_formatDateForPdf(wir.contractorRepSignDate), style: pw.TextStyle(fontSize: 8)),
//                               pw.SizedBox(height: 20),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // Consultant's Comments (EMPTY - Just section header)
//                 pw.Container(
//                   width: double.infinity,
//                   padding: pw.EdgeInsets.all(8),
//                   margin: pw.EdgeInsets.only(top: 2),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.TText("Consultant's Comments (Response)",
//                           style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
//                       pw.SizedBox(height: 10),
//                       pw.TText('Decision:', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
//                       pw.SizedBox(height: 30),
//                     ],
//                   ),
//                 ),
//
//                 // Required Actions
//                 pw.Container(
//                   width: double.infinity,
//                   padding: pw.EdgeInsets.all(8),
//                   margin: pw.EdgeInsets.only(top: 2),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.TText('Required Action(s) By The Contractor:',
//                           style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
//                       pw.SizedBox(height: 30),
//                     ],
//                   ),
//                 ),
//
//                 // PMC/Inspector signature with image
//                 pw.Container(
//                   margin: pw.EdgeInsets.only(top: 2),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Row(
//                     children: [
//                       pw.Expanded(
//                         flex: 3,
//                         child: pw.Container(
//                           padding: pw.EdgeInsets.all(8),
//                           decoration: pw.BoxDecoration(
//                             border: pw.Border(right: pw.BorderSide(color: PdfColors.black, width: 1)),
//                           ),
//                           child: pw.Column(
//                             crossAxisAlignment: pw.CrossAxisAlignment.start,
//                             children: [
//                               pw.TText('PMC/Inspector Name(Signature)',
//                                   style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
//                               pw.SizedBox(height: 8),
//                               pw.TText(wir.inspectorName.isNotEmpty ? wir.inspectorName : '',
//                                   style: pw.TextStyle(fontSize: 8)),
//                               if (inspectorSignImage != null) ...[
//                                 pw.SizedBox(height: 8),
//                                 pw.Image(inspectorSignImage, height: 40, width: 80, fit: pw.BoxFit.contain),
//                               ] else ...[
//                                 pw.SizedBox(height: 25),
//                               ],
//                             ],
//                           ),
//                         ),
//                       ),
//                       pw.Expanded(
//                         flex: 1,
//                         child: pw.Container(
//                           padding: pw.EdgeInsets.all(8),
//                           child: pw.Column(
//                             crossAxisAlignment: pw.CrossAxisAlignment.start,
//                             children: [
//                               pw.TText('Date', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
//                               pw.SizedBox(height: 5),
//                               pw.TText(_formatDateForPdf(wir.inspectorSignDate), style: pw.TextStyle(fontSize: 8)),
//                               pw.SizedBox(height: 20),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             );
//           },
//         ),
//       );
//
//       // NOW ADD ATTACHMENT PAGES
//       if (wir.attachments.isNotEmpty) {
//         for (var attachment in wir.attachments) {
//           try {
//             final fileUrl = attachment.file;
//             final fileName = attachment.name.toLowerCase();
//
//             // Determine file type
//             if (fileName.endsWith('.pdf')) {
//               // Handle PDF files
//               await _addPdfAttachment(pdf, fileUrl, attachment.name);
//             } else if (fileName.endsWith('.jpg') || fileName.endsWith('.jpeg') ||
//                 fileName.endsWith('.png') || fileName.endsWith('.gif')) {
//               // Handle image files
//               await _addImageAttachment(pdf, fileUrl, attachment.name);
//             } else if (fileName.endsWith('.doc') || fileName.endsWith('.docx')) {
//               // Handle Word files - show placeholder page
//               _addPlaceholderPage(pdf, attachment.name, 'Word Document', Icons.description);
//             } else if (fileName.endsWith('.xls') || fileName.endsWith('.xlsx')) {
//               // Handle Excel files - show placeholder page
//               _addPlaceholderPage(pdf, attachment.name, 'Excel Spreadsheet', Icons.table_chart);
//             } else {
//               // Handle other files - show placeholder page
//               _addPlaceholderPage(pdf, attachment.name, 'Document', Icons.insert_drive_file);
//             }
//           } catch (e) {
//             print('Error adding attachment ${attachment.name}: $e');
//             // Add error page
//             _addErrorPage(pdf, attachment.name);
//           }
//         }
//       }
//
//       // Close loading dialog
//       Get.back();
//
//       // Save and share PDF
//       await Printing.sharePdf(
//         bytes: await pdf.save(),
//         filename: 'WIR_${wir.inspectionRequestNo}_${DateTime.now().millisecondsSinceEpoch}.pdf',
//       );
//
//       Get.snackbar('Success', 'PDF generated successfully',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.green,
//           colorText: Colors.white);
//     } catch (e) {
//       // Close loading dialog if open
//       if (Get.isDialogOpen ?? false) {
//         Get.back();
//       }
//       Get.snackbar('Error', 'Failed to generate PDF: $e',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//     }
//   }
//
// // Helper method to add PDF attachment pages
//   Future<void> _addPdfAttachment(pw.Document pdf, String pdfUrl, String fileName) async {
//     try {
//       // Download PDF from URL
//       final response = await getHttp(pdfUrl);
//       if (response.statusCode == 200) {
//         final pdfBytes = response.bodyBytes;
//
//         // Load the external PDF
//         final externalPdf = await PdfDocument.openData(pdfBytes);
//
//         // Add each page from the external PDF
//         for (var i = 0; i < externalPdf.pagesCount; i++) {
//           final page = await externalPdf.getPage(i);
//           final pageImage = await page.render(
//             width: page.width * 2,
//             height: page.height * 2,
//           );
//
//           await page.close();
//
//           // Add the rendered page as an image
//           final image = pw.MemoryImage(pageImage!.bytes);
//           pdf.addPage(
//             pw.Page(
//               pageFormat: PdfPageFormat.a4,
//               build: (context) => pw.Center(
//                 child: pw.Image(image, fit: pw.BoxFit.contain),
//               ),
//             ),
//           );
//         }
//       }
//     } catch (e) {
//       print('Error adding PDF attachment: $e');
//       _addPlaceholderPage(pdf, fileName, 'PDF Document (Could not load)', Icons.picture_as_pdf);
//     }
//   }
//
// // Helper method to add image attachment page
//   Future<void> _addImageAttachment(pw.Document pdf, String imageUrl, String fileName) async {
//     try {
//       final image = await networkImage(imageUrl);
//
//       pdf.addPage(
//         pw.Page(
//           pageFormat: PdfPageFormat.a4,
//           margin: pw.EdgeInsets.all(20),
//           build: (context) => pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               pw.Container(
//                 padding: pw.EdgeInsets.all(10),
//                 decoration: pw.BoxDecoration(
//                   color: PdfColors.grey300,
//                   borderRadius: pw.BorderRadius.circular(5),
//                 ),
//                 child: pw.TText(
//                   'Attachment: $fileName',
//                   style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
//                 ),
//               ),
//               pw.SizedBox(height: 20),
//               pw.Expanded(
//                 child: pw.Center(
//                   child: pw.Image(image, fit: pw.BoxFit.contain),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     } catch (e) {
//       print('Error adding image attachment: $e');
//       _addPlaceholderPage(pdf, fileName, 'Image (Could not load)', Icons.image);
//     }
//   }
//
// // Helper method to add placeholder page for non-PDF/image files
//   void _addPlaceholderPage(pw.Document pdf, String fileName, String fileType, IconData icon) {
//     pdf.addPage(
//       pw.Page(
//         pageFormat: PdfPageFormat.a4,
//         margin: pw.EdgeInsets.all(40),
//         build: (context) => pw.Center(
//           child: pw.Column(
//             mainAxisAlignment: pw.MainAxisAlignment.center,
//             children: [
//               pw.Container(
//                 width: 100,
//                 height: 100,
//                 decoration: pw.BoxDecoration(
//                   color: PdfColors.grey300,
//                   borderRadius: pw.BorderRadius.circular(10),
//                 ),
//                 child: pw.Center(
//                   child: pw.Icon(
//                     pw.IconData(icon.codePoint),
//                     size: 60,
//                     color: PdfColors.grey600,
//                   ),
//                 ),
//               ),
//               pw.SizedBox(height: 30),
//               pw.TText(
//                 fileType,
//                 style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
//               ),
//               pw.SizedBox(height: 10),
//               pw.Container(
//                 padding: pw.EdgeInsets.all(15),
//                 decoration: pw.BoxDecoration(
//                   color: PdfColors.grey200,
//                   borderRadius: pw.BorderRadius.circular(8),
//                 ),
//                 child: pw.TText(
//                   fileName,
//                   style: pw.TextStyle(fontSize: 12),
//                   textAlign: pw.TextAlign.center,
//                 ),
//               ),
//               pw.SizedBox(height: 20),
//               pw.TText(
//                 'This file type cannot be embedded in PDF.',
//                 style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
//                 textAlign: pw.TextAlign.center,
//               ),
//               pw.TText(
//                 'Please access the original file separately.',
//                 style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
//                 textAlign: pw.TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
// // Helper method to add error page
//   void _addErrorPage(pw.Document pdf, String fileName) {
//     pdf.addPage(
//       pw.Page(
//         pageFormat: PdfPageFormat.a4,
//         margin: pw.EdgeInsets.all(40),
//         build: (context) => pw.Center(
//           child: pw.Column(
//             mainAxisAlignment: pw.MainAxisAlignment.center,
//             children: [
//               pw.Icon(
//                 pw.IconData(Icons.error.codePoint),
//                 size: 60,
//                 color: PdfColors.red,
//               ),
//               pw.SizedBox(height: 20),
//               pw.TText(
//                 'Error Loading Attachment',
//                 style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.red),
//               ),
//               pw.SizedBox(height: 10),
//               pw.TText(
//                 fileName,
//                 style: pw.TextStyle(fontSize: 12),
//                 textAlign: pw.TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
// // Helper method to build PDF cells (returns empty string instead of N/A)
//   pw.Widget _buildPdfCell(String label, String value) {
//     return pw.Expanded(
//       child: pw.Container(
//         padding: pw.EdgeInsets.all(8),
//         decoration: pw.BoxDecoration(
//           border: pw.Border(right: pw.BorderSide(color: PdfColors.black, width: 1)),
//         ),
//         child: pw.Row(
//           crossAxisAlignment: pw.CrossAxisAlignment.start,
//           children: [
//             pw.TText('$label ', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
//             pw.Expanded(
//               child: pw.TText(value.isNotEmpty ? value : '', style: pw.TextStyle(fontSize: 9)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//   pw.Widget _buildCheckboxRow(bool isChecked, String text) {
//     return pw.Padding(
//       padding: pw.EdgeInsets.only(bottom: 3),
//       child: pw.Row(
//         crossAxisAlignment: pw.CrossAxisAlignment.start,
//         children: [
//           _buildCheckbox(isChecked),
//           pw.SizedBox(width: 6),
//           pw.Expanded(
//             child: pw.TText(text, style: pw.TextStyle(fontSize: 9)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   pw.Widget _buildCheckbox(bool isChecked) {
//     return pw.Container(
//       width: 11,
//       height: 11,
//       margin: pw.EdgeInsets.only(top: 1),
//       child: pw.CustomPaint(
//         size: const PdfPoint(11, 11),
//         painter: (PdfGraphics canvas, PdfPoint size) {
//           // Draw the checkbox border
//           canvas.drawRect(0, 0, size.x, size.y);
//           canvas.setStrokeColor(PdfColors.black);
//           canvas.setLineWidth(1);
//           canvas.strokePath();
//
//           // Draw the tick mark if checked
//           if (isChecked) {
//             canvas.setStrokeColor(PdfColors.black);
//             canvas.setLineWidth(1.2);
//
//             // CORRECTED: Draw the tick mark with proper orientation
//             // First line: bottom-left to middle (going UP in PDF coordinates)
//             canvas.drawLine(2, 8, 4.5, 3);
//             canvas.strokePath();
//
//             // Second line: middle to top-right (going UP in PDF coordinates)
//             canvas.drawLine(4.5, 3, 9, 8);
//             canvas.strokePath();
//           }
//         },
//       ),
//     );
//   }
//
// // Helper to format dates - returns empty string instead of N/A
//   String _formatDateForPdf(String? dateString) {
//     if (dateString == null || dateString.isEmpty) return '';
//     return formatDateTime(dateString); // Use your existing formatDateTime method
//   }

  // Helper method to format date with time
  String formatDateTime(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  // Helper method to get status color
  String getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return '0xFFFFA726'; // Orange
      case 'APPROVED':
        return '0xFF66BB6A'; // Green
      case 'REJECTED':
        return '0xFFEF5350'; // Red
      case 'DRAFT':
        return '0xFF9E9E9E'; // Grey
      default:
        return '0xFF42A5F5'; // Blue
    }
  }
}
