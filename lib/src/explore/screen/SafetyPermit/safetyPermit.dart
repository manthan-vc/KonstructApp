// Dart imports:
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/constant/webview_helper.dart';
import '../../../../widget/custom_text_t.dart';
import 'safety_permit_controller.dart';

class SafetyPermit extends StatefulWidget {
  const SafetyPermit({super.key});

  @override
  State<SafetyPermit> createState() => _SafetyPermitState();
}

class _SafetyPermitState extends State<SafetyPermit> {
  late final SafetyPermitController _controller;
  InAppWebViewController? _webViewController;
  bool _isPageLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(SafetyPermitController());
    _requestLocationPermission();

    ever(_controller.finalUrl, (String url) async {
      if (url.isNotEmpty && _webViewController != null) {
        final currentUrl = await _webViewController!.getUrl();
        if (currentUrl == null ||
            currentUrl.toString().isEmpty ||
            currentUrl.toString() == 'about:blank') {
          _webViewController!.loadUrl(
            urlRequest: URLRequest(url: WebUri(url)),
          );
        }
      }
    });
  }

  Future<void> _requestLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
    } catch (e) {
      debugPrint("Error requesting location permission: $e");
    }
  }

  bool _isImageUrl(String? urlString) {
    if (urlString == null || urlString.isEmpty) return false;
    final uri = Uri.tryParse(urlString);
    final path = uri?.path.toLowerCase() ?? urlString.toLowerCase();

    const imageExtensions = [
      '.jpg',
      '.jpeg',
      '.png',
      '.gif',
      '.webp',
      '.bmp',
      '.svg',
      '.heic',
      '.heif',
    ];

    for (final ext in imageExtensions) {
      if (path.endsWith(ext) || urlString.toLowerCase().contains('$ext?')) {
        return true;
      }
    }

    if (urlString.startsWith('data:image/') || urlString.startsWith('blob:')) {
      return true;
    }

    return false;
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
                          tooltip: 'Close Image',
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
    if (_webViewController != null && await _webViewController!.canGoBack()) {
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
        backgroundColor: const Color(0xFF0D1117),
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
            'Safety Permit',
            style: TextStyle(
              color: Colors.white,
              fontFamily: "Inter",
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: Obx(() {
          if (_controller.isApiLoading.value) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (_controller.errorMessage.value.isNotEmpty) {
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
                      _controller.errorMessage.value,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        _controller.fetchMobileLoginUrl();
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
                  initialUrlRequest: _controller.finalUrl.value.isNotEmpty
                      ? URLRequest(url: WebUri(_controller.finalUrl.value))
                      : null,
                  initialUserScripts: UnmodifiableListView([
                    UserScript(
                      source: '''
                        (function() {
                          if (window._flutterLocationPolyfilled) return;
                          window._flutterLocationPolyfilled = true;

                          if (!navigator.geolocation) {
                            navigator.geolocation = {};
                          }

                          var originalGetCurrentPosition = navigator.geolocation.getCurrentPosition 
                              ? navigator.geolocation.getCurrentPosition.bind(navigator.geolocation) 
                              : null;

                          navigator.geolocation.getCurrentPosition = function(successCallback, errorCallback, options) {
                            if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
                              window.flutter_inappwebview.callHandler('getNativeLocation').then(function(res) {
                                if (res && res.success) {
                                  var position = {
                                    coords: {
                                      latitude: res.latitude,
                                      longitude: res.longitude,
                                      accuracy: res.accuracy || 10,
                                      altitude: res.altitude || null,
                                      altitudeAccuracy: null,
                                      heading: res.heading || null,
                                      speed: res.speed || null
                                    },
                                    timestamp: res.timestamp || Date.now()
                                  };
                                  if (typeof successCallback === 'function') {
                                    successCallback(position);
                                  }
                                } else if (originalGetCurrentPosition) {
                                  originalGetCurrentPosition(successCallback, errorCallback, options);
                                } else if (typeof errorCallback === 'function') {
                                  errorCallback({ code: 1, message: 'Location unavailable' });
                                }
                              }).catch(function(err) {
                                if (originalGetCurrentPosition) {
                                  originalGetCurrentPosition(successCallback, errorCallback, options);
                                } else if (typeof errorCallback === 'function') {
                                  errorCallback({ code: 2, message: err ? err.toString() : 'Location error' });
                                }
                              });
                            } else if (originalGetCurrentPosition) {
                              originalGetCurrentPosition(successCallback, errorCallback, options);
                            }
                          };

                          var originalWatchPosition = navigator.geolocation.watchPosition 
                              ? navigator.geolocation.watchPosition.bind(navigator.geolocation) 
                              : null;

                          navigator.geolocation.watchPosition = function(successCallback, errorCallback, options) {
                            navigator.geolocation.getCurrentPosition(successCallback, errorCallback, options);
                            if (originalWatchPosition) {
                              return originalWatchPosition(successCallback, errorCallback, options);
                            }
                            return 1;
                          };
                        })();
                      ''',
                      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
                    ),
                  ]),
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    geolocationEnabled: true,
                    useOnDownloadStart: true,
                    allowFileAccess: true,
                    allowContentAccess: true,
                    allowFileAccessFromFileURLs: true,
                    allowUniversalAccessFromFileURLs: true,
                    domStorageEnabled: true,
                    databaseEnabled: true,
                    supportZoom: true,
                    builtInZoomControls: true,
                    displayZoomControls: false,
                    javaScriptCanOpenWindowsAutomatically: true,
                    supportMultipleWindows: false,
                  ),
                  onGeolocationPermissionsShowPrompt:
                      (controller, origin) async {
                    LocationPermission permission =
                        await Geolocator.checkPermission();
                    if (permission == LocationPermission.denied) {
                      permission = await Geolocator.requestPermission();
                    }
                    final isGranted = permission == LocationPermission.always ||
                        permission == LocationPermission.whileInUse;
                    return GeolocationPermissionShowPromptResponse(
                      origin: origin,
                      allow: isGranted,
                      retain: true,
                    );
                  },
                  shouldOverrideUrlLoading:
                      (controller, navigationAction) async {
                    final uri = navigationAction.request.url;
                    if (uri != null && _isImageUrl(uri.toString())) {
                      _openImageViewer(uri.toString());
                      return NavigationActionPolicy.CANCEL;
                    }
                    return NavigationActionPolicy.ALLOW;
                  },
                  onWebViewCreated: (controller) {
                    _webViewController = controller;

                    // Register handler: JS calls this when native location is needed
                    controller.addJavaScriptHandler(
                      handlerName: 'getNativeLocation',
                      callback: (args) async {
                        try {
                          LocationPermission permission =
                              await Geolocator.checkPermission();
                          if (permission == LocationPermission.denied) {
                            permission = await Geolocator.requestPermission();
                          }
                          if (permission == LocationPermission.always ||
                              permission == LocationPermission.whileInUse) {
                            Position? pos;
                            try {
                              pos = await Geolocator.getCurrentPosition(
                                locationSettings: const LocationSettings(
                                  accuracy: LocationAccuracy.high,
                                  timeLimit: Duration(seconds: 10),
                                ),
                              );
                            } catch (_) {
                              pos = await Geolocator.getLastKnownPosition();
                            }

                            if (pos != null) {
                              return {
                                'success': true,
                                'latitude': pos.latitude,
                                'longitude': pos.longitude,
                                'accuracy': pos.accuracy,
                                'altitude': pos.altitude,
                                'heading': pos.heading,
                                'speed': pos.speed,
                                'timestamp':
                                    pos.timestamp.millisecondsSinceEpoch,
                              };
                            }
                          }
                        } catch (e) {
                          debugPrint(
                              "Error fetching native location for webview: $e");
                        }
                        return {'success': false};
                      },
                    );

                    // Intercept image viewer handler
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
                        final cameraStatus = await Permission.camera.request();
                        if (!cameraStatus.isGranted) return null;

                        final picker = ImagePicker();
                        final XFile? photo = await picker.pickImage(
                          source: ImageSource.camera,
                          imageQuality: 85,
                        );
                        if (photo == null) return null;

                        final bytes = await File(photo.path).readAsBytes();
                        final base64Str = base64Encode(bytes);
                        final ext = photo.path.toLowerCase().endsWith('.png')
                            ? 'png'
                            : 'jpeg';
                        return 'data:image/$ext;base64,$base64Str';
                      },
                    );

                    // Register handler: JS calls this when gallery photo is needed
                    controller.addJavaScriptHandler(
                      handlerName: 'openGallery',
                      callback: (args) async {
                        final picker = ImagePicker();
                        final XFile? photo = await picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 85,
                        );
                        if (photo == null) return null;

                        final bytes = await File(photo.path).readAsBytes();
                        final base64Str = base64Encode(bytes);
                        final ext = photo.path.toLowerCase().endsWith('.png')
                            ? 'png'
                            : 'jpeg';
                        return 'data:image/$ext;base64,$base64Str';
                      },
                    );
                  },
                  onLoadStart: (controller, url) async {
                    if (mounted) {
                      setState(() {
                        _isPageLoading = true;
                      });
                    }

                    // Inject JS Geolocation Bridge early
                    await controller.evaluateJavascript(source: '''
                      (function() {
                        if (window._flutterLocationPolyfilled) return;
                        window._flutterLocationPolyfilled = true;

                        if (!navigator.geolocation) {
                          navigator.geolocation = {};
                        }

                        var originalGetCurrentPosition = navigator.geolocation.getCurrentPosition 
                            ? navigator.geolocation.getCurrentPosition.bind(navigator.geolocation) 
                            : null;

                        navigator.geolocation.getCurrentPosition = function(successCallback, errorCallback, options) {
                          if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
                            window.flutter_inappwebview.callHandler('getNativeLocation').then(function(res) {
                              if (res && res.success) {
                                var position = {
                                  coords: {
                                    latitude: res.latitude,
                                    longitude: res.longitude,
                                    accuracy: res.accuracy || 10,
                                    altitude: res.altitude || null,
                                    altitudeAccuracy: null,
                                    heading: res.heading || null,
                                    speed: res.speed || null
                                  },
                                  timestamp: res.timestamp || Date.now()
                                };
                                if (typeof successCallback === 'function') {
                                  successCallback(position);
                                }
                              } else if (originalGetCurrentPosition) {
                                originalGetCurrentPosition(successCallback, errorCallback, options);
                              } else if (typeof errorCallback === 'function') {
                                errorCallback({ code: 1, message: 'Location unavailable' });
                              }
                            }).catch(function(err) {
                              if (originalGetCurrentPosition) {
                                originalGetCurrentPosition(successCallback, errorCallback, options);
                              } else if (typeof errorCallback === 'function') {
                                errorCallback({ code: 2, message: err ? err.toString() : 'Location error' });
                              }
                            });
                          } else if (originalGetCurrentPosition) {
                            originalGetCurrentPosition(successCallback, errorCallback, options);
                          }
                        };

                        var originalWatchPosition = navigator.geolocation.watchPosition 
                            ? navigator.geolocation.watchPosition.bind(navigator.geolocation) 
                            : null;

                        navigator.geolocation.watchPosition = function(successCallback, errorCallback, options) {
                          navigator.geolocation.getCurrentPosition(successCallback, errorCallback, options);
                          if (originalWatchPosition) {
                            return originalWatchPosition(successCallback, errorCallback, options);
                          }
                          return 1;
                        };
                      })();
                    ''');
                  },
                  onLoadStop: (controller, url) async {
                    // Intercept camera inputs
                    await controller.evaluateJavascript(source: '''
                      (function() {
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

                    // Intercept image clicks so they open in native modal without unloading the page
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

                    // Hide web navigation header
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
                  onPermissionRequest: (controller, permissionRequest) async {
                    List<PermissionResourceType> resources = [];
                    for (var resource in permissionRequest.resources) {
                      if (resource == PermissionResourceType.CAMERA) {
                        var status = await Permission.camera.request();
                        if (status.isGranted) {
                          resources.add(resource);
                        }
                      } else if (resource ==
                          PermissionResourceType.MICROPHONE) {
                        var status = await Permission.microphone.request();
                        if (status.isGranted) {
                          resources.add(resource);
                        }
                      } else if (resource ==
                          PermissionResourceType.GEOLOCATION) {
                        LocationPermission permission =
                            await Geolocator.checkPermission();
                        if (permission == LocationPermission.denied) {
                          permission = await Geolocator.requestPermission();
                        }
                        if (permission == LocationPermission.always ||
                            permission == LocationPermission.whileInUse) {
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
}
