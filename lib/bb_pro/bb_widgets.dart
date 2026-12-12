import 'dart:async';

import 'package:PiliPlus/bb_pro/inspect_service.dart';
import 'package:PiliPlus/bb_pro/quality_analyzer.dart';
import 'package:PiliPlus/bb_pro/v2_scoring.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:PiliPlus/utils/recommend_filter.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';

class _BbToneColors {
  final Color bg;
  final Color fg;
  final Color? border;

  const _BbToneColors(this.bg, this.fg, [this.border]);
}

String _displayVerdictLabel(BbEngagementReport report, V2ScoreResult v2) {
  final effective = resolveEffectiveVerdict(report, v2);
  if (effective == BbVerdict.lowTrust &&
      v2.flags.enoughEvidence &&
      v2.flags.lowTier &&
      report.verdict != BbVerdict.lowTrust) {
    return 'V2低分预警';
  }
  if (effective == BbVerdict.normal &&
      v2.flags.enoughEvidence &&
      v2.score < 50.0 &&
      !v2.flags.protectedShortClip) {
    return '口碑偏低';
  }
  return report.label;
}

_BbToneColors _verdictColors(
  BuildContext context,
  BbVerdict verdict, {
  bool lowWarn = false,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final cs = theme.colorScheme;
  switch (verdict) {
    case BbVerdict.highValue:
      return isDark
          ? const _BbToneColors(Color(0x2B10B981), Color(0xFF34D399))
          : const _BbToneColors(Color(0x1A10B981), Color(0xFF047857));
    case BbVerdict.highSave:
      return isDark
          ? const _BbToneColors(Color(0x2B3B82F6), Color(0xFF60A5FA))
          : const _BbToneColors(Color(0x1A3B82F6), Color(0xFF1D4ED8));
    case BbVerdict.aiWarn:
      return isDark
          ? const _BbToneColors(Color(0x2EEF4444), Color(0xFFF87171))
          : const _BbToneColors(Color(0x1CEF4444), Color(0xFFDC2626));
    case BbVerdict.lowTrust:
      return isDark
          ? const _BbToneColors(Color(0x2CF59E0B), Color(0xFFFBBF24))
          : const _BbToneColors(Color(0x1FF59E0B), Color(0xFFB45309));
    case BbVerdict.normal:
      if (lowWarn) {
        return isDark
            ? const _BbToneColors(Color(0x26F59E0B), Color(0xFFFBBF24))
            : const _BbToneColors(Color(0x1AF59E0B), Color(0xFFB45309));
      }
      return _BbToneColors(
        cs.surfaceContainerHighest.withValues(alpha: 0.55),
        cs.onSurfaceVariant,
      );
  }
}

_BbToneColors _overlayBadgeColors(
  BbVerdict verdict, {
  bool lowWarn = false,
}) {
  switch (verdict) {
    case BbVerdict.highValue:
      return const _BbToneColors(
        Color(0xDB059669),
        Color(0xFFFFFFFF),
        Color(0x886EE7B7),
      );
    case BbVerdict.highSave:
      return const _BbToneColors(
        Color(0xDB2563EB),
        Color(0xFFFFFFFF),
        Color(0x6693C5FD),
      );
    case BbVerdict.aiWarn:
      return const _BbToneColors(
        Color(0xE0DC2626),
        Color(0xFFFFFFFF),
        Color(0x66FCA5A5),
      );
    case BbVerdict.lowTrust:
      return const _BbToneColors(
        Color(0xE0B45309),
        Color(0xFFFFFFFF),
        Color(0x66FCD34D),
      );
    case BbVerdict.normal:
      if (lowWarn) {
        return const _BbToneColors(
          Color(0xD9B45309),
          Color(0xFFFFFFFF),
          Color(0x66FCD34D),
        );
      }
      return const _BbToneColors(Color(0x88000000), Color(0xE8FFFFFF));
  }
}

_BbToneColors _signalColors(BuildContext context, BbSignalTone tone) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final cs = theme.colorScheme;
  switch (tone) {
    case BbSignalTone.good:
      return isDark
          ? const _BbToneColors(Color(0x2810B981), Color(0xFF34D399))
          : const _BbToneColors(Color(0x1810B981), Color(0xFF047857));
    case BbSignalTone.warn:
      return isDark
          ? const _BbToneColors(Color(0x2AF59E0B), Color(0xFFFBBF24))
          : const _BbToneColors(Color(0x1CF59E0B), Color(0xFFB45309));
    case BbSignalTone.danger:
      return isDark
          ? const _BbToneColors(Color(0x2CEF4444), Color(0xFFF87171))
          : const _BbToneColors(Color(0x1CEF4444), Color(0xFFDC2626));
    case BbSignalTone.muted:
      return _BbToneColors(
        cs.surfaceContainerHighest.withValues(alpha: 0.6),
        cs.onSurfaceVariant,
      );
  }
}

/// Home-feed inspect widget supporting both zero-height cover-overlay badge
/// (`overlayMode: true`, default) and 20dp bottom card bar (`overlayMode: false`).
class BbCompactInspectBar extends StatefulWidget {
  final String bvid;
  final String title;
  final String author;
  final int mid;
  final bool isFollowed;
  final bool overlayMode;
  final VoidCallback? onRemove;
  final void Function(BbInspectEntry entry)? onAutoFold;

  const BbCompactInspectBar({
    super.key,
    required this.bvid,
    required this.title,
    required this.author,
    required this.mid,
    required this.isFollowed,
    this.overlayMode = false,
    this.onRemove,
    this.onAutoFold,
  });

  @override
  State<BbCompactInspectBar> createState() => _BbCompactInspectBarState();
}

class _BbCompactInspectBarState extends State<BbCompactInspectBar> {
  static const Duration _settleDelay = Duration(milliseconds: 280);

  late ValueNotifier<BbInspectState> _notifier;
  Timer? _settleTimer;
  bool _foldDispatched = false;

  @override
  void initState() {
    super.initState();
    _bindBvid(widget.bvid);
  }

  @override
  void didUpdateWidget(covariant BbCompactInspectBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bvid != widget.bvid) {
      _unbindBvid(oldWidget.bvid);
      _foldDispatched = false;
      _bindBvid(widget.bvid);
    }
  }

  @override
  void dispose() {
    _unbindBvid(widget.bvid);
    super.dispose();
  }

  void _bindBvid(String bvid) {
    _notifier = BbInspectService.instance.acquireNotifier(bvid)
      ..addListener(_onStateChanged);
    final cur = _notifier.value;
    if (cur.status == BbInspectStatus.ready && cur.entry != null) {
      _maybeScheduleAutoFold(cur.entry!);
    } else if (cur.status == BbInspectStatus.idle) {
      _settleTimer = Timer(_settleDelay, () {
        if (!mounted) return;
        BbInspectService.instance.scheduleInspect(bvid);
      });
    }
  }

  void _unbindBvid(String bvid) {
    _settleTimer?.cancel();
    _settleTimer = null;
    _notifier.removeListener(_onStateChanged);
    BbInspectService.instance.releaseNotifier(bvid);
  }

  void _onStateChanged() {
    final cur = _notifier.value;
    if (cur.status == BbInspectStatus.ready && cur.entry != null) {
      _maybeScheduleAutoFold(cur.entry!);
    }
  }

  void _maybeScheduleAutoFold(BbInspectEntry entry) {
    if (_foldDispatched || widget.onAutoFold == null) return;
    if (BbInspectService.instance.restoredBvids.contains(widget.bvid)) return;
    final shouldFold = shouldAutoFoldInspect(
      level: Pref.bbProAutoFoldLevel,
      report: entry.report,
      v2: entry.v2,
      isFollowed: widget.isFollowed,
      exemptFollowed: RecommendFilter.exemptFilterForFollowed,
    );
    if (!shouldFold) return;
    _foldDispatched = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onAutoFold?.call(entry);
      }
    });
  }

  void _openDeepSheet(BuildContext context, [BbInspectEntry? entry]) {
    showBbDeepInspectSheet(
      context,
      bvid: widget.bvid,
      title: widget.title,
      author: widget.author,
      mid: widget.mid,
      initialEntry: entry,
      onRemove: widget.onRemove,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.overlayMode) {
      return ValueListenableBuilder<BbInspectState>(
        valueListenable: _notifier,
        builder: (context, state, _) {
          final ready =
              state.status == BbInspectStatus.ready && state.entry != null;
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: ready
                ? _buildCoverBadge(context, state.entry!)
                : const SizedBox.shrink(key: ValueKey('empty')),
          );
        },
      );
    }

    final cs = ColorScheme.of(context);
    return SizedBox(
      height: 20,
      child: ValueListenableBuilder<BbInspectState>(
        valueListenable: _notifier,
        builder: (context, state, _) {
          if (state.status == BbInspectStatus.ready && state.entry != null) {
            final entry = state.entry!;
            final s = entry.summary;
            final colors = _verdictColors(
              context,
              s.verdict,
              lowWarn: s.showLowScoreWarn,
            );
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _openDeepSheet(context, entry),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.bg,
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${s.primaryText} · ${s.metricText}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: colors.fg,
                          ),
                        ),
                      ),
                      if (s.showAiExemptTag) ...[
                        const SizedBox(width: 3),
                        const Text(
                          'AI',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }

          final String hintText = switch (state.status) {
            BbInspectStatus.cooldown => '验货冷却中',
            BbInspectStatus.error => '点此验货',
            _ => '验货中···',
          };
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openDeepSheet(context),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: const BorderRadius.all(Radius.circular(4)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    hintText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: cs.outline.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCoverBadge(BuildContext context, BbInspectEntry entry) {
    final s = entry.summary;
    final colors = _overlayBadgeColors(
      s.verdict,
      lowWarn: s.showLowScoreWarn,
    );
    final showMetric =
        s.verdict == BbVerdict.highValue || s.verdict == BbVerdict.highSave;
    final badgeText = showMetric
        ? '${s.primaryText} · ${s.metricText}'
        : s.primaryText;

    return GestureDetector(
      key: ValueKey('ready_${widget.bvid}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _openDeepSheet(context, entry),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: const BorderRadius.all(Radius.circular(3.5)),
          border: colors.border != null
              ? Border.all(color: colors.border!, width: 0.6)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  badgeText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: colors.fg,
                  ),
                ),
              ),
              if (s.showAiExemptTag) ...[
                const SizedBox(width: 3),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xEEEF4444),
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3, vertical: 0.5),
                    child: Text(
                      'AI',
                      style: TextStyle(
                        fontSize: 8.5,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFFFFFF),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Playback-page V2 quality bar + AI warning alert (0 extra network calls).
class BbPlayQualityBar extends StatefulWidget {
  final VideoDetailData videoDetail;

  const BbPlayQualityBar({
    super.key,
    required this.videoDetail,
  });

  @override
  State<BbPlayQualityBar> createState() => _BbPlayQualityBarState();
}

class _BbPlayQualityBarState extends State<BbPlayQualityBar> {
  String _dismissedAiBvid = '';

  @override
  Widget build(BuildContext context) {
    final entry = BbInspectService.instance.analyzeVideoDetailData(
      widget.videoDetail,
    );
    if (entry == null) return const SizedBox.shrink();

    final report = entry.report;
    final v2 = entry.v2;
    final effective = resolveEffectiveVerdict(report, v2);
    final lowWarn =
        v2.flags.enoughEvidence &&
        v2.score < 50.0 &&
        !v2.flags.protectedShortClip &&
        effective == BbVerdict.normal;
    final colors = _verdictColors(context, effective, lowWarn: lowWarn);
    final cs = ColorScheme.of(context);
    final bvid = entry.detail.bvid;
    final verdictLabel = _displayVerdictLabel(report, v2);

    final replyPart = report.hasReliableReplyRatio
        ? ' · 评赞 ${report.replyLikeRatio >= 1 ? '${report.replyLikeRatio.toStringAsFixed(1)}x' : '${(report.replyLikeRatio * 100).round()}%'}'
        : '';
    final metricsLine =
        '投币 ${(report.coinRatio * 100).toStringAsFixed(2)}% · '
        '币赞 ${report.coinLikeRatio.toStringAsFixed(2)} · '
        '收藏 ${(report.favRatio * 100).toStringAsFixed(2)}% · '
        '点赞 ${(report.likeRatio * 100).toStringAsFixed(1)}%'
        '$replyPart';

    final showAiBanner =
        effective == BbVerdict.aiWarn && _dismissedAiBvid != bvid;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => showBbDeepInspectSheet(
              context,
              bvid: bvid,
              title: entry.detail.title,
              author: entry.detail.ownerName,
              mid: entry.detail.mid,
              initialEntry: entry,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.bg,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          verdictLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.fg,
                          ),
                        ),
                        const SizedBox(width: 6),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.fg.withValues(alpha: 0.14),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(4),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            child: Text(
                              'V2 ${v2.roundedScore}分',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: colors.fg,
                              ),
                            ),
                          ),
                        ),
                        if (report.isAiExemptByHighCoin) ...[
                          const SizedBox(width: 6),
                          const Text(
                            '含AI(高币豁免)',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Text(
                          '深度验货 ›',
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.outline,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      metricsLine,
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (showAiBanner) ...[
            const SizedBox(height: 6),
            DecoratedBox(
              decoration: BoxDecoration(
                color: _verdictColors(context, BbVerdict.aiWarn).bg,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        report.argueMsg.isNotEmpty
                            ? 'AI/虚拟声明：${report.argueMsg}'
                            : report.descAigcHit.isNotEmpty
                            ? '简介AIGC声明：${report.descAigcHit}'
                            : '识别到 AI 生成信号：${report.aiMetaHit}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: _verdictColors(context, BbVerdict.aiWarn).fg,
                        ),
                      ),
                    ),
                    if (entry.detail.mid > 0)
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        onPressed: () {
                          Pref.setBlackMid(entry.detail.mid);
                          SmartDialog.showToast(
                            '已本地屏蔽 UP：${entry.detail.ownerName}',
                          );
                          setState(() => _dismissedAiBvid = bvid);
                        },
                        child: const Text(
                          '屏蔽UP',
                          style: TextStyle(fontSize: 11.5),
                        ),
                      ),
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      onPressed: () => setState(() => _dismissedAiBvid = bvid),
                      child: Text(
                        '忽略',
                        style: TextStyle(fontSize: 11.5, color: cs.outline),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// On-demand Deep Inspect BottomSheet (UP profile + hidden tags + hot comments radar).
Future<void> showBbDeepInspectSheet(
  BuildContext context, {
  required String bvid,
  String? title,
  String? author,
  int? mid,
  BbInspectEntry? initialEntry,
  VoidCallback? onRemove,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => _BbDeepInspectSheet(
      bvid: bvid,
      title: title ?? '',
      author: author ?? '',
      mid: mid ?? 0,
      initialEntry: initialEntry,
      onRemove: onRemove,
    ),
  );
}

class _BbDeepInspectSheet extends StatefulWidget {
  final String bvid;
  final String title;
  final String author;
  final int mid;
  final BbInspectEntry? initialEntry;
  final VoidCallback? onRemove;

  const _BbDeepInspectSheet({
    required this.bvid,
    required this.title,
    required this.author,
    required this.mid,
    this.initialEntry,
    this.onRemove,
  });

  @override
  State<_BbDeepInspectSheet> createState() => _BbDeepInspectSheetState();
}

class _BbDeepInspectSheetState extends State<_BbDeepInspectSheet> {
  BbInspectEntry? _entry;
  BbDeepInspectData? _deep;
  bool _loadingDetail = false;
  bool _loadingDeep = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _entry =
        widget.initialEntry ?? BbInspectService.instance.getCached(widget.bvid);
    _loadAll();
  }

  Future<void> _loadAll() async {
    if (_entry == null) {
      setState(() => _loadingDetail = true);
      final fetched = await BbInspectService.instance.fetchDetailNow(
        widget.bvid,
      );
      if (!mounted) return;
      if (fetched == null) {
        setState(() {
          _loadingDetail = false;
          _error = BbInspectService.instance.isInCooldown
              ? '触发风控冷却中（剩余 ${BbInspectService.instance.cooldownRemainingSec}s）'
              : '视频详情获取失败，请稍后重试';
        });
        return;
      }
      setState(() {
        _entry = fetched;
        _loadingDetail = false;
      });
    }

    setState(() => _loadingDeep = true);
    final deep = await BbInspectService.instance.fetchDeepInspect(
      _entry!.detail,
    );
    if (!mounted) return;
    setState(() {
      _deep = deep;
      _loadingDeep = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final maxH = MediaQuery.sizeOf(context).height * 0.82;
    final displayTitle = _entry?.detail.title.isNotEmpty == true
        ? _entry!.detail.title
        : widget.title;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (displayTitle.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  displayTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_loadingDetail)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(_error!, style: TextStyle(color: cs.error)),
                      )
                    else if (_entry != null) ...[
                      _buildScoreHeader(context, _entry!),
                      const SizedBox(height: 10),
                      _buildMetricsGrid(context, _entry!),
                      if (_entry!.report.argueMsg.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _buildBannerBox(
                          context,
                          '声明：${_entry!.report.argueMsg}',
                          _entry!.report.hasOfficialAi
                              ? BbSignalTone.danger
                              : BbSignalTone.muted,
                        ),
                      ],
                      if (_entry!.report.signals.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _entry!.report.signals
                              .take(10)
                              .map(
                                (sig) =>
                                    _buildChip(context, sig.text, sig.tone),
                              )
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      if (_loadingDeep)
                        Row(
                          children: [
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '正在深度验货（UP画像 / 隐藏标签 / 热评排雷）···',
                              style: TextStyle(fontSize: 12, color: cs.outline),
                            ),
                          ],
                        )
                      else if (_deep != null)
                        _buildDeepSection(context, _entry!, _deep!),
                      if (_entry!.detail.desc.trim().isNotEmpty &&
                          _entry!.detail.desc.trim() != '-') ...[
                        const SizedBox(height: 12),
                        Text(
                          '简介摘要',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _entry!.detail.desc.trim(),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: cs.outline,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: [
                  if ((_entry?.detail.mid ?? widget.mid) > 0)
                    OutlinedButton.icon(
                      onPressed: () {
                        final targetMid = _entry?.detail.mid ?? widget.mid;
                        final targetName =
                            _entry?.detail.ownerName.isNotEmpty == true
                            ? _entry!.detail.ownerName
                            : widget.author;
                        Pref.setBlackMid(targetMid);
                        SmartDialog.showToast('已本地屏蔽 UP：$targetName');
                        Navigator.of(context).pop();
                        widget.onRemove?.call();
                      },
                      icon: const Icon(Icons.block, size: 16),
                      label: const Text('屏蔽UP'),
                    ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => Utils.copyText(widget.bvid),
                    child: const Text('复制BV'),
                  ),
                  const Spacer(),
                  FilledButton.tonal(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('关闭'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreHeader(BuildContext context, BbInspectEntry entry) {
    final effective = resolveEffectiveVerdict(entry.report, entry.v2);
    final colors = _verdictColors(
      context,
      effective,
      lowWarn: entry.summary.showLowScoreWarn,
    );
    final cs = ColorScheme.of(context);
    final tnameLabel = entry.v2.resolvedTname.isNotEmpty
        ? entry.v2.resolvedTname
        : '默认';
    final groupLabel = bbCategoryGroupLabel(entry.v2.categoryGroup);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Text(
              '${entry.v2.roundedScore}',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1.0,
                color: colors.fg,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _displayVerdictLabel(entry.report, entry.v2),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.fg,
                    ),
                  ),
                  Text(
                    '分区：$tnameLabel · $groupLabel · 播放 ${NumUtils.numFormat(entry.detail.stat.view)}',
                    style: TextStyle(fontSize: 11.5, color: cs.outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context, BbInspectEntry entry) {
    final r = entry.report;
    final cs = ColorScheme.of(context);
    final items = <(String, String)>[
      ('投币率', '${(r.coinRatio * 100).toStringAsFixed(2)}%'),
      ('币赞比', r.coinLikeRatio.toStringAsFixed(2)),
      ('收藏率', '${(r.favRatio * 100).toStringAsFixed(2)}%'),
      ('点赞率', '${(r.likeRatio * 100).toStringAsFixed(1)}%'),
      (
        '评赞比',
        r.hasReliableReplyRatio
            ? (r.replyLikeRatio >= 1
                  ? '${r.replyLikeRatio.toStringAsFixed(1)}x'
                  : '${(r.replyLikeRatio * 100).round()}%')
            : '-',
      ),
    ];
    return Row(
      spacing: 4,
      children: items
          .map(
            (e) => Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: const BorderRadius.all(Radius.circular(6)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Text(
                        e.$2,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        e.$1,
                        style: TextStyle(fontSize: 10.5, color: cs.outline),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDeepSection(
    BuildContext context,
    BbInspectEntry entry,
    BbDeepInspectData deep,
  ) {
    final cs = ColorScheme.of(context);
    final up = deep.up;
    final upBadges = <Widget>[];
    if (up != null) {
      if (up.isLowFanHighOutput) {
        upBadges.add(_buildChip(context, '低粉高产', BbSignalTone.warn));
      }
      if (up.archiveCount >= 5000) {
        upBadges.add(_buildChip(context, '超高产/译制', BbSignalTone.muted));
      } else if (up.archiveCount >= 2000 && entry.report.coinLikeRatio < 0.12) {
        upBadges.add(_buildChip(context, '量产/切片', BbSignalTone.warn));
      }
      if (up.archiveCount >= 10 && up.follower > 0) {
        final fpv = up.fansPerArchive;
        if (fpv >= 2000) {
          upBadges.add(
            _buildChip(
              context,
              '精品号(均粉${NumUtils.numFormat(fpv.round())})',
              BbSignalTone.good,
            ),
          );
        } else if (up.archiveCount >= 100 &&
            fpv < 30 &&
            entry.report.coinLikeRatio < 0.15) {
          upBadges.add(
            _buildChip(
              context,
              '量产号(均粉${fpv.round() < 1 ? 1 : fpv.round()})',
              BbSignalTone.warn,
            ),
          );
        }
      }
      if (up.follower > 0 &&
          up.follower < 5000 &&
          entry.detail.stat.view / up.follower >= 20 &&
          entry.report.coinLikeRatio < 0.05) {
        upBadges.add(_buildChip(context, '粉播背离(疑似投流)', BbSignalTone.warn));
      }
      if (up.signPromoHit.isNotEmpty) {
        upBadges.add(
          _buildChip(context, '签名引流:${up.signPromoHit}', BbSignalTone.warn),
        );
      }
    }

    final radarChips = <Widget>[];
    if (deep.commentsClosed) {
      radarChips.add(_buildChip(context, '评论区已关闭', BbSignalTone.danger));
    }
    if (deep.webSelection) {
      radarChips.add(_buildChip(context, 'UP精选控评', BbSignalTone.danger));
    }
    if (deep.commerceCount > 0) {
      radarChips.add(
        _buildChip(context, '评论带货(${deep.commerceCount})', BbSignalTone.danger),
      );
    }
    if (deep.debunkCount > 0) {
      radarChips.add(
        _buildChip(context, '热评打假(${deep.debunkCount})', BbSignalTone.danger),
      );
    }
    if (deep.adCount > 0) {
      radarChips.add(
        _buildChip(context, '提及软广(${deep.adCount})', BbSignalTone.warn),
      );
    }
    if (deep.aiCount > 0) {
      radarChips.add(
        _buildChip(context, '热评提及AI(${deep.aiCount})', BbSignalTone.warn),
      );
    }
    if (deep.topCommentOverthrowRatio >= 0.5) {
      radarChips.add(
        _buildChip(
          context,
          '热评反杀(${(deep.topCommentOverthrowRatio * 100).round()}%)',
          BbSignalTone.danger,
        ),
      );
    }
    if (deep.qualityNoteCount > 0) {
      radarChips.add(
        _buildChip(context, '优质笔记(${deep.qualityNoteCount})', BbSignalTone.good),
      );
    }
    if (deep.upReplyCount > 0) {
      radarChips.add(
        _buildChip(context, 'UP积极回复(${deep.upReplyCount})', BbSignalTone.good),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (deep.error != null) ...[
          _buildBannerBox(context, deep.error!, BbSignalTone.warn),
          const SizedBox(height: 8),
        ],
        if (up != null) ...[
          Text(
            'UP画像 · ${entry.detail.ownerName}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '粉丝 ${NumUtils.numFormat(up.follower)} · 投稿 ${up.archiveCount}'
            '${up.level > 0 ? ' · Lv${up.level}' : ''}'
            '${up.officialTitle.isNotEmpty ? ' · ${up.officialTitle}' : ''}',
            style: TextStyle(fontSize: 12, color: cs.onSurface),
          ),
          if (upBadges.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: upBadges),
          ],
          const SizedBox(height: 10),
        ],
        if (deep.tags.isNotEmpty) ...[
          Text(
            '隐藏标签',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: deep.tags.take(10).map((t) {
              final tone = t.kind == 'ai'
                  ? BbSignalTone.danger
                  : t.kind == 'warn'
                  ? BbSignalTone.warn
                  : BbSignalTone.muted;
              return _buildChip(context, '#${t.name}', tone);
            }).toList(),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          '热评排雷雷达',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 5),
        if (radarChips.isNotEmpty) ...[
          Wrap(spacing: 6, runSpacing: 6, children: radarChips),
          const SizedBox(height: 6),
        ],
        if (deep.comments.isEmpty)
          Text(
            deep.commentsClosed ? '评论区已关闭' : '暂无热评数据',
            style: TextStyle(fontSize: 12, color: cs.outline),
          )
        else
          ...deep.comments.take(3).map((c) {
            final warnTone = switch (c.warning?.kind) {
              BbCommentWarningKind.commerce ||
              BbCommentWarningKind.debunk => BbSignalTone.danger,
              BbCommentWarningKind.ai ||
              BbCommentWarningKind.ad ||
              BbCommentWarningKind.warning => BbSignalTone.warn,
              BbCommentWarningKind.greenlight => BbSignalTone.good,
              _ => BbSignalTone.muted,
            };
            final colors = _signalColors(context, warnTone);
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.bg,
                  borderRadius: const BorderRadius.all(Radius.circular(6)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (c.isPinned)
                            const Padding(
                              padding: EdgeInsets.only(right: 4),
                              child: Text(
                                '[置顶]',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          if (c.warning != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 5),
                              child: Text(
                                '[${c.warning!.label}]',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: colors.fg,
                                ),
                              ),
                            ),
                          Expanded(
                            child: Text(
                              c.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.outline,
                              ),
                            ),
                          ),
                          Text(
                            '👍 ${NumUtils.numFormat(c.likes)}',
                            style: TextStyle(fontSize: 11, color: cs.outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        c.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, height: 1.35),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildChip(BuildContext context, String text, BbSignalTone tone) {
    final colors = _signalColors(context, tone);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: const BorderRadius.all(Radius.circular(5)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: colors.fg,
          ),
        ),
      ),
    );
  }

  Widget _buildBannerBox(
    BuildContext context,
    String text,
    BbSignalTone tone,
  ) {
    final colors = _signalColors(context, tone);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: const BorderRadius.all(Radius.circular(6)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(
          text,
          style: TextStyle(fontSize: 11.5, color: colors.fg),
        ),
      ),
    );
  }
}

/// Compact floating pill anchored at bottom-right of RcmdPage (0 feed height consumed).
class BbFoldedFloatingPill extends StatelessWidget {
  final void Function(BbFoldedItem item) onRestore;

  const BbFoldedFloatingPill({
    super.key,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);
    final isDark = cs.brightness == Brightness.dark;
    final fgColor = isDark ? cs.onSurfaceVariant : const Color(0xFF61666D);
    return ValueListenableBuilder<List<BbFoldedItem>>(
      valueListenable: BbInspectService.instance.foldedItems,
      builder: (context, items, _) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Material(
          elevation: 1,
          shadowColor: Colors.black26,
          color: isDark
              ? cs.surfaceContainerHigh.withValues(alpha: 0.8)
              : Colors.white.withValues(alpha: 0.86),
          shape: StadiumBorder(
            side: BorderSide(
              color: isDark
                  ? cs.outline.withValues(alpha: 0.22)
                  : const Color(0xFFDCDFE4),
              width: 0.6,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showFoldedSheet(context, onRestore),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_alt_outlined,
                    size: 12,
                    color: cs.primary,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '筛除 ${items.length}',
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                      color: fgColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showFoldedSheet(
    BuildContext context,
    void Function(BbFoldedItem item) onRestore,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        final cs = ColorScheme.of(ctx);
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
            ),
            child: ValueListenableBuilder<List<BbFoldedItem>>(
              valueListenable: BbInspectService.instance.foldedItems,
              builder: (ctx, items, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Text(
                            '已自动筛除 (${items.length})',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          if (items.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                BbInspectService.instance.clearFolded();
                                Navigator.of(ctx).pop();
                              },
                              child: const Text('清空记录'),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('暂无筛除记录'),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (ctx, idx) {
                            final item = items[idx];
                            return ListTile(
                              dense: true,
                              title: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                              subtitle: Text(
                                '${item.reason} · V2 ${item.score}分 · ${item.author}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: cs.outline,
                                ),
                              ),
                              trailing: TextButton(
                                onPressed: () {
                                  final restored = BbInspectService.instance
                                      .restoreFolded(item.bvid);
                                  if (restored != null) {
                                    onRestore(restored);
                                    SmartDialog.showToast('已放行并恢复到推荐顶部');
                                  }
                                },
                                child: const Text('放行'),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
