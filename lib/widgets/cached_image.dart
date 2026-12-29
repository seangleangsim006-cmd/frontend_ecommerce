import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:widget_flutter/core/constants/api_url.dart';

final CacheManager _imageCacheManager = CacheManager(
  Config(
    'widgetFlutterImages',
    stalePeriod: const Duration(days: 30),
    maxNrOfCacheObjects: 300,
    fileService: _ImageFileService(),
  ),
);

class _ImageFileService extends HttpFileService {
  _ImageFileService() {
    concurrentFetches = 1;
  }

  @override
  Future<FileServiceResponse> get(String url, {Map<String, String>? headers}) {
    return super.get(
      url,
      headers: {...?headers, HttpHeaders.connectionHeader: 'close'},
    );
  }
}

class CachedImage extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CachedImage(
    this.imageUrl, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<CachedImage> createState() => _CachedImageState();
}

class _CachedImageState extends State<CachedImage> {
  static const int _maxRetries = 3;
  int _retryCount = 0;
  Timer? _retryTimer;

  @override
  void didUpdateWidget(covariant CachedImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _retryTimer?.cancel();
      _retryCount = 0;
    }
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = ApiUrl.imageUrl(widget.imageUrl);
    if (imageUrl.isEmpty) {
      return _placeholder();
    }

    return CachedNetworkImage(
      key: ValueKey('$imageUrl-$_retryCount'),
      imageUrl: imageUrl,
      cacheKey: imageUrl,
      cacheManager: _imageCacheManager,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      placeholder: widget.placeholder != null
          ? (context, url) => widget.placeholder!
          : (context, url) => _placeholder(),
      errorWidget: (context, url, error) {
        if (_retryCount < _maxRetries) {
          _scheduleRetry();
          return _placeholder();
        }

        debugPrint('Image failed to load ($url): $error');
        return widget.errorWidget ?? _errorWidget();
      },
    );
  }

  void _scheduleRetry() {
    if (_retryTimer?.isActive ?? false) return;

    _retryTimer = Timer(Duration(milliseconds: 700 * (1 << _retryCount)), () {
      if (!mounted) return;
      setState(() => _retryCount++);
    });
  }

  Widget _placeholder() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey[300],
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _errorWidget() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey[300],
      child: const Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }
}
