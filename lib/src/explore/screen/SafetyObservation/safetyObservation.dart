// Dart imports:
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/constant/webview_helper.dart';
import '../../../../widget/custom_text_t.dart';
import 'MakerViewObservation/makerViewObservation.dart';
import 'RaiseSafetyObservation/raise_safety_observation.dart';
import 'safety_observation_controller.dart';

class SafetyObservation extends StatefulWidget {
  const SafetyObservation({super.key});

  @override
  State<SafetyObservation> createState() => _SafetyObservationState();
}

class _SafetyObservationState extends State<SafetyObservation> {
  late final SafetyObservationWebController _webController;
  InAppWebViewController? _webViewController;
  bool _isPageLoading = false;
  bool _showWebView = true;

  @override
  void initState() {
    super.initState();
    _webController = Get.put(SafetyObservationWebController());

    // Watch the finalUrl and load the request when it is set
    ever(_webController.finalUrl, (String url) async {
      if (url.isNotEmpty && _webViewController != null) {
        final currentUrl = await _webViewController!.getUrl();
        if (currentUrl?.toString() != url) {
          _webViewController!.loadUrl(
            urlRequest: URLRequest(url: WebUri(url)),
          );
        }
      }
    });
  }

  void _openImageViewer(String imageUrl) {
    if (imageUrl.isEmpty) return;

    Widget imageWidget;
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',').last;
        final bytes = base64Decode(base64String);
        imageWidget = Image.memory(bytes, fit: BoxFit.contain);
      } catch (_) {
        imageWidget = const Center(
          child: Icon(Icons.broken_image, color: Colors.white, size: 48),
        );
      }
    } else if (imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://')) {
      imageWidget = CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.contain,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
        errorWidget: (context, url, error) => const Center(
          child: Icon(Icons.broken_image, color: Colors.white, size: 48),
        ),
      );
    } else if (imageUrl.startsWith('file://') || File(imageUrl).existsSync()) {
      final path = imageUrl.replaceFirst('file://', '');
      imageWidget = Image.file(File(path), fit: BoxFit.contain);
    } else {
      imageWidget = CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.contain,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
        errorWidget: (context, url, error) => const Center(
          child: Icon(Icons.broken_image, color: Colors.white, size: 48),
        ),
      );
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (ctx) {
        return Dialog.fullscreen(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: Center(child: imageWidget),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Material(
                        color: Colors.black54,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ),
                      Material(
                        color: Colors.black54,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          tooltip: 'Cancel / Close',
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _handleBack() async {
    if (_showWebView &&
        _webViewController != null &&
        await _webViewController!.canGoBack()) {
      final history = await _webViewController!.getCopyBackForwardList();
      if (history != null && (history.currentIndex ?? 0) > 0) {
        final currentIndex = history.currentIndex!;
        final previousItem = history.list?[currentIndex - 1];
        final previousUrl = previousItem?.url?.toString() ?? '';

        if (previousUrl.contains('mobile-login') ||
            previousUrl.contains('/auth/')) {
          return true;
        }

        await _webViewController!.goBack();
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _handleBack();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: ColorConstant.primary,
          iconTheme: const IconThemeData(color: Colors.white),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final shouldPop = await _handleBack();
              if (shouldPop && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          title: const TText(
            'Safety Observation',
            style: TextStyle(
              color: Colors.white,
              fontFamily: "Inter",
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                _showWebView ? Icons.widgets : Icons.web,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  _showWebView = !_showWebView;
                });
              },
              tooltip: 'Toggle View',
            ),
          ],
        ),
        floatingActionButton: _showWebView
            ? null
            : Obx(() {
                if (_webController.userRole.value.toUpperCase() != 'MAKER') {
                  return FloatingActionButton.extended(
                    onPressed: () {
                      Get.to(() => const RaiseSafetyObservation());
                    },
                    backgroundColor: const Color(0xFFFF7A22),
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const TText(
                      'Raise Safety Observation',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
        body: !_showWebView
            ? _buildNativeList()
            : Obx(() {
                if (_webController.isApiLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (_webController.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          TText(
                            _webController.errorMessage.value,
                            style: const TextStyle(
                                color: Colors.black, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () {
                              _webController.fetchMobileLoginUrl();
                            },
                            child: const TText('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Stack(
                  children: [
                    SafeArea(
                      child: InAppWebView(
                        initialUrlRequest:
                            _webController.finalUrl.value.isNotEmpty
                                ? URLRequest(
                                    url: WebUri(_webController.finalUrl.value))
                                : null,
                        initialUserScripts: UnmodifiableListView([
                          UserScript(
                            source: '''
                            (function() {
                              if (window._blobInterceptorInjected) return;
                              window._blobInterceptorInjected = true;
                              window._blobCache = window._blobCache || {};
                              window._lastBlob = null;

                              var origCreate = URL.createObjectURL;
                              if (origCreate) {
                                URL.createObjectURL = function(blob) {
                                  var url = origCreate.call(URL, blob);
                                  if (url && blob) {
                                    window._blobCache[url] = blob;
                                    window._lastBlob = blob;
                                  }
                                  return url;
                                };
                              }

                              var origRevoke = URL.revokeObjectURL;
                              if (origRevoke) {
                                URL.revokeObjectURL = function(url) {
                                  setTimeout(function() {
                                    if (window._blobCache && window._blobCache[url]) {
                                      delete window._blobCache[url];
                                    }
                                    try { origRevoke.call(URL, url); } catch(e) {}
                                  }, 120000);
                                };
                              }
                            })();
                          ''',
                            injectionTime:
                                UserScriptInjectionTime.AT_DOCUMENT_START,
                          ),
                        ]),
                        initialSettings: InAppWebViewSettings(
                          javaScriptEnabled: true,
                          useOnDownloadStart: true,
                          allowFileAccess: true,
                          allowContentAccess: true,
                          domStorageEnabled: true,
                          databaseEnabled: true,
                          supportZoom: false,
                          builtInZoomControls: false,
                          displayZoomControls: false,
                        ),
                        onWebViewCreated: (controller) {
                          _webViewController = controller;

                          controller.addJavaScriptHandler(
                            handlerName: 'openImageViewer',
                            callback: (args) {
                              if (args.isNotEmpty && args[0] != null) {
                                final imgUrl = args[0].toString();
                                if (imgUrl.isNotEmpty) {
                                  _openImageViewer(imgUrl);
                                }
                              }
                              return null;
                            },
                          );

                          // Register handler: JS calls this when camera capture is needed
                          controller.addJavaScriptHandler(
                            handlerName: 'openCamera',
                            callback: (args) async {
                              final cameraStatus =
                                  await Permission.camera.request();
                              if (!cameraStatus.isGranted) return null;

                              final picker = ImagePicker();
                              final XFile? photo = await picker.pickImage(
                                source: ImageSource.camera,
                                imageQuality: 85,
                              );
                              if (photo == null) return null;

                              final bytes =
                                  await File(photo.path).readAsBytes();
                              final base64Str = base64Encode(bytes);
                              final ext =
                                  photo.path.toLowerCase().endsWith('.png')
                                      ? 'png'
                                      : 'jpeg';
                              return 'data:image/$ext;base64,$base64Str';
                            },
                          );

                          controller.addJavaScriptHandler(
                            handlerName: 'openGallery',
                            callback: (args) async {
                              final picker = ImagePicker();
                              final XFile? photo = await picker.pickImage(
                                source: ImageSource.gallery,
                                imageQuality: 85,
                              );
                              if (photo == null) return null;

                              final bytes =
                                  await File(photo.path).readAsBytes();
                              final base64Str = base64Encode(bytes);
                              final ext =
                                  photo.path.toLowerCase().endsWith('.png')
                                      ? 'png'
                                      : 'jpeg';
                              return 'data:image/$ext;base64,$base64Str';
                            },
                          );
                        },
                        onLoadStart: (controller, url) {
                          if (mounted) {
                            setState(() {
                              _isPageLoading = true;
                            });
                          }
                        },
                        onLoadStop: (controller, url) async {
                          if (url != null) {
                            final urlString = url.toString();
                            if (urlString.contains('/safety/observations') &&
                                !urlString.contains('mobile-login')) {
                              _webController.finalUrl.value = urlString;
                            }
                          }
                          await controller.evaluateJavascript(source: '''
                    (function() {
                      // Intercept camera capture file inputs
                      function interceptCameraInputs() {
                        var inputs = document.querySelectorAll('input[type="file"][capture], input[type="file"][accept*="image"][capture]');
                        inputs.forEach(function(input) {
                          if (input._cameraIntercepted) return;
                          input._cameraIntercepted = true;
                          input.addEventListener('click', function(e) {
                            e.preventDefault();
                            e.stopImmediatePropagation();
                            window.flutter_inappwebview.callHandler('openCamera').then(function(dataUrl) {
                              if (!dataUrl) return;
                              // Convert base64 to File and assign to input
                              var arr = dataUrl.split(','), mime = arr[0].match(/:(.*?);/)[1];
                              var bstr = atob(arr[1]), n = bstr.length, u8arr = new Uint8Array(n);
                              while(n--){ u8arr[n] = bstr.charCodeAt(n); }
                              var file = new File([u8arr], 'camera_photo.jpg', {type: mime});
                              var dt = new DataTransfer();
                              dt.items.add(file);
                              input.files = dt.files;
                              input.dispatchEvent(new Event('change', {bubbles: true}));
                            });
                          }, true);
                        });
                      }
                      interceptCameraInputs();
                      var observer = new MutationObserver(interceptCameraInputs);
                      observer.observe(document.body, { childList: true, subtree: true });
                    })();
                  ''');
                          // Intercept image clicks so they open in native modal with cancel/close button
                          await controller.evaluateJavascript(source: '''
                    (function() {
                      function interceptImageClicks() {
                        var elements = document.querySelectorAll('img, a[href*=".jpg"], a[href*=".jpeg"], a[href*=".png"], a[href*=".webp"], a[href*=".gif"], a[href*=".svg"]');
                        elements.forEach(function(el) {
                          if (el._imageIntercepted) return;
                          el._imageIntercepted = true;
                          el.addEventListener('click', function(e) {
                            var href = el.tagName === 'A' ? el.getAttribute('href') : (el.src || el.getAttribute('src'));
                            if (!href) return;
                            if (/\\.(jpg|jpeg|png|gif|webp|bmp|svg|heic)(\\?.*)?/i.test(href) || href.startsWith('data:image') || href.startsWith('blob:')) {
                              e.preventDefault();
                              e.stopPropagation();
                              e.stopImmediatePropagation();
                              window.flutter_inappwebview.callHandler('openImageViewer', href);
                            }
                          }, true);
                        });
                      }
                      interceptImageClicks();
                      var observer = new MutationObserver(interceptImageClicks);
                      observer.observe(document.body, { childList: true, subtree: true });
                    })();
                  ''');
                          await controller.evaluateJavascript(source: '''
                    (function() {
                      var hideNavAndSpace = function() {
                        var headers = document.querySelectorAll('header, nav');
                        headers.forEach(function(el) {
                          el.style.setProperty('display', 'none', 'important');
                        });
                        var homeLink = document.querySelector('a[href="/config"], a[href="/safety/permit"], a[href="/safety/observations"]');
                        if (homeLink) {
                          var current = homeLink;
                          while (current && current.parentElement && current.parentElement !== document.body) {
                            var parent = current.parentElement;
                            if (parent.tagName === 'HEADER' || parent.tagName === 'NAV') {
                              parent.style.setProperty('display', 'none', 'important');
                              break;
                            }
                            if (parent.querySelector('a[href="/config"]') && (parent.querySelector('a[href="/safety/permit"]') || parent.querySelector('a[href="/safety/observations"]'))) {
                              parent.style.setProperty('display', 'none', 'important');
                              break;
                            }
                            current = parent;
                          }
                        }
                        
                        var selectors = [
                          '#root > div',
                          '#root > div > div',
                          '#root > div > main',
                          'main',
                          'header + div',
                          'nav + div',
                          'header + main',
                          'nav + main'
                        ];
                        var elements = document.querySelectorAll(selectors.join(', '));
                        elements.forEach(function(el) {
                          var style = window.getComputedStyle(el);
                          if (parseInt(style.paddingTop) > 40) {
                            el.style.setProperty('padding-top', '0', 'important');
                          }
                          if (parseInt(style.marginTop) > 40) {
                            el.style.setProperty('margin-top', '0', 'important');
                          }
                        });
                      };
                      hideNavAndSpace();
                      var observer = new MutationObserver(hideNavAndSpace);
                      observer.observe(document.body, { childList: true, subtree: true });

                      var meta = document.querySelector('meta[name="viewport"]');
                      if (!meta) {
                        meta = document.createElement('meta');
                        meta.name = 'viewport';
                        document.getElementsByTagName('head')[0].appendChild(meta);
                      }
                      meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
                    })();
                  ''');
                          if (mounted) {
                            setState(() {
                              _isPageLoading = false;
                            });
                          }
                        },
                        onReceivedError: (controller, request, error) {
                          if (mounted) {
                            setState(() {
                              _isPageLoading = false;
                            });
                          }
                        },
                        onPermissionRequest:
                            (controller, permissionRequest) async {
                          List<PermissionResourceType> resources = [];
                          for (var resource in permissionRequest.resources) {
                            if (resource == PermissionResourceType.CAMERA) {
                              var status = await Permission.camera.request();
                              if (status.isGranted) {
                                resources.add(resource);
                              }
                            } else if (resource ==
                                PermissionResourceType.MICROPHONE) {
                              var status =
                                  await Permission.microphone.request();
                              if (status.isGranted) {
                                resources.add(resource);
                              }
                            } else {
                              resources.add(resource);
                            }
                          }
                          return PermissionResponse(
                            resources: resources,
                            action: resources.isNotEmpty
                                ? PermissionResponseAction.GRANT
                                : PermissionResponseAction.DENY,
                          );
                        },
                        onDownloadStartRequest:
                            (controller, downloadStartRequest) async {
                          await WebviewHelper.handleWebviewDownload(
                              context, downloadStartRequest,
                              controller: controller);
                        },
                      ),
                    ),
                    if (_isPageLoading)
                      const Center(
                        child: CircularProgressIndicator(),
                      ),
                  ],
                );
              }),
      ),
    );
  }

  Widget _buildNativeList() {
    return Obx(() {
      if (_webController.isListLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (_webController.observations.isEmpty) {
        return const Center(child: TText("No safety observations found."));
      }

      return RefreshIndicator(
        onRefresh: () async {
          await _webController.fetchObservations();
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: _webController.observations.length,
          itemBuilder: (context, index) {
            final obs = _webController.observations[index];
            final title = obs['unsafe_act_condition_category'] ?? "Unknown";
            final desc = obs['unsafe_act_condition_description'] ?? "";
            final location = obs['location_combined'] ?? "";
            final risk = obs['risk'] ?? "";
            final status = obs['status'] ?? "";
            final dateStr = obs['created_at'] ?? "";

            DateTime? date;
            if (dateStr.isNotEmpty) {
              date = DateTime.tryParse(dateStr);
            }
            final dateDisplay = date != null
                ? "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}"
                : "";

            Color statusColor = Colors.grey;
            if (status == 'PENDING_MAKER' || status == 'PENDING_CHECKER') {
              statusColor = Colors.orange;
            } else if (status == 'APPROVED') {
              statusColor = Colors.green;
            } else if (status == 'REJECTED') {
              statusColor = Colors.red;
            }

            return GestureDetector(
              onTap: () {
                Get.to(() => const MakerViewObservation(),
                    arguments: {'observation': obs});
              },
              child: Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: statusColor.withValues(alpha: 0.3)),
                            ),
                            child: TText(
                              status.replaceAll('_', ' '),
                              style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          TText(
                            dateDisplay,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TText(
                        "$title - $risk",
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                      ),
                      const SizedBox(height: 6),
                      TText(
                        desc,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: TText(
                              location,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }
}
