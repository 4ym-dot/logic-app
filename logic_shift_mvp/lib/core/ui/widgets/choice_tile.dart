import 'package:flutter/material.dart';

import '../../theme/aero_colors.dart';

class ChoiceTile extends StatefulWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<ChoiceTile> createState() => _ChoiceTileState();
}

class _ChoiceTileState extends State<ChoiceTile> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }
    setState(() {
      _pressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool emphasized = widget.isSelected || _hovered || _pressed;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onHover: (bool value) {
          if (_hovered == value) {
            return;
          }
          setState(() {
            _hovered = value;
          });
        },
        child: AnimatedScale(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          scale: _pressed ? 0.992 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.isSelected
                    ? AeroColors.primary.withValues(alpha: 0.8)
                    : Colors.white.withValues(alpha: emphasized ? 0.82 : 0.7),
                width: widget.isSelected ? 1.6 : 1,
              ),
              color: Colors.white.withValues(
                alpha: widget.isSelected
                    ? 0.86
                    : emphasized
                        ? 0.72
                        : 0.64,
              ),
              boxShadow: emphasized
                  ? <BoxShadow>[
                      BoxShadow(
                        color: AeroColors.primary.withValues(
                          alpha: widget.isSelected ? 0.2 : 0.12,
                        ),
                        blurRadius: widget.isSelected ? 16 : 12,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              offset: _pressed ? const Offset(0, 0.01) : Offset.zero,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: widget.isSelected
                            ? const <Color>[
                                Color(0xFF8BE7FF),
                                AeroColors.primary,
                              ]
                            : <Color>[
                                Colors.white,
                                emphasized ? const Color(0xFFE6FBFF) : Colors.white70,
                              ],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      String.fromCharCode(65 + widget.index),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: widget.isSelected ? Colors.white : AeroColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        color: AeroColors.ink,
                        fontWeight: widget.isSelected
                            ? FontWeight.w700
                            : emphasized
                                ? FontWeight.w700
                                : FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
