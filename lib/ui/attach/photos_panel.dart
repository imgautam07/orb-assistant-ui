import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../state/mock_photos.dart';
import '../../theme.dart';
import 'attach_layer.dart';

/// Stock photo library in a big rounded panel (ChatGPT style).
/// Tap photos to select them, then "Add" puts them in the input bar.
/// "All Photos" opens the real system picker.
class PhotosPanel extends StatefulWidget {
  const PhotosPanel({super.key});

  @override
  State<PhotosPanel> createState() => _PhotosPanelState();
}

class _PhotosPanelState extends State<PhotosPanel> {
  final _picked = <int>[]; // in tap order

  void _toggle(int i) => setState(() => _picked.contains(i) ? _picked.remove(i) : _picked.add(i));

  void _add(AppState s) {
    s.addPending(_picked.map(Att.mock));
    s.setAttach(Attach.none);
  }

  Future<void> _all(AppState s) async {
    try {
      final picked = await FilePicker.pickFiles(type: FileType.image);
      if (picked.isEmpty) return;
      s.addPending([for (final f in picked) Att.photo(await f.readAsBytes())]);
      s.setAttach(Attach.none);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.read(context);
    final h = MediaQuery.sizeOf(context).height * .58;
    final n = _picked.length;
    return ClipRRect(
      borderRadius: BorderRadius.circular(44),
      child: Container(
        height: h,
        color: const Color(0xFFE9EAEE),
        child: Stack(children: [
          GridView.builder(
            padding: const EdgeInsets.only(bottom: 90),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 3, crossAxisSpacing: 3),
            itemCount: mockPhotos.length,
            itemBuilder: (_, i) => _Tile(index: i, order: _picked.indexOf(i), onTap: () => _toggle(i)),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 18,
            child: Row(children: [
              GlassButton(onTap: () => s.setAttach(Attach.menu), child: const Icon(Icons.chevron_left_rounded, size: 26, color: Color(0xFF1C1D21))),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (c, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: .9, end: 1.0).animate(a), child: c)),
                child: n == 0
                    ? GlassButton(
                        key: const ValueKey('all'),
                        onTap: () => _all(s),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: const Text('All Photos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1C1D21))),
                      )
                    : Pressable(
                        key: const ValueKey('add'),
                        onTap: () => _add(s),
                        child: Container(
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: C.blue, borderRadius: BorderRadius.circular(25)),
                          child: Text('Add $n', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                        ),
                      ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.index, required this.order, required this.onTap});
  final int index;
  final int order; // -1 when not picked
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final on = order >= 0;
    return GestureDetector(
      onTap: onTap,
      child: Stack(fit: StackFit.expand, children: [
        AnimatedScale(
          scale: on ? .92 : 1,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: ClipRRect(borderRadius: BorderRadius.circular(on ? 10 : 0), child: Image.asset(mockAsset(index), fit: BoxFit.cover, cacheWidth: 300)),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? C.blue : Colors.white.withValues(alpha: .35),
              border: Border.all(color: Colors.white, width: 1.6),
            ),
            child: on ? Text('${order + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)) : null,
          ),
        ),
      ]),
    );
  }
}
