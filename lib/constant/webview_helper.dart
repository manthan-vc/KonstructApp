// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

class WebviewHelper {
  static Future<void> handleWebviewDownload(
    BuildContext context,
    DownloadStartRequest downloadStartRequest, {
    InAppWebViewController? controller,
  }) async {
    try {
      Fluttertoast.showToast(
        msg: "Downloading report...",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );

      final String urlString = downloadStartRequest.url.toString();
      String fileName = downloadStartRequest.suggestedFilename ?? '';
      List<int>? fileBytes;

      // 1. Handle Blob URL schemes specifically using WebView JS context & _blobCache
      final bool isBlobUrl = downloadStartRequest.url.scheme == 'blob' ||
          urlString.startsWith('blob:');

      if (isBlobUrl) {
        if (controller != null) {
          try {
            final completer = Completer<String>();
            final handlerName =
                'blobHandler_${DateTime.now().millisecondsSinceEpoch}';

            controller.addJavaScriptHandler(
              handlerName: handlerName,
              callback: (args) {
                if (args.isNotEmpty && !completer.isCompleted) {
                  completer.complete(args[0].toString());
                }
              },
            );

            await controller.evaluateJavascript(source: '''
              (function() {
                try {
                  var targetUrl = '$urlString';
                  var blob = (window._blobCache && window._blobCache[targetUrl]) ? window._blobCache[targetUrl] : null;
                  
                  if (!blob && window._lastBlob) {
                    blob = window._lastBlob;
                  }

                  if (!blob && window._blobCache) {
                    var keys = Object.keys(window._blobCache);
                    if (keys.length > 0) {
                      blob = window._blobCache[keys[keys.length - 1]];
                    }
                  }

                  function send(data) {
                    if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
                      window.flutter_inappwebview.callHandler('$handlerName', data);
                    }
                  }

                  function readBlob(b) {
                    var reader = new FileReader();
                    reader.onloadend = function() {
                      send(reader.result);
                    };
                    reader.onerror = function(err) {
                      send('ERROR: FileReader error: ' + err);
                    };
                    reader.readAsDataURL(b);
                  }

                  if (blob) {
                    readBlob(blob);
                  } else {
                    fetch(targetUrl).then(function(response) {
                      if (!response.ok) {
                        send('ERROR: fetch status ' + response.status);
                        return;
                      }
                      return response.blob();
                    }).then(function(b) {
                      if (b) readBlob(b);
                    }).catch(function(e) {
                      send('ERROR: fetch catch ' + e.message);
                    });
                  }
                } catch(e) {
                  if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
                    window.flutter_inappwebview.callHandler('$handlerName', 'ERROR: exception ' + e.message);
                  }
                }
              })();
            ''');

            final result = await completer.future.timeout(
              const Duration(seconds: 15),
              onTimeout: () => 'ERROR: Timeout retrieving blob data',
            );

            controller.removeJavaScriptHandler(handlerName: handlerName);

            if (result.startsWith('ERROR:')) {
              throw Exception(result);
            }

            if (result.contains(',')) {
              final base64String = result.split(',').last;
              fileBytes = base64Decode(base64String);

              if (fileName.isEmpty) {
                final header = result.split(',').first;
                String extension = 'bin';
                if (header.contains('pdf')) {
                  extension = 'pdf';
                } else if (header.contains('excel') ||
                    header.contains('sheet')) {
                  extension = 'xlsx';
                } else if (header.contains('word') ||
                    header.contains('document')) {
                  extension = 'docx';
                } else if (header.contains('image/png')) {
                  extension = 'png';
                } else if (header.contains('image/jpeg')) {
                  extension = 'jpg';
                } else if (header.contains('csv') ||
                    header.contains('text/csv')) {
                  extension = 'csv';
                }
                fileName =
                    'downloaded_file_${DateTime.now().millisecondsSinceEpoch}.$extension';
              }
            }
          } catch (e) {
            throw Exception("Failed to retrieve blob data from WebView: $e");
          }
        }
        if (fileBytes == null) {
          throw Exception("Failed to retrieve blob data from WebView");
        }
      }

      // 2. Handle HTTP/HTTPS URLs via JS fetch (with credentials)
      if (fileBytes == null &&
          controller != null &&
          (downloadStartRequest.url.scheme == 'http' ||
              downloadStartRequest.url.scheme == 'https')) {
        try {
          final result = await controller.evaluateJavascript(source: '''
            (async function() {
              try {
                const response = await fetch('$urlString', { credentials: 'include' });
                if (!response.ok) return null;
                const blob = await response.blob();
                return await new Promise((resolve, reject) => {
                  const reader = new FileReader();
                  reader.onloadend = () => resolve(reader.result);
                  reader.onerror = reject;
                  reader.readAsDataURL(blob);
                });
              } catch (e) {
                return null;
              }
            })();
          ''');

          if (result != null && result is String && result.contains(',')) {
            final base64String = result.split(',').last;
            fileBytes = base64Decode(base64String);

            if (fileName.isEmpty) {
              final header = result.split(',').first;
              String extension = 'bin';
              if (header.contains('pdf')) {
                extension = 'pdf';
              } else if (header.contains('excel') || header.contains('sheet')) {
                extension = 'xlsx';
              } else if (header.contains('word') ||
                  header.contains('document')) {
                extension = 'docx';
              } else if (header.contains('image/png')) {
                extension = 'png';
              } else if (header.contains('image/jpeg')) {
                extension = 'jpg';
              } else if (header.contains('csv') ||
                  header.contains('text/csv')) {
                extension = 'csv';
              }
              fileName =
                  'downloaded_file_${DateTime.now().millisecondsSinceEpoch}.$extension';
            }
          }
        } catch (_) {}
      }

      // 3. Handle Data URL schemes directly
      if (fileBytes == null && downloadStartRequest.url.scheme == 'data') {
        final dataUri = Uri.parse(urlString);
        final data = dataUri.data;
        if (data != null) {
          fileBytes = data.contentAsBytes();

          if (fileName.isEmpty) {
            String extension = 'bin';
            final mimeType = data.mimeType;
            if (mimeType.contains('pdf')) {
              extension = 'pdf';
            } else if (mimeType.contains('excel') ||
                mimeType.contains('sheet')) {
              extension = 'xlsx';
            } else if (mimeType.contains('word') ||
                mimeType.contains('document')) {
              extension = 'docx';
            } else if (mimeType.contains('image/png')) {
              extension = 'png';
            } else if (mimeType.contains('image/jpeg')) {
              extension = 'jpg';
            } else if (mimeType.contains('csv') ||
                mimeType.contains('text/csv')) {
              extension = 'csv';
            }
            fileName =
                'downloaded_file_${DateTime.now().millisecondsSinceEpoch}.$extension';
          }
        }
      }

      // 4. Fallback to HTTP GET with Cookies (only for http/https URLs)
      if (fileBytes == null && !isBlobUrl) {
        final cookieManager = CookieManager.instance();
        final cookies =
            await cookieManager.getCookies(url: downloadStartRequest.url);
        final cookieHeader =
            cookies.map((c) => '${c.name}=${c.value}').join('; ');

        final response = await http.get(
          downloadStartRequest.url,
          headers: {
            'User-Agent': downloadStartRequest.userAgent ?? '',
            if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
          },
        );

        if (response.statusCode != 200) {
          throw Exception("Server returned status code ${response.statusCode}");
        }
        fileBytes = response.bodyBytes;

        if (fileName.isEmpty) {
          final contentDisposition = downloadStartRequest.contentDisposition;
          if (contentDisposition != null) {
            final regExp = RegExp(r'filename="?([^";\n]+)"?');
            final match = regExp.firstMatch(contentDisposition);
            if (match != null) {
              fileName = match.group(1) ?? '';
            }
          }
        }
        if (fileName.isEmpty) {
          fileName = downloadStartRequest.url.pathSegments.isNotEmpty
              ? downloadStartRequest.url.pathSegments.last
              : 'report.pdf';
        }
      }

      if (fileBytes == null || fileBytes.isEmpty) {
        throw Exception("Downloaded file content is empty");
      }

      // Clean filename (remove characters not allowed in filenames or quotes)
      fileName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();

      // Always save primary copy to application documents directory (guaranteed writable)
      final appDocDir = await getApplicationDocumentsDirectory();
      final file = File('${appDocDir.path}/$fileName');
      await file.writeAsBytes(fileBytes);

      // Attempt to save secondary copy to public Android Downloads directory if accessible
      if (Platform.isAndroid) {
        try {
          if (await Permission.storage.isGranted ||
              await Permission.storage.request().isGranted) {
            final publicDownloadDir = Directory('/storage/emulated/0/Download');
            if (await publicDownloadDir.exists()) {
              final publicFile = File('${publicDownloadDir.path}/$fileName');
              await publicFile.writeAsBytes(fileBytes);
            }
          }
        } catch (_) {}
      }

      Fluttertoast.showToast(
        msg: "Download complete: $fileName",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );

      // Verify the widget is still mounted before showing the dialog
      if (!context.mounted) return;

      // Show a download completion dialog with options to Open, Share/Save, or Close
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Download Complete".tr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: "Inter",
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "${"Successfully saved to Downloads:".tr} \n\"$fileName\"",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      fontFamily: "Inter",
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () async {
                      Navigator.of(dialogContext).pop();
                      final result = await OpenFilex.open(file.path);
                      if (result.type != ResultType.done) {
                        Fluttertoast.showToast(
                          msg: "${"Could not open file:".tr} ${result.message}",
                          toastLength: Toast.LENGTH_LONG,
                        );
                      }
                    },
                    icon: const Icon(Icons.open_in_new, color: Colors.white),
                    label: Text("Open File".tr),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      Share.shareXFiles([XFile(file.path)], text: fileName);
                    },
                    icon: const Icon(Icons.share, color: Colors.blue),
                    label: Text("Share / Save As...".tr),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      side: const BorderSide(color: Colors.blue),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(
                      "Close".tr,
                      style: const TextStyle(
                          color: Colors.grey, fontFamily: "Inter"),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Download failed: $e",
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }
}
