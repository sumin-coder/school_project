import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../models/cloth_item.dart';

Widget buildThreeDStage({required Key key, required List<ClothItem?> items}) {
  const slots = ['top', 'bottom', 'outer', 'dress', 'skirt', 'shoes', 'scarf', 'accessory'];
  final modelItems = <Map<String, String>>[];
  for (var index = 0; index < items.length && index < slots.length; index++) {
    final item = items[index];
    if (item == null) continue;
    modelItems.add({
      'id': item.id,
      'slot': slots[index],
      'title': item.title,
      'imageUrl': item.imageUrl ?? '',
    });
  }

  final fittingUrl = Uri.base.resolve('fitting/index.html').replace(
    queryParameters: {'v': 'fitted-avatar-v11'},
  );

  return HtmlElementView.fromTagName(
    key: key,
    tagName: 'iframe',
    onElementCreated: (element) {
      final frame = element as web.HTMLIFrameElement;
      frame
        ..title = '3D avatar fitting room'
        ..allowFullscreen = true;
      frame.onload = ((web.Event _) {
        frame.contentWindow?.postMessage(
          jsonEncode({'type': 'style-pulse-outfit', 'items': modelItems}).toJS,
          Uri.base.origin.toJS,
        );
      }).toJS;
      frame.src = fittingUrl.toString();
      frame.style
        ..border = '0'
        ..width = '100%'
        ..height = '100%'
        ..backgroundColor = 'transparent';
    },
  );
}
