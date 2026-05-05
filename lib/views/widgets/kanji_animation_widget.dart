import 'package:flutter/material.dart';
import 'package:flutter_kanjivg/flutter_kanjivg.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/services/tts_service.dart';
import 'package:nekogo/view_model/kenji_viewmodel.dart';
import 'package:provider/provider.dart';

/// Displays an animated kanji stroke-order drawing using KanjiVG data.
///
/// Usage:
/// ```dart
/// KanjiAnimationWidget(kanji: myKenjiObject, size: 160)
/// ```
class KanjiAnimationWidget extends StatefulWidget {
  const KanjiAnimationWidget({
    super.key,
    required this.kanji,
    this.size = 160,
    this.strokeColor,
    this.hintColor,
    this.thickness = 5,
    this.duration = const Duration(seconds: 4),
    this.autoPlay = true,
  });

  final Kenji kanji;
  final double size;
  final Color? strokeColor;
  final Color? hintColor;
  final double thickness;
  final Duration duration;
  final bool autoPlay;

  @override
  State<KanjiAnimationWidget> createState() => _KanjiAnimationWidgetState();
}

class _KanjiAnimationWidgetState extends State<KanjiAnimationWidget>
    with TickerProviderStateMixin {
  KanjiController? _controller;
  bool _loading = true;
  bool _notFound = false;
  final TtsService ttsService = TtsService();

  @override
  void initState() {
    super.initState();
    _loadKvg();
  }

  @override
  void didUpdateWidget(KanjiAnimationWidget old) {
    super.didUpdateWidget(old);
    if (old.kanji.kanji != widget.kanji.kanji) {
      _controller?.dispose();
      _controller = null;
      setState(() {
        _loading = true;
        _notFound = false;
      });
      _loadKvg();
    }
  }

  Future<void> _loadKvg() async {
    final viewModel = context.read<KenjiViewmodel>();

    // getKvgData() runs KanjiParser in a compute() isolate — no main-thread block
    final data = await viewModel.getKvgData(widget.kanji.kanji);

    if (!mounted) return;

    if (data == null) {
      setState(() {
        _loading = false;
        _notFound = true;
      });
      return;
    }

    final controller = KanjiController(vsync: this, duration: widget.duration)
      ..load(data);

    if (widget.autoPlay) controller.forward();

    setState(() {
      _controller = controller;
      _loading = false;
    });
  }

  void _replay() {
    _controller?.reset();
    _controller?.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.strokeColor ?? Theme.of(context).colorScheme.primary;
    final hint = widget.hintColor ?? color.withValues(alpha: 0.2);

    if (_loading) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_notFound) {
      // Fallback: plain text if kanji not in KanjiVG data
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: Center(
          child: Text(
            widget.kanji.kanji,
            style: TextStyle(
              fontSize: widget.size * 0.65,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KanjiCanvas(
          controller: _controller!,
          size: widget.size,
          thickness: widget.thickness,
          color: color,
          hintColor: hint,
        ),
        const SizedBox(height: 4),
        // On-yomi / Kun-yomi labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.kanji.onYomi.join('、'),
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            Text(
              widget.kanji.kunYomi,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        // Controls row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            ListenableBuilder(
              listenable: _controller!,
              builder: (context, _) {
                final isPlaying = _controller!.isAnimating;
                return IconButton(
                  tooltip: isPlaying ? 'Pause' : 'Play',
                  icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: _controller!.toggle,
                );
              },
            ),
            IconButton(
              tooltip: 'Replay',
              icon: const Icon(Icons.replay),
              onPressed: _replay,
            ),
            IconButton(
              tooltip: 'Pronounce',
              icon: const Icon(Icons.volume_up),
              onPressed: () {
                final readings = [
                  ...widget.kanji.onYomi,
                  widget.kanji.kunYomi,
                ].where((s) => s.isNotEmpty).join('、');
                ttsService.speak(readings);
              },
            ),
          ],
        ),
      ],
    );
  }
}
