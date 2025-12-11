import 'package:flutter/material.dart';

// Custom Slider Switch Widget - Identic cu switch-ul de dark theme
class CustomSliderSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDark;
  final Color activeColor;

  const CustomSliderSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.isDark = true,
    required this.activeColor,
  });

  @override
  State<CustomSliderSwitch> createState() => _CustomSliderSwitchState();
}

class _CustomSliderSwitchState extends State<CustomSliderSwitch> {
  @override
  Widget build(BuildContext context) {
    // Use a local ValueNotifier to allow dragging the knob left/right
    return Builder(builder: (ctx) {
      final local = ValueNotifier<bool>(widget.value);
      return ValueListenableBuilder<bool>(
        valueListenable: local,
        builder: (context, isEnabled, _) {
          return GestureDetector(
            onTap: () {
              local.value = !isEnabled;
              widget.onChanged(local.value);
            },
            onPanUpdate: (details) {
              // small heuristic: drag right -> enabled, drag left -> disabled
              if (details.delta.dx > 0) {
                local.value = true;
              } else if (details.delta.dx < 0) {
                local.value = false;
              }
            },
            onPanEnd: (details) {
              widget.onChanged(local.value);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 62,
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: isEnabled 
                    ? (widget.isDark ? Colors.black87 : widget.activeColor.withOpacity(0.3))
                    : (widget.isDark ? Colors.grey[800] : Colors.grey[300]),
                boxShadow: [
                  BoxShadow(
                    color: isEnabled 
                        ? (widget.isDark ? Colors.black54 : Colors.grey.withOpacity(0.3))
                        : (widget.isDark ? Colors.black54 : Colors.grey.withOpacity(0.3)),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    alignment: isEnabled ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isEnabled 
                            ? widget.activeColor 
                            : (widget.isDark ? Colors.grey[600] : Colors.white),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isEnabled ? Icons.location_on : Icons.location_off,
                        size: 16,
                        color: isEnabled 
                            ? Colors.white 
                            : (widget.isDark ? Colors.grey[400] : Colors.grey[600]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}

