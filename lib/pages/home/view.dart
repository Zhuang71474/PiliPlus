import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends CommonPageState<HomePage>
    with AutomaticKeepAliveClientMixin {
  late ColorScheme _colorScheme;
  final _homeController = Get.putOrFind(HomeController.new);
  final _mainController = Get.find<MainController>();

  @override
  bool get needsCorrection => _homeController.hideTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = _colorScheme.brightness == Brightness.dark;
    final glassBg =
        isDark ? const Color(0xD4101216) : const Color(0xD9FFFFFF);
    final hairlineColor =
        isDark ? const Color(0xFF262930) : const Color(0xFFE5E6EB);
    Widget tabBar;
    if (_homeController.tabs.length > 1) {
      tabBar = SizedBox(
        height: 36,
        width: double.infinity,
        child: TabBar(
          controller: _homeController.tabController,
          tabs: _homeController.tabs.map((e) => Tab(text: e.label)).toList(),
          isScrollable: true,
          dividerColor: Colors.transparent,
          dividerHeight: 0,
          indicator: const _EditorialPillTabIndicator(
            color: Color(0xFFE86A8D),
            width: 14,
            height: 2.5,
          ),
          indicatorSize: TabBarIndicatorSize.label,
          labelPadding: const .symmetric(horizontal: 12),
          labelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
          splashBorderRadius: Style.mdRadius,
          tabAlignment: TabAlignment.center,
          onTap: (_) {
            feedBack();
            if (!_homeController.tabController.indexIsChanging) {
              _homeController.animateToTop();
            }
          },
        ),
      );
    } else {
      tabBar = const SizedBox(height: 4);
    }
    final header = ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: glassBg,
            border: Border(
              bottom: BorderSide(color: hairlineColor, width: 0.5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_mainController.useSideBar &&
                  MediaQuery.isPortraitOf(context))
                customAppBar(),
              tabBar,
            ],
          ),
        ),
      ),
    );
    return Column(
      children: [
        header,
        Expanded(
          child: onBuild(
            tabBarView(
              controller: _homeController.tabController,
              children: _homeController.tabs.map((e) => e.page).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget customAppBar() {
    const padding = EdgeInsets.fromLTRB(12, 4, 10, 2);
    final child = Row(
      children: [
        userAvatar(colorScheme: _colorScheme, mainController: _mainController),
        const SizedBox(width: 10),
        searchBar(),
        const SizedBox(width: 4),
        msgBadge(_mainController),
      ],
    );
    if (_homeController.hideTopBar) {
      if (_mainController.barOffset case final barOffset?) {
        return Obx(
          () {
            final offset = barOffset.value;
            return CustomHeightWidget(
              offset: Offset(0, -offset),
              height: Style.topBarHeight - offset,
              child: Padding(
                padding: padding,
                child: child,
              ),
            );
          },
        );
      }
      if (_homeController.showTopBar case final showTopBar?) {
        return Obx(() {
          final showSearchBar = showTopBar.value;
          return AnimatedOpacity(
            opacity: showSearchBar ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: AnimatedContainer(
              curve: Curves.easeInOutCubicEmphasized,
              duration: const Duration(milliseconds: 500),
              height: showSearchBar ? Style.topBarHeight : 0,
              padding: padding,
              child: child,
            ),
          );
        });
      }
    }
    return Container(
      height: Style.topBarHeight,
      padding: padding,
      child: child,
    );
  }

  Widget searchBar() {
    const borderRadius = BorderRadius.all(Radius.circular(18));
    final isDark = _colorScheme.brightness == Brightness.dark;
    return Expanded(
      child: SizedBox(
        height: 34,
        child: Material(
          borderRadius: borderRadius,
          color: isDark ? const Color(0xFF1C1F26) : const Color(0xFFECEEF2),
          child: InkWell(
            borderRadius: borderRadius,
            splashColor: _colorScheme.primary.withValues(alpha: 0.08),
            onTap: () => Get.toNamed(
              '/search',
              parameters: _homeController.enableSearchWord
                  ? {'hintText': _homeController.defaultSearch.value}
                  : null,
            ),
            child: Row(
              children: [
                const SizedBox(width: 11),
                const Icon(
                  Icons.search_outlined,
                  size: 17,
                  color: Color(0xFF8A8F99),
                  semanticLabel: '搜索',
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Obx(
                    () => Text(
                      _homeController.defaultSearch.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF8A8F99),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget userAvatar({
  required ColorScheme colorScheme,
  required MainController mainController,
}) {
  return Semantics(
    label: "我的",
    child: Obx(
      () {
        if (mainController.accountService.isLogin.value) {
          return Stack(
            clipBehavior: .none,
            children: [
              NetworkImgLayer(
                type: .avatar,
                width: 32,
                height: 32,
                src: mainController.accountService.face.value,
              ),
              Positioned.fill(
                child: Material(
                  type: .transparency,
                  child: InkWell(
                    onTap: mainController.toMinePage,
                    splashColor: colorScheme.primaryContainer.withValues(
                      alpha: 0.3,
                    ),
                    customBorder: const CircleBorder(),
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Obx(
                  () => MineController.anonymity.value
                      ? IgnorePointer(
                          child: Container(
                            padding: const .all(2),
                            decoration: BoxDecoration(
                              shape: .circle,
                              color: colorScheme.secondaryContainer,
                            ),
                            child: Icon(
                              size: 14,
                              MdiIcons.incognito,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          );
        }
        return SizedBox(
          width: 34,
          height: 34,
          child: IconButton(
            tooltip: '点击登录',
            style: IconButton.styleFrom(
              padding: .zero,
              backgroundColor: colorScheme.onInverseSurface,
            ),
            onPressed: mainController.toMinePage,
            icon: Icon(
              Icons.person_rounded,
              size: 20,
              color: colorScheme.primary,
            ),
          ),
        );
      },
    ),
  );
}

Widget msgBadge(MainController mainController) {
  return Obx(
    () {
      if (mainController.accountService.isLogin.value) {
        final count = mainController.msgUnReadCount.value;
        final isNumBadge = mainController.msgBadgeMode == .number;
        return SizedBox(
          width: 34,
          height: 34,
          child: IconButton(
            tooltip: '消息',
            padding: .zero,
            iconSize: 21,
            onPressed: () {
              mainController
                ..clearUnreadMsg()
                ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
              Get.toNamed('/whisper');
            },
            icon: Badge(
              isLabelVisible:
                  mainController.msgBadgeMode != .hidden && count != null,
              alignment: isNumBadge
                  ? const Alignment(0.0, -0.85)
                  : const Alignment(1.0, -0.85),
              label: isNumBadge && count != null ? Text(count) : null,
              child: const Icon(Icons.notifications_none),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    },
  );
}

class _EditorialPillTabIndicator extends Decoration {
  final Color color;
  final double width;
  final double height;

  const _EditorialPillTabIndicator({
    required this.color,
    this.width = 14,
    this.height = 2.5,
  });

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _EditorialPillPainter(color: color, width: width, height: height);
}

class _EditorialPillPainter extends BoxPainter {
  final Color color;
  final double width;
  final double height;

  _EditorialPillPainter({
    required this.color,
    required this.width,
    required this.height,
  });

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null) return;
    final left = offset.dx + (size.width - width) / 2;
    final top = offset.dy + size.height - height - 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, height),
      Radius.circular(height / 2),
    );
    canvas.drawRRect(rrect, Paint()..color = color);
  }
}
