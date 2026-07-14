// lib/core/widgets/image_viewer_screen.dart
//
// Full-screen image viewer with:
//   • Blurred dark backdrop (BackdropFilter)
//   • PageView for multiple images
//   • InteractiveViewer pinch-to-zoom
//   • Double-tap animated zoom (Matrix4Tween)
//   • Vertical swipe-to-dismiss with drag-opacity feedback
//   • Tap anywhere to hide/show top AppBar + dot indicators
//   • AnimatedPositioned top bar and bottom dot indicators
//   • Hero tag support for shared-element transition from thumbnails
//   • Image loading spinner + broken-image fallback

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_sizes.dart';

// ─────────────────────────────────────────────────────────────────────────────

class ImageViewerScreen extends StatefulWidget {
  const ImageViewerScreen({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
    this.heroTag,
    this.title,
  });

  final List<String> imageUrls;
  final int          initialIndex;

  /// Tag must match the [Hero] tag on the tapped thumbnail.
  final String? heroTag;

  /// Optional caption shown in the top bar.
  final String? title;

  // ── Convenience navigator ─────────────────────────────────────────────────

  static Future<void> show(
    BuildContext context, {
    required List<String> imageUrls,
    int     initialIndex = 0,
    String? heroTag,
    String? title,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque:                       false,
        barrierColor:                 Colors.transparent,
        transitionDuration:           const Duration(milliseconds: 320),
        reverseTransitionDuration:    const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => ImageViewerScreen(
          imageUrls:    imageUrls,
          initialIndex: initialIndex,
          heroTag:      heroTag,
          title:        title,
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

// ─────────────────────────────────────────────────────────────────────────────

class _ImageViewerScreenState extends State<ImageViewerScreen>
    with TickerProviderStateMixin {
  late final PageController          _pageCtrl;
  late int                           _currentIndex;

  // Swipe-to-dismiss
  double _dragOffset  = 0.0;
  double _dragOpacity = 1.0;

  // AppBar visibility toggle
  bool _showUi = true;

  // Double-tap zoom
  late final AnimationController       _zoomCtrl;
  late final Animation<Matrix4>        _zoomAnim;
  final      TransformationController  _transformCtrl = TransformationController();
  bool _isZoomed = false;

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageCtrl     = PageController(initialPage: widget.initialIndex);

    _zoomCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 280),
    );
    _zoomAnim = Matrix4Tween(
      begin: Matrix4.identity(),
      end:   Matrix4.identity()..scale(2.5),
    ).animate(CurvedAnimation(parent: _zoomCtrl, curve: Curves.easeOutCubic));

    // Keep InteractiveViewer in sync with the zoom animation.
    _zoomAnim.addListener(() {
      _transformCtrl.value = _zoomAnim.value;
    });

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _zoomCtrl.dispose();
    _transformCtrl.dispose();
    // Restore system UI on exit.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  // ── Gesture handlers ──────────────────────────────────────────────────────

  void _toggleUi() => setState(() => _showUi = !_showUi);

  void _onDoubleTap(TapDownDetails _) {
    if (_isZoomed) {
      _zoomCtrl.reverse();
    } else {
      _zoomCtrl.forward();
    }
    setState(() => _isZoomed = !_isZoomed);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (_isZoomed) return;
    setState(() {
      _dragOffset  += details.delta.dy;
      _dragOpacity  = (1.0 - (_dragOffset.abs() / 300)).clamp(0.0, 1.0);
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (_dragOffset.abs() > 100 || velocity.abs() > 800) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _dragOffset  = 0;
        _dragOpacity = 1.0;
      });
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap:                   _toggleUi,
        onDoubleTapDown:         _onDoubleTap,
        onVerticalDragUpdate:    _onVerticalDragUpdate,
        onVerticalDragEnd:       _onVerticalDragEnd,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity:  _dragOpacity,
          child: Transform.translate(
            offset: Offset(0, _dragOffset),
            child: Stack(
              children: [
                // ── Blurred dark background ────────────────────────────────
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      color: Colors.black.withOpacity(0.88),
                    ),
                  ),
                ),

                // ── PageView ───────────────────────────────────────────────
                PageView.builder(
                  controller: _pageCtrl,
                  physics:    _isZoomed
                      ? const NeverScrollableScrollPhysics()
                      : const BouncingScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                      // Reset zoom when swiping to next image.
                      _isZoomed = false;
                      _transformCtrl.value = Matrix4.identity();
                    });
                  },
                  itemCount:   widget.imageUrls.length,
                  itemBuilder: (_, index) => _buildPage(index),
                ),

                // ── Top bar ────────────────────────────────────────────────
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  curve:    Curves.easeOutCubic,
                  top:      _showUi ? 0 : -120,
                  left:     0,
                  right:    0,
                  child:    _buildTopBar(context),
                ),

                // ── Dot indicators (multi-image only) ──────────────────────
                if (widget.imageUrls.length > 1)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 200),
                    curve:    Curves.easeOutCubic,
                    bottom:   _showUi ? 40 : -60,
                    left:     0,
                    right:    0,
                    child:    _buildDotIndicators(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Page item ─────────────────────────────────────────────────────────────

  Widget _buildPage(int index) {
    final url     = widget.imageUrls[index];
    final isFirst = index == widget.initialIndex;

    Widget image = InteractiveViewer(
      transformationController: _transformCtrl,
      minScale: 0.8,
      maxScale: 5.0,
      child: Image.network(
        url,
        fit: BoxFit.contain,
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: progress.expectedTotalBytes != null
                  ? progress.cumulativeBytesLoaded /
                      progress.expectedTotalBytes!
                  : null,
              color:       Colors.white,
              strokeWidth: 2,
            ),
          );
        },
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(
            Icons.broken_image_rounded,
            color: Colors.white38,
            size:  64,
          ),
        ),
      ),
    );

    if (isFirst && widget.heroTag != null) {
      image = Hero(tag: widget.heroTag!, child: image);
    }

    return Center(child: image);
  }

  // ── Top bar ───────────────────────────────────────────────────────────────

  Widget _buildTopBar(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: EdgeInsets.only(
            top:    MediaQuery.of(context).padding.top + 8,
            bottom: 12,
            left:   8,
            right:  16,
          ),
          color: Colors.black.withOpacity(0.35),
          child: Row(
            children: [
              // Back button
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size:  20,
                ),
              ),

              // Title / counter
              Expanded(
                child: Text(
                  widget.title ??
                      (widget.imageUrls.length > 1
                          ? '${_currentIndex + 1} / ${widget.imageUrls.length}'
                          : ''),
                  style: const TextStyle(
                    color:      Colors.white,
                    fontSize:   16,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // Trailing spacer / counter
              SizedBox(
                width: 48,
                child: widget.imageUrls.length > 1
                    ? Text(
                        '${_currentIndex + 1}/${widget.imageUrls.length}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color:    Colors.white.withOpacity(0.7),
                          fontSize: 13,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Dot indicators ────────────────────────────────────────────────────────

  Widget _buildDotIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.imageUrls.length, (i) {
        final isActive = i == _currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin:   const EdgeInsets.symmetric(horizontal: 3),
          width:    isActive ? 20 : 6,
          height:   6,
          decoration: BoxDecoration(
            color: isActive
                ? Colors.white
                : Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          ),
        );
      }),
    );
  }
}