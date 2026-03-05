import 'package:flutter/material.dart';

import '../../theme/aero_colors.dart';

class GlossyButton extends StatelessWidget {
  const GlossyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = _GlossyButtonBody(
      label: label,
      onPressed: onPressed,
      icon: icon,
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class _GlossyButtonBody extends StatefulWidget {
  const _GlossyButtonBody({
    required this.label,
    required this.onPressed,
    required this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  State<_GlossyButtonBody> createState() => _GlossyButtonBodyState();
}

class _GlossyButtonBodyState extends State<_GlossyButtonBody> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (widget.onPressed == null || _pressed == value) {
      return;
    }
    setState(() {
      _pressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;
    final double scale = !enabled
        ? 1
        : _pressed
            ? 0.985
            : _hovered
                ? 1.01
                : 1;

    return AnimatedScale(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      scale: scale,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        opacity: enabled ? 1 : 0.5,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AeroColors.primary.withValues(
                  alpha: _pressed ? 0.22 : 0.35,
                ),
                blurRadius: _pressed ? 10 : 18,
                offset: Offset(0, _pressed ? 4 : 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0xFF7BD8FF),
                    AeroColors.primary,
                    AeroColors.primaryDark,
                  ],
                ),
              ),
              child: InkWell(
                onTap: widget.onPressed,
                onTapDown: (_) => _setPressed(true),
                onTapUp: (_) => _setPressed(false),
                onTapCancel: () => _setPressed(false),
                onHover: (bool value) {
                  if (_hovered == value || !enabled) {
                    return;
                  }
                  setState(() {
                    _hovered = value;
                  });
                },
                borderRadius: BorderRadius.circular(22),
                splashColor: Colors.white.withValues(alpha: 0.16),
                highlightColor: Colors.white.withValues(alpha: 0.08),
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      left: 10,
                      right: 10,
                      top: 6,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: _pressed ? 0.18 : 0.28,
                        child: Container(
                          height: 14,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: Colors.white.withValues(alpha: 1),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: AnimatedSlide(
                        duration: const Duration(milliseconds: 140),
                        curve: Curves.easeOutCubic,
                        offset: _pressed ? const Offset(0, 0.02) : Offset.zero,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (widget.icon != null) ...<Widget>[
                              Icon(widget.icon, color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              widget.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
