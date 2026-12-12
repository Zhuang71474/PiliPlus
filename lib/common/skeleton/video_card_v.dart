import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

class VideoCardVSkeleton extends StatelessWidget {
  const VideoCardVSkeleton({super.key, this.skeleton = true});

  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final color = ColorScheme.of(context).onInverseSurface;
    final child = Column(
      crossAxisAlignment: .start,
      children: [
        AspectRatio(
          aspectRatio: Style.aspectRatio,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: const .vertical(top: .circular(8)),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const .fromLTRB(6, 5, 6, 5),
            child: Column(
              crossAxisAlignment: .start,
              mainAxisAlignment: .spaceBetween,
              children: [
                Container(width: 200, height: 12, color: color),
                Container(
                  height: 12,
                  width: 130,
                  color: color,
                  margin: const .only(top: 4),
                ),
                const Spacer(),
                Container(
                  height: 10,
                  width: 72,
                  color: color,
                ),
              ],
            ),
          ),
        ),
      ],
    );
    if (skeleton) return Skeleton(child: child);
    return child;
  }
}
