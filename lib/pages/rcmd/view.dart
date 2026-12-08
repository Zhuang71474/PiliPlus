import 'package:PiliPlus/bb_pro/bb_widgets.dart';
import 'package:PiliPlus/bb_pro/inspect_service.dart';
import 'package:PiliPlus/bb_pro/quality_analyzer.dart';
import 'package:PiliPlus/common/skeleton/video_card_v.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_v.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/pages/rcmd/controller.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class RcmdPage extends StatefulWidget {
  const RcmdPage({super.key});

  @override
  State<RcmdPage> createState() => _RcmdPageState();
}

class _RcmdPageState extends State<RcmdPage>
    with AutomaticKeepAliveClientMixin {
  final controller = Get.put(RcmdController());

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = ColorScheme.of(context);
    final feedChild = Container(
      clipBehavior: .hardEdge,
      margin: const .symmetric(horizontal: Style.safeSpace),
      decoration: const BoxDecoration(borderRadius: Style.mdRadius),
      child: refreshIndicator(
        key: controller.refreshKey,
        onRefresh: controller.onRefresh,
        child: CustomScrollView(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const .only(top: Style.cardSpace, bottom: 100),
              sliver: Obx(
                () => _buildBody(
                  context,
                  colorScheme,
                  controller.loadingState.value,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final child = Stack(
      children: [
        feedChild,
        Positioned(
          right: 12,
          bottom:
              MediaQuery.paddingOf(context).bottom +
              (PlatformUtils.isDesktop && Pref.showRefreshFAB ? 148 : 84),
          child: BbFoldedFloatingPill(onRestore: _restoreFoldedItem),
        ),
      ],
    );
    if (PlatformUtils.isDesktop && Pref.showRefreshFAB) {
      return ScaffoldLayout(
        body: child,
        fab: Padding(
          padding: const .only(
            right: kFloatingActionButtonMargin,
            bottom: 80 + kFloatingActionButtonMargin,
          ),
          child: FloatingActionButton(
            tooltip: '刷新',
            onPressed: controller.toTopAndRefresh,
            backgroundColor: colorScheme.secondaryContainer,
            foregroundColor: colorScheme.onSecondaryContainer,
            child: const Icon(Icons.refresh),
          ),
        ),
      );
    }
    return child;
  }

  SliverGridDelegateWithExtentAndRatio _gridDelegate(BuildContext context) {
    final showBottomBar =
        Pref.bbProEnabled &&
        Pref.bbProAutoInspect &&
        Pref.bbProCardBadgeStyle == BbCardBadgeStyle.bottomBar;
    return SliverGridDelegateWithExtentAndRatio(
      mainAxisSpacing: Style.cardSpace,
      crossAxisSpacing: Style.cardSpace,
      maxCrossAxisExtent: Pref.recommendCardWidth,
      childAspectRatio: Style.aspectRatio,
      mainAxisExtent: MediaQuery.textScalerOf(context).scale(
        showBottomBar ? 114 : 90,
      ),
    );
  }

  void _removeRcmdItem(dynamic item) {
    final list = controller.loadingState.value.data;
    if (list == null) return;
    final idx = list.indexWhere((e) => identical(e, item));
    if (idx < 0) return;
    if (controller.lastRefreshAt != null && idx < controller.lastRefreshAt!) {
      controller.lastRefreshAt = controller.lastRefreshAt! - 1;
    }
    list.removeAt(idx);
    controller.loadingState.refresh();
  }

  void _foldRcmdItem(dynamic item, BbInspectEntry entry) {
    final list = controller.loadingState.value.data;
    if (list == null) return;
    var idx = list.indexWhere((e) => identical(e, item));
    if (idx < 0 && item is BaseRcmdVideoItemModel && item.bvid != null) {
      idx = list.indexWhere(
        (e) => e is BaseRcmdVideoItemModel && e.bvid == item.bvid,
      );
    }
    if (idx < 0) return;
    if (controller.lastRefreshAt != null && idx < controller.lastRefreshAt!) {
      controller.lastRefreshAt = controller.lastRefreshAt! - 1;
    }
    list.removeAt(idx);
    BbInspectService.instance.recordFolded(
      BbFoldedItem(
        bvid: entry.detail.bvid,
        title: entry.detail.title,
        author: entry.detail.ownerName,
        mid: entry.detail.mid,
        reason: entry.report.label,
        score: entry.v2.roundedScore,
        rawItem: item,
      ),
    );
    controller.loadingState.refresh();
  }

  void _restoreFoldedItem(BbFoldedItem folded) {
    final list = controller.loadingState.value.data;
    if (list == null || folded.rawItem == null) return;
    list.insert(0, folded.rawItem);
    if (controller.lastRefreshAt != null) {
      controller.lastRefreshAt = controller.lastRefreshAt! + 1;
    }
    controller.loadingState.refresh();
  }

  Widget _buildBody(
    BuildContext context,
    ColorScheme colorScheme,
    LoadingState<List<dynamic>?> loadingState,
  ) {
    final delegate = _gridDelegate(context);
    return switch (loadingState) {
      Loading() => _buildSkeleton(delegate),
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: delegate,
                itemBuilder: (context, index) {
                  if (index == response.length - 1) {
                    controller.onLoadMore();
                  }
                  if (controller.lastRefreshAt != null) {
                    if (controller.lastRefreshAt == index) {
                      return GestureDetector(
                        onTap: () => controller
                          ..animateToTop()
                          ..onRefresh(),
                        child: Card(
                          child: Container(
                            alignment: Alignment.center,
                            padding: const .symmetric(horizontal: 10),
                            child: Text(
                              '上次看到这里\n点击刷新',
                              textAlign: .center,
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    final actualIndex = index > controller.lastRefreshAt!
                        ? index - 1
                        : index;
                    final item = response[actualIndex];
                    return VideoCardV(
                      videoItem: item,
                      enableBbInspect: true,
                      onAutoFold: (entry) => _foldRcmdItem(item, entry),
                      onRemove: () => _removeRcmdItem(item),
                    );
                  } else {
                    final item = response[index];
                    return VideoCardV(
                      videoItem: item,
                      enableBbInspect: true,
                      onAutoFold: (entry) => _foldRcmdItem(item, entry),
                      onRemove: () => _removeRcmdItem(item),
                    );
                  }
                },
                itemCount: controller.lastRefreshAt != null
                    ? response.length + 1
                    : response.length,
              )
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  Widget _buildSkeleton(SliverGridDelegateWithExtentAndRatio delegate) =>
      SliverGrid(
        gridDelegate: delegate,
        delegate: const SliverSingleChildDelegate(
          count: 10,
          child: VideoCardVSkeleton(),
        ),
      );
}
