import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../state/mock_photos.dart';

/// Square-ish preview of one attachment: photo, demo photo, or a file page.
class AttThumb extends StatelessWidget {
  const AttThumb(this.att, {super.key, this.fit = BoxFit.cover, this.cacheWidth = 600});
  final Att att;
  final BoxFit fit;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    if (att.bytes != null) return Image.memory(att.bytes!, fit: fit);
    if (att.mock != null) return Image.asset(mockAsset(att.mock!), fit: fit, cacheWidth: cacheWidth);
    final ext = att.file!.contains('.') ? att.file!.split('.').last.toUpperCase() : 'FILE';
    return ColoredBox(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 7, 6, 5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var k = 0; k < 5; k++)
            Container(
              height: 2.5,
              width: k == 0 ? 22 : (k.isEven ? 30 : 36),
              margin: const EdgeInsets.only(bottom: 3.5),
              color: k == 0 ? const Color(0xFF2A2D34) : const Color(0xFFD3D6DC),
            ),
          const Spacer(),
          Text(ext.length > 4 ? ext.substring(0, 4) : ext,
              style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Color(0xFF6F8EF8))),
        ]),
      ),
    );
  }
}
