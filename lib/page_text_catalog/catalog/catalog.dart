import 'dart:math';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tplayer/data/domain_models/text_title.dart';
import 'package:tplayer/page_text_catalog/text_title_tile/text_title_tile.dart';
import 'package:tplayer/scroll_animated_element_widget_wrapper/base_animation_config.dart';
import 'package:tplayer/scroll_animated_element_widget_wrapper/fade_in_down.dart';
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
  late List<Widget> _widgets = List<Widget>.empty(growable: true);
  late List<GlobalKey> _keys = List<GlobalKey>.empty(growable: true);
  double _prevPixels = 0;
  int _prevIndex = 0;
  final int _scrollStep = 1;

  @override
  void initState() {
    _controller = ScrollController();
    _controller.addListener(_onScroll);
    super.initState();
  }

  void _onScroll() {
    for (int i = 0; i < _keys.length; i++) {
      final key = _keys[i];
      final RenderBox? renderBox =
          key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null) continue;
      double topVisible = renderBox.localToGlobal(Offset.zero).dy;
      if (topVisible > 60) {
        if (_controller.position.userScrollDirection ==
            ScrollDirection.reverse) {
          if (_controller.position.atEdge) return;
          _controller.position.correctPixels(
            _controller.position.pixels + (topVisible + 50),
          );
        } else {
          // _controller.position.correctPixels(
          //   _controller.position.pixels - (topVisible + 50),
          // );
        }

        break;
      }
    }

    return;
    print('\n------------------------------------------');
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
    _controller.position.correctPixels(0);

    final double newPixels = (230 * _scrollStep).toDouble();
    GlobalKey nextKey;
    int nextIndex;
    double scrollTo = 0;
    if (_controller.position.userScrollDirection == ScrollDirection.reverse) {
      nextIndex = min((_prevIndex + _scrollStep), _keys.length - 1);

      // scrollTo = (pixels + 120);
      print('isDown');
    } else {
      nextIndex = max((_prevIndex - _scrollStep), 0);
      // scrollTo = pixels - 120;
      print('isUp');
    }
    nextKey = _keys[nextIndex];
    print('_keys.lenght = ${_keys.length}');
    print('prevIndex = $_prevIndex');
    print('nexIndex $nextIndex');
    final RenderBox? renderBox =
        nextKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      print('BADDDDDDD KEY ++++__++++++____++++++ nextIndex ${nextIndex}');
      return;
    }

    scrollTo = (230 * (_prevIndex - nextIndex).abs()) + 60;
    print('scrollTo = ${scrollTo}');
    _controller.position.correctPixels(
      scrollTo,
      // duration: Duration(milliseconds: 300),
      // curve: Curves.easeOut,
    );
    print(
      'minScrollExtent=${_controller.position.minScrollExtent}  maxScrollExtent=${_controller.position.maxScrollExtent} atEdge=${_controller.position.atEdge}',
    );
    _prevIndex = nextIndex;
    _prevPixels = scrollTo;
    // _controller.position.correctPixels(scrollTo);
    setState(() {});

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
        _widgets = listTextTitleDataModels
            .mapIndexed(
              (i, e) => Center(
                child: FadeInDown(
                  config: BaseAnimationConfig(
                    repeat: true,
                    child: TextTitleTile(
                      key: _keys.addAndReturn(GlobalKey()),
                      e.title,
                      i == 0,
                    ),
                  ),
                ),
              ),
            )
            .toList();
        return ListView.custom(
          controller: _controller,
          // physics: SlowScrollPhysics(speedFactor: 2.0),
          childrenDelegate: SliverChildBuilderDelegate((
            BuildContext context,
            int index,
          ) {
            if (index >= _widgets.length) return null;
            return _widgets[index];
          }),
        );
      },
    );
  }
}

class SlowScrollPhysics extends ClampingScrollPhysics {
  final double speedFactor;

  const SlowScrollPhysics({this.speedFactor = 0.5, super.parent});

  @override
  SlowScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SlowScrollPhysics(
      speedFactor: speedFactor,
      parent: buildParent(ancestor),
    );
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    // Multiplying by a factor < 1.0 makes dragging feel heavier/slower
    return super.applyPhysicsToUserOffset(position, offset * speedFactor);
  }
}
