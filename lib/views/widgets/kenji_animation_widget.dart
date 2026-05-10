import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_kanjivg/flutter_kanjivg.dart';

class KenjiAnimationWidget extends StatefulWidget {
  const KenjiAnimationWidget({super.key, required this.svg});
  final String svg;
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
      return Container(
        height: 300,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'Unable to load kanji animation',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      height: 300,
      margin: const EdgeInsets.only(bottom: 16),
      child: KanjiCanvas(controller: controller!, size: 260, thickness: 6),
    );
  }
}
