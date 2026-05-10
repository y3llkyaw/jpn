import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:nekogo/view_model/kanji_viewmodel.dart';
import 'package:nekogo/views/widgets/kenji_animation_widget.dart';
import 'package:provider/provider.dart';

class KenjiView extends StatelessWidget {
  const KenjiView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<KanjiViewmodel>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Kenji View')),
      body: Column(
        children: [
          Expanded(
            child: CarouselSlider.builder(
              options: CarouselOptions(height: 400, viewportFraction: 0.8),
              itemCount: viewModel.kenjis.length,
              itemBuilder: (context, index, real) => KenjiAnimationWidget(
                svg: viewModel.svgMap[viewModel.kenjis[index].kanji] ?? '',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
