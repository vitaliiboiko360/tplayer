import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tplayer/data/domain_models/text_title.dart';
import 'package:tplayer/page_text_catalog/text_title_tile/text_title_tile.dart';
import 'package:tplayer/state_bloc/page_text_catalog_list_texts.dart';

extension ListAddAndReturn<T> on List<T> {
  T addAndReturn(T element) {
    add(element);
    return element;
  }
}

class Catalog extends StatefulWidget {
  @override
  State<Catalog> createState() => CatalogState();
}

class CatalogState extends State<Catalog> {
  late final ScrollController _controller;
  late List<GlobalKey> _keys;
  double _prevPixels = 0;
  int _prevIndex = 0;
  final int _scrollStep = 3;

  @override
  void initState() {
    _controller = ScrollController();
    _controller.addListener(_onScroll);
    super.initState();
  }

  void _onScroll() {
    print('pixels = ${_controller.position.pixels}');
    final pixels = _controller.position.pixels;
    final diffPixels = pixels - _prevPixels;
    final fullPixels = diffPixels + 60; // + toolabar height

    bool isDown = true;
    if (diffPixels > 0) {
      isDown = true;
    } else {
      isDown = false;
    }

    final double newPixels = (230 * _scrollStep).toDouble();
    double scrollTo = 0;
    if (isDown) {
      // _controller.position.animateTo(
      //   _prevPixels + newPixels,
      //   duration: Duration(seconds: 1),
      //   curve: Curves.easeOut,
      // );
      scrollTo = (pixels + 120);
      print('isDown');
    } else {
      // _controller.position.animateTo(
      //   max(0, _prevPixels - newPixels),
      //   duration: Duration(seconds: 1),
      //   curve: Curves.easeOut,
      // );
      scrollTo = pixels - 120;
      print('isUp');
    }
    _controller.position.correctPixels(scrollTo);
    setState(() {
      _prevPixels = scrollTo;
    });

    // bool first = true;
    // for (int i = 0; i < _keys.length; i++) {
    //   final key = _keys[i];
    //   final RenderBox? renderBox =
    //       key.currentContext?.findRenderObject() as RenderBox?;
    //   if (renderBox == null) continue;

    //   // if (first) {
    //   //   print('${i + 1} ${(key.currentWidget as TextTitleTile).title}');
    //   //   print(
    //   //     'top = ${renderBox.localToGlobal(Offset.zero).dy}  bot = ${renderBox.localToGlobal(Offset.zero).dy + (renderBox.size.height)} h = ${(renderBox.size.height)}',
    //   //   );
    //   //   first = false;
    //   // }
    //   // if (renderBox.localToGlobal(Offset.zero).dy > 60) {
    //   //   print('${i + 1} ${(key.currentWidget as TextTitleTile).title}');
    //   //   print(
    //   //     'top = ${renderBox.localToGlobal(Offset.zero).dy}  bot = ${renderBox.localToGlobal(Offset.zero).dy + (renderBox.size.height)} h = ${(renderBox.size.height)}',
    //   //   );
    //   //   break;
    //   // }
    //   if (renderBox.localToGlobal(Offset.zero).dy > 60) {}
    // }

    // print('---------');
  }

  @override
  Widget build(BuildContext context) {
    BlocProvider.of<PageTextCatalogListTextsModel>(context)
        .add(GetTextTitlesEvent());
    return BlocBuilder<PageTextCatalogListTextsModel, List<TextTitleDataModel>>(
      builder: (BuildContext context, listTextTitleDataModels) {
        _keys = List<GlobalKey>.empty(growable: true);
        return ListView(
          controller: _controller,
          children: listTextTitleDataModels
              .mapIndexed(
                (i, e) => Center(
                  child: TextTitleTile(
                    key: _keys.addAndReturn(GlobalKey()),
                    e.title,
                    true,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
