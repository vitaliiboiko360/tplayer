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

  @override
  void initState() {
    _controller = ScrollController();
    _controller.addListener(_onScroll);
    super.initState();
  }

  void _onScroll() {
    print('pixels = ${_controller.position.pixels}');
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
