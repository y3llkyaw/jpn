import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_kanjivg/flutter_kanjivg.dart';

class KenjiAnimationWidget extends StatefulWidget {
  const KenjiAnimationWidget({super.key, required this.svg, this.size = 120});
  final String svg;
  final double size;
  @override
  State<KenjiAnimationWidget> createState() => _KenjiAnimationWidgetState();
}

class _KenjiAnimationWidgetState extends State<KenjiAnimationWidget>
    with TickerProviderStateMixin {
  KanjiController? controller;
  final parser = KanjiParser();
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    try {
      if (widget.svg.isEmpty) {
        setState(() {
          hasError = true;
        });
        return;
      }

      final kvg = parser.parse(widget.svg);
      log(
        'Parsed KVG data: character="${kvg.character}", strokes=${kvg.strokes}',
      );

      setState(() {
        hasError = false;
        controller =
            KanjiController(duration: const Duration(seconds: 2), vsync: this)
              ..load(kvg)
              ..forward();
      });
    } catch (e) {
      log(e.toString());
      setState(() {
        hasError = true;
      });
    }
  }

  void replay() {
    controller?.reset();
    controller?.forward(from: 0.0);
  }

  @override
  void didUpdateWidget(covariant KenjiAnimationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.svg != oldWidget.svg) {
      controller?.dispose();
      controller = null;
      _initializeController();
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (hasError || controller == null) {
      final cs = Theme.of(context).colorScheme;
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'Unable to load kanji animation',
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        ),
      );
    }

    return Container(
      width: widget.size,
      height: widget.size,
      margin: const EdgeInsets.only(bottom: 16),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.maxWidth < constraints.maxHeight
                  ? constraints.maxWidth
                  : constraints.maxHeight;
              return KanjiCanvas(
                controller: controller!,
                size: size,
                thickness: 3,
                color: Theme.of(context).colorScheme.onSurface,
                hintColor: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.2),
              );
            },
          ),
          Positioned(
            left: 80,
            child: IconButton(
              icon: const Icon(Icons.replay_rounded),
              onPressed: () => replay(),
              tooltip: 'Replay Animation',
            ),
          ),
        ],
      ),
    );
  }
}
