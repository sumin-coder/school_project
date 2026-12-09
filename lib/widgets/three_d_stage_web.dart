import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../models/cloth_item.dart';

Widget buildThreeDStage({required Key key, required List<ClothItem?> items}) {
  final modelItems = <Map<String, String>>[];
  for (final item in items) {
    if (item == null) continue;
    final title = item.title.toLowerCase();
    final slot = RegExp(r'목도리|스카프|머플러').hasMatch(title)
        ? 'scarf'
        : RegExp(r'신발|운동화|구두|부츠|샌들|슬리퍼|sneaker|shoes?').hasMatch(title)
        ? 'shoes'
        : item.category == '상의'
        ? 'top'
        : item.category == '하의'
        ? 'bottom'
        : item.category == '아우터'
        ? 'outer'
        : 'accessory';
    modelItems.add({'slot': slot, 'title': item.title, 'color': item.color});
  }

  final fittingUrl = Uri.base
      .resolve('fitting/index.html')
      .replace(queryParameters: {
        'items': jsonEncode(modelItems),
        'v': 'r186-fix-2',
      });

  return HtmlElementView.fromTagName(
    key: key,
    tagName: 'iframe',
    onElementCreated: (element) {
      final frame = element as web.HTMLIFrameElement;
      frame
        ..src = fittingUrl.toString()
        ..title = '회전 가능한 3D 아바타 피팅룸'
        ..allowFullscreen = true;
      frame.style
        ..border = '0'
        ..width = '100%'
        ..height = '100%'
        ..backgroundColor = 'transparent';
    },
  );
}
