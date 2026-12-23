import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/phosphor_icons.dart';

/// One line of a tile's preview: a tab of the section and what is inside it.
class SectionPreviewItem {
  final String label;
  final String details;
  final VoidCallback onTap;
  const SectionPreviewItem({required this.label, required this.details, required this.onTap});
}

/// Shows what is inside a front-page tile before it is opened.
/// - Desktop: moving the mouse over the tile shows the list next to it; a click opens the tile.
/// - Mobile: the first tap shows the list; tapping the tile again opens it.
/// Each line of the list opens that tab directly.
class SectionPreviewTile extends StatefulWidget {
  final String title;
  final Color color;
  final String hint;
  final List<SectionPreviewItem> items;
  final VoidCallback onOpen;

  /// Builds the tile; the tap it gets decides between "show the list" and "open".
  final Widget Function(VoidCallback onTap) builder;

  const SectionPreviewTile({
    super.key,
    required this.title,
    required this.color,
    required this.hint,
    required this.items,
    required this.onOpen,
    required this.builder,
  });

  @override
  State<SectionPreviewTile> createState() => _SectionPreviewTileState();
}

class _SectionPreviewTileState extends State<SectionPreviewTile> {
  final _link = LayerLink();
  final _portal = OverlayPortalController();
  final _tileKey = GlobalKey();
  Timer? _showTimer;
  Timer? _hideTimer;
  bool _mouseOnTile = false;
  bool _mouseOnPanel = false;
  bool _alignRight = false;
  bool _above = false;

  static const double _panelWidth = 340;

  @override
  void dispose() {
    _showTimer?.cancel();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _show() {
    _showTimer?.cancel();
    _hideTimer?.cancel();
    if (_portal.isShowing) return;
    // Open to the left when the tile is near the right edge, and above when it is near the bottom.
    final box = _tileKey.currentContext?.findRenderObject() as RenderBox?;
    final screen = MediaQuery.sizeOf(context);
    if (box != null && box.hasSize) {
      final topLeft = box.localToGlobal(Offset.zero);
      final estimatedHeight = 70.0 + widget.items.length * 58.0;
      _alignRight = topLeft.dx + _panelWidth > screen.width - 8;
      final roomBelow = screen.height - (topLeft.dy + box.size.height);
      _above = roomBelow < estimatedHeight && topLeft.dy > roomBelow;
    }
    setState(_portal.show);
  }

  void _hide() {
    _showTimer?.cancel();
    _hideTimer?.cancel();
    if (_portal.isShowing && mounted) setState(_portal.hide);
  }

  void _hideSoon() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 220), () {
      if (!_mouseOnTile && !_mouseOnPanel) _hide();
    });
  }

  void _onTileTap() {
    // A mouse over the tile has already seen the list: a click opens. A finger's first tap shows it.
    if (_portal.isShowing || _mouseOnTile) {
      _hide();
      widget.onOpen();
    } else {
      _show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      groupId: this,
      onTapOutside: (_) => _hide(),
      child: CompositedTransformTarget(
        link: _link,
        child: OverlayPortal(
          controller: _portal,
          overlayChildBuilder: _buildPanel,
          child: MouseRegion(
            onEnter: (e) {
              if (e.kind != PointerDeviceKind.mouse) return;
              _mouseOnTile = true;
              _hideTimer?.cancel();
              _showTimer?.cancel();
              _showTimer = Timer(const Duration(milliseconds: 150), _show);
            },
            onExit: (e) {
              if (e.kind != PointerDeviceKind.mouse) return;
              _mouseOnTile = false;
              _showTimer?.cancel();
              _hideSoon();
            },
            child: KeyedSubtree(key: _tileKey, child: widget.builder(_onTileTap)),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final width = _panelWidth > screenWidth - 24 ? screenWidth - 24 : _panelWidth;
    final c = widget.color;
    return Positioned(
      width: width,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: _above
            ? (_alignRight ? Alignment.topRight : Alignment.topLeft)
            : (_alignRight ? Alignment.bottomRight : Alignment.bottomLeft),
        followerAnchor: _above
            ? (_alignRight ? Alignment.bottomRight : Alignment.bottomLeft)
            : (_alignRight ? Alignment.topRight : Alignment.topLeft),
        offset: Offset(0, _above ? -6 : 6),
        child: TapRegion(
          groupId: this,
          child: MouseRegion(
            onEnter: (_) {
              _mouseOnPanel = true;
              _hideTimer?.cancel();
            },
            onExit: (_) {
              _mouseOnPanel = false;
              _hideSoon();
            },
            child: Material(
              key: ValueKey('section_preview_${widget.title}'),
              color: AppColors.surface,
              elevation: 12,
              shadowColor: Colors.black54,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 420),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.withValues(alpha: 0.55)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                        child: Text(widget.title,
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: c)),
                      ),
                      for (final item in widget.items)
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            _hide();
                            item.onTap();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(PhosphorIconsRegular.arrowRight, size: 14, color: c),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.label,
                                          style: const TextStyle(
                                              fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
                                      const SizedBox(height: 2),
                                      Text(item.details,
                                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                        child: Text(widget.hint,
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted, fontStyle: FontStyle.italic)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
