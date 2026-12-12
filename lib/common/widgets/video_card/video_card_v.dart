import 'dart:ui' show FontFeature;

import 'package:PiliPlus/bb_pro/bb_widgets.dart';
import 'package:PiliPlus/bb_pro/inspect_service.dart';
import 'package:PiliPlus/bb_pro/quality_analyzer.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/video_popup_menu.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/common/stat_type.dart';
import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/models_new/video/video_detail/dimension.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/dimension_ext.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

// 视频卡片 - 垂直布局
class VideoCardV extends StatefulWidget {
  static final shortFormat = DateFormat('M-d');
  static final longFormat = DateFormat('yy-M-d');

  final BaseRcmdVideoItemModel videoItem;
  final VoidCallback? onRemove;
  final bool enableBbInspect;
  final void Function(BbInspectEntry entry)? onAutoFold;

  const VideoCardV({
    super.key,
    required this.videoItem,
    this.onRemove,
    this.enableBbInspect = false,
    this.onAutoFold,
  });

  @override
  State<VideoCardV> createState() => _VideoCardVState();
}

class _VideoCardVState extends State<VideoCardV> {
  static const _cardRadius = BorderRadius.all(Radius.circular(8));
  static const _coverRadius = BorderRadius.vertical(top: Radius.circular(8));
  static const _tabularStyle = TextStyle(
    fontSize: 10.5,
    height: 1.1,
    color: Colors.white,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  bool _pressed = false;

  BaseRcmdVideoItemModel get videoItem => widget.videoItem;

  bool get _showBbInspect =>
      widget.enableBbInspect &&
      videoItem.goto == 'av' &&
      (videoItem.bvid?.isNotEmpty ?? false) &&
      Pref.bbProEnabled &&
      Pref.bbProAutoInspect;

  bool get _useCoverBadge =>
      _showBbInspect &&
      Pref.bbProCardBadgeStyle == BbCardBadgeStyle.coverBadge;

  bool get _useBottomBar => _showBbInspect && !_useCoverBadge;

  Future<void> onPushDetail() async {
    switch (videoItem.goto) {
      case 'bangumi':
        PageUtils.viewPgc(epId: videoItem.param!);
        break;
      case 'av':
        var bvid = videoItem.bvid ?? IdUtils.av2bv(videoItem.aid!);
        var cid = videoItem.cid;
        bool isVertical = false;
        Dimension? dimension;
        if (videoItem is RcmdVideoItemAppModel) {
          if (videoItem.uri case final uri?) {
            isVertical = uri.isVerticalFromUri;
          }
        }
        if (cid == null) {
          if (await SearchHttp.ab2cWithDimension(aid: videoItem.aid, bvid: bvid)
              case final res?) {
            cid = res.cid;
            dimension = res.dimension;
          }
        }
        if (cid != null) {
          PageUtils.toVideoPage(
            aid: videoItem.aid,
            bvid: bvid,
            cid: cid,
            cover: videoItem.cover,
            title: videoItem.title,
            isVertical: isVertical,
            dimension: dimension,
          );
        }
        break;
      // 动态
      case 'picture':
        try {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        } catch (err) {
          SmartDialog.showToast(err.toString());
        }
        break;
      default:
        if (videoItem.uri?.isNotEmpty == true) {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    void onLongPress() => imageSaveDialog(
      title: videoItem.title,
      cover: videoItem.cover,
      bvid: videoItem.bvid,
    );
    return AnimatedScale(
      scale: _pressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF14161A) : Colors.white,
              borderRadius: _cardRadius,
              border: Border.all(
                color: isDark
                    ? const Color(0xFF262930)
                    : const Color(0xFFE5E6EB),
                width: 0.5,
              ),
              boxShadow: isDark
                  ? null
                  : const [
                      BoxShadow(
                        color: Color(0x08000000),
                        blurRadius: 12,
                        offset: Offset(0, 2),
                      ),
                    ],
            ),
            child: ClipRRect(
              borderRadius: _cardRadius,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onPushDetail,
                  onLongPress: onLongPress,
                  onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
                  onHighlightChanged: (highlighted) {
                    if (_pressed != highlighted) {
                      setState(() => _pressed = highlighted);
                    }
                  },
                  borderRadius: _cardRadius,
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      AspectRatio(
                        aspectRatio: Style.aspectRatio,
                        child: LayoutBuilder(
                          builder: (context, boxConstraints) {
                            double maxWidth = boxConstraints.maxWidth;
                            double maxHeight = boxConstraints.maxHeight;
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                NetworkImgLayer(
                                  src: videoItem.cover,
                                  width: maxWidth,
                                  height: maxHeight,
                                  borderRadius: _coverRadius,
                                ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: DecoratedBox(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Color(0x9E000000),
                                        ],
                                      ),
                                    ),
                                    child: MediaQuery.withClampedTextScaling(
                                      maxScaleFactor: 1.15,
                                      child: Padding(
                                        padding: const .fromLTRB(6, 14, 6, 4),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    StatType.play.iconData,
                                                    size: 12,
                                                    color: Colors.white,
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Flexible(
                                                    child: Text(
                                                      NumUtils.numFormat(
                                                        videoItem.stat.view,
                                                      ),
                                                      maxLines: 1,
                                                      overflow: .clip,
                                                      style: _tabularStyle,
                                                    ),
                                                  ),
                                                  if (videoItem.goto !=
                                                      'picture') ...[
                                                    const SizedBox(width: 6),
                                                    Icon(
                                                      StatType.danmaku.iconData,
                                                      size: 12,
                                                      color: Colors.white,
                                                    ),
                                                    const SizedBox(width: 2),
                                                    Flexible(
                                                      child: Text(
                                                        NumUtils.numFormat(
                                                          videoItem.stat.danmu,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: .clip,
                                                        style: _tabularStyle,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            if (videoItem.duration > 0) ...[
                                              const SizedBox(width: 4),
                                              Text(
                                                DurationUtils.formatDuration(
                                                  videoItem.duration,
                                                ),
                                                maxLines: 1,
                                                style: _tabularStyle,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (_useCoverBadge)
                                  Positioned(
                                    left: 6,
                                    top: 6,
                                    right: 6,
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: BbCompactInspectBar(
                                        bvid: videoItem.bvid!,
                                        title: videoItem.title,
                                        author: videoItem.owner.name ?? '',
                                        mid: videoItem.owner.mid ?? 0,
                                        isFollowed: videoItem.isFollowed,
                                        overlayMode: true,
                                        onRemove: widget.onRemove,
                                        onAutoFold: widget.onAutoFold,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      content(context, isDark),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (videoItem.goto == 'av')
            Positioned(
              right: -4,
              bottom: _useBottomBar ? 20 : -3,
              width: 28,
              height: 28,
              child: VideoPopupMenu(
                iconSize: 16,
                videoItem: videoItem,
                onRemove: widget.onRemove,
              ),
            ),
        ],
      ),
    );
  }

  Widget content(BuildContext context, bool isDark) {
    final titleColor =
        isDark ? const Color(0xFFF0F2F5) : const Color(0xFF18191C);
    return Expanded(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.25,
        child: Padding(
          padding: const .fromLTRB(7, 5, 7, 5),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Expanded(
                child: Text(
                  videoItem.title,
                  maxLines: 2,
                  overflow: .ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: titleColor,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Row(
                spacing: 3,
                children: [
                  if (videoItem.goto == 'bangumi')
                    PBadge(
                      text: videoItem.pgcBadge,
                      isStack: false,
                      size: .small,
                      type: .line_primary,
                      fontSize: 9,
                    ),
                  if (videoItem.rcmdReason != null)
                    PBadge(
                      text: videoItem.rcmdReason,
                      isStack: false,
                      size: .small,
                      type: .secondary,
                      fontSize: 9.5,
                    ),
                  if (videoItem.goto == 'picture')
                    const PBadge(
                      text: '动态',
                      isStack: false,
                      size: .small,
                      type: .line_primary,
                      fontSize: 9,
                    ),
                  if (videoItem.isFollowed)
                    const PBadge(
                      text: '已关注',
                      isStack: false,
                      size: .small,
                      type: .secondary,
                      fontSize: 9.5,
                    ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      videoItem.owner.name.toString(),
                      maxLines: 1,
                      overflow: .ellipsis,
                      semanticsLabel: 'UP：${videoItem.owner.name}',
                      style: const TextStyle(
                        height: 1.2,
                        fontSize: 11,
                        color: Color(0xFF8A8F99),
                      ),
                    ),
                  ),
                  if (videoItem.goto == 'av') const SizedBox(width: 12),
                ],
              ),
              if (_useBottomBar) ...[
                const SizedBox(height: 3),
                BbCompactInspectBar(
                  bvid: videoItem.bvid!,
                  title: videoItem.title,
                  author: videoItem.owner.name ?? '',
                  mid: videoItem.owner.mid ?? 0,
                  isFollowed: videoItem.isFollowed,
                  onRemove: widget.onRemove,
                  onAutoFold: widget.onAutoFold,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
