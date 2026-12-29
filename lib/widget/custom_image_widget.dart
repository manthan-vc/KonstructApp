// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';

// Project imports:
import 'package:konstruct/apiServices/api_services.dart';
import 'package:konstruct/constant/color_constant.dart';

class CustomImageWidget extends StatefulWidget {
  final String url;
  final double height;
  final double width;
  final double errorIconSize;
  final BoxFit? fit;

  const CustomImageWidget({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    required this.errorIconSize,
    this.fit,
  });

  @override
  State<CustomImageWidget> createState() => _CustomImageWidgetState();
}

class _CustomImageWidgetState extends State<CustomImageWidget> {
  String? _token;
  bool _isLoadingToken = true;
  late String _currentUrl;
  bool _hasTriedFallback = false;
  bool _useHeaders = true;

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.url;
    _fetchToken();
  }

  @override
  void didUpdateWidget(covariant CustomImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _currentUrl = widget.url;
      _hasTriedFallback = false;
      _useHeaders = true;
      _fetchToken();
    }
  }

  Future<void> _fetchToken() async {
    try {
      final token = await ApiServices.accessToken();
      if (mounted) {
        setState(() {
          _token = token;
          _isLoadingToken = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoadingToken = false;
        });
      }
    }
  }

  void _handleImageError(dynamic error) {
    debugPrint("CustomImageWidget ERROR loading '$_currentUrl': $error");

    if (!mounted) return;

    // Strategy 1: Try without Auth headers
    if (_useHeaders && _token != null && _token!.isNotEmpty) {
      setState(() {
        _useHeaders = false;
      });
      return;
    }

    // Strategy 2: Fallback between /checklists/media/ and /media/
    if (!_hasTriedFallback) {
      _hasTriedFallback = true;
      String alternateUrl = _currentUrl;
      if (_currentUrl.contains('/checklists/media/')) {
        alternateUrl = _currentUrl.replaceAll('/checklists/media/', '/media/');
      } else if (_currentUrl.contains('/media/')) {
        alternateUrl = _currentUrl.replaceAll('/media/', '/checklists/media/');
      }

      if (alternateUrl != _currentUrl) {
        debugPrint(
            "CustomImageWidget falling back from '$_currentUrl' to '$alternateUrl'");
        setState(() {
          _currentUrl = alternateUrl;
          _useHeaders = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingToken || widget.url.trim().isEmpty) {
      return Container(
        height: widget.height,
        width: widget.width,
        color: ColorConstant.grey,
        child: Center(
          child: CircularProgressIndicator(
            color: ColorConstant.primary,
            strokeWidth: 2,
          ),
        ),
      );
    }

    final headers = <String, String>{};
    if (_useHeaders && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return CachedNetworkImage(
      key: ValueKey("$_currentUrl-$_useHeaders"),
      imageUrl: _currentUrl,
      height: widget.height,
      width: widget.width,
      fit: widget.fit ?? BoxFit.cover,
      httpHeaders: headers,
      placeholder: (context, url) => Container(
        height: widget.height,
        width: widget.width,
        color: ColorConstant.grey,
        child: Center(
          child: CircularProgressIndicator(
            color: ColorConstant.primary,
            strokeWidth: 2,
          ),
        ),
      ),
      errorWidget: (context, url, error) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleImageError(error);
        });
        return Container(
          height: widget.height,
          width: widget.width,
          color: ColorConstant.grey,
          child: Center(
            child: Icon(
              Icons.broken_image,
              color: ColorConstant.primary,
              size: widget.errorIconSize,
            ),
          ),
        );
      },
    );
  }
}
