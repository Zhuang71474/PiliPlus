import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:PiliPlus/bb_pro/quality_analyzer.dart';
import 'package:PiliPlus/bb_pro/v2_scoring.dart';
import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/http/reply.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;

class BbVideoDetailLite {
  final String bvid;
  final int aid;
  final int mid;
  final String ownerName;
  final String title;
  final String desc;
  final String dynamicText;
  final String tname;
  final int? tid;
  final String tnameV2;
  final int? tidV2;
  final String argueMsg;
  final String honorText;
  final int copyright;
  final int durationSec;
  final int pubdateSec;
  final int width;
  final int height;
  final int pageCount;
  final bool isCoCreation;
  final bool isUpowerExclusive;
  final bool hasSeason;
  final bool hasSubtitle;
  final BbEngagementStat stat;

  const BbVideoDetailLite({
    required this.bvid,
    required this.aid,
    required this.mid,
    required this.ownerName,
    required this.title,
    required this.desc,
    required this.dynamicText,
    required this.tname,
    required this.tid,
    required this.tnameV2,
    required this.tidV2,
    required this.argueMsg,
    required this.honorText,
    required this.copyright,
    required this.durationSec,
    required this.pubdateSec,
    required this.width,
    required this.height,
    required this.pageCount,
    required this.isCoCreation,
    required this.isUpowerExclusive,
    required this.hasSeason,
    required this.hasSubtitle,
    required this.stat,
  });

  factory BbVideoDetailLite.fromViewJson(Map<String, dynamic> d) {
    final statMap = d['stat'] is Map
        ? d['stat'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final ownerMap = d['owner'] is Map
        ? d['owner'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final dimMap = d['dimension'] is Map
        ? d['dimension'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final argueMap = d['argue_info'] is Map
        ? d['argue_info'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final honorReply = d['honor_reply'];
    String honorText = '';
    if (honorReply is Map && honorReply['honor'] is List) {
      final list = honorReply['honor'] as List;
      if (list.isNotEmpty && list.first is Map) {
        honorText = ((list.first as Map)['desc'] ?? '').toString();
      }
    }
    final pages = d['pages'];
    final staff = d['staff'];
    final subtitle = d['subtitle'];
    final hasSubtitle =
        subtitle is Map &&
        subtitle['list'] is List &&
        (subtitle['list'] as List).isNotEmpty;

    int toInt(dynamic v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse('${v ?? ''}') ?? 0;
    }

    int? toNullableInt(dynamic v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse('${v ?? ''}');
    }

    final rotated = toInt(dimMap['rotate']) == 1;
    final rawW = toInt(dimMap['width']);
    final rawH = toInt(dimMap['height']);

    return BbVideoDetailLite(
      bvid: (d['bvid'] ?? '').toString(),
      aid: toInt(d['aid']),
      mid: toInt(ownerMap['mid']),
      ownerName: (ownerMap['name'] ?? '').toString(),
      title: (d['title'] ?? '').toString(),
      desc: (d['desc'] ?? '').toString(),
      dynamicText: (d['dynamic'] ?? '').toString(),
      tname: (d['tname'] ?? '').toString(),
      tid: toNullableInt(d['tid']),
      tnameV2: (d['tname_v2'] ?? '').toString(),
      tidV2: toNullableInt(d['tid_v2']),
      argueMsg: (argueMap['argue_msg'] ?? '').toString(),
      honorText: honorText,
      copyright: toInt(d['copyright']),
      durationSec: toInt(d['duration']),
      pubdateSec: toInt(d['pubdate']),
      width: rotated ? rawH : rawW,
      height: rotated ? rawW : rawH,
      pageCount: pages is List && pages.isNotEmpty ? pages.length : 1,
      isCoCreation: staff is List && staff.length > 1,
      isUpowerExclusive: d['is_upower_exclusive'] == true,
      hasSeason: d['ugc_season'] != null,
      hasSubtitle: hasSubtitle,
      stat: BbEngagementStat(
        view: toInt(statMap['view']),
        like: toInt(statMap['like']),
        coin: toInt(statMap['coin']),
        favorite: toInt(statMap['favorite']),
        danmaku: toInt(statMap['danmaku']),
        reply: toInt(statMap['reply']),
        share: toInt(statMap['share']),
        hasCoin: statMap['coin'] != null,
        hasFavorite: statMap['favorite'] != null,
        hasReply: statMap['reply'] != null,
        hasShare: statMap['share'] != null,
      ),
    );
  }

  factory BbVideoDetailLite.fromVideoDetailData(VideoDetailData d) {
    final s = d.stat;
    return BbVideoDetailLite(
      bvid: d.bvid ?? '',
      aid: d.aid ?? 0,
      mid: d.owner?.mid ?? 0,
      ownerName: d.owner?.name ?? '',
      title: d.title ?? '',
      desc: d.desc ?? '',
      dynamicText: d.dynamicText ?? '',
      tname: d.tname ?? '',
      tid: d.tid,
      tnameV2: d.tnameV2 ?? '',
      tidV2: d.tidV2,
      argueMsg: d.argueInfo?.argueMsg ?? '',
      honorText: d.honorText ?? '',
      copyright: d.copyright ?? 0,
      durationSec: d.duration ?? 0,
      pubdateSec: d.pubdate ?? 0,
      width: d.dimension?.width ?? 0,
      height: d.dimension?.height ?? 0,
      pageCount: d.pages?.length ?? 1,
      isCoCreation: (d.staff?.length ?? 0) > 1,
      isUpowerExclusive: d.isUpowerExclusive ?? false,
      hasSeason: d.hasSeason,
      hasSubtitle: d.hasSubtitle ?? false,
      stat: BbEngagementStat(
        view: s?.view ?? 0,
        like: s?.like ?? 0,
        coin: s != null ? s.coin.toInt() : 0,
        favorite: s?.favorite ?? 0,
        danmaku: s?.danmaku ?? 0,
        reply: s?.reply ?? 0,
        share: s?.share ?? 0,
        hasCoin: s != null,
        hasFavorite: s != null,
        hasReply: s?.reply != null,
        hasShare: s?.share != null,
      ),
    );
  }
}

class BbInspectEntry {
  final BbVideoDetailLite detail;
  final BbEngagementReport report;
  final V2ScoreResult v2;
  final BbCompactSummary summary;
  final DateTime fetchedAt;

  const BbInspectEntry({
    required this.detail,
    required this.report,
    required this.v2,
    required this.summary,
    required this.fetchedAt,
  });
}

enum BbInspectStatus {
  idle,
  loading,
  ready,
  cooldown,
  error,
}

class BbInspectState {
  final BbInspectStatus status;
  final BbInspectEntry? entry;
  final String? error;

  const BbInspectState({
    required this.status,
    this.entry,
    this.error,
  });

  static const BbInspectState idle = BbInspectState(
    status: BbInspectStatus.idle,
  );
  static const BbInspectState loading = BbInspectState(
    status: BbInspectStatus.loading,
  );
  static const BbInspectState cooldown = BbInspectState(
    status: BbInspectStatus.cooldown,
  );
}

class BbUpProfile {
  final int follower;
  final int archiveCount;
  final int level;
  final String officialTitle;
  final String sign;
  final String signPromoHit;
  final bool isLowFanHighOutput;

  const BbUpProfile({
    required this.follower,
    required this.archiveCount,
    required this.level,
    required this.officialTitle,
    required this.sign,
    required this.signPromoHit,
    required this.isLowFanHighOutput,
  });

  double get fansPerArchive =>
      archiveCount > 0 ? follower / archiveCount : 0.0;
}

class BbHiddenTag {
  final String name;
  final String kind; // 'ai' | 'warn' | ''

  const BbHiddenTag({
    required this.name,
    required this.kind,
  });
}

class BbDeepCommentItem {
  final String author;
  final String message;
  final int likes;
  final bool isPinned;
  final bool isUpReply;
  final BbCommentWarning? warning;

  const BbDeepCommentItem({
    required this.author,
    required this.message,
    required this.likes,
    required this.isPinned,
    required this.isUpReply,
    this.warning,
  });
}

class BbDeepInspectData {
  final BbUpProfile? up;
  final List<BbHiddenTag> tags;
  final List<BbDeepCommentItem> comments;
  final bool commentsClosed;
  final bool webSelection;
  final int commerceCount;
  final int aiCount;
  final int adCount;
  final int debunkCount;
  final int warnCount;
  final int qualityNoteCount;
  final int genericPraiseCount;
  final int upReplyCount;
  final double topCommentOverthrowRatio;
  final String? error;

  const BbDeepInspectData({
    this.up,
    this.tags = const [],
    this.comments = const [],
    this.commentsClosed = false,
    this.webSelection = false,
    this.commerceCount = 0,
    this.aiCount = 0,
    this.adCount = 0,
    this.debunkCount = 0,
    this.warnCount = 0,
    this.qualityNoteCount = 0,
    this.genericPraiseCount = 0,
    this.upReplyCount = 0,
    this.topCommentOverthrowRatio = 0.0,
    this.error,
  });
}

class BbFoldedItem {
  final String bvid;
  final String title;
  final String author;
  final int mid;
  final String reason;
  final int score;
  final dynamic rawItem;

  const BbFoldedItem({
    required this.bvid,
    required this.title,
    required this.author,
    required this.mid,
    required this.reason,
    required this.score,
    required this.rawItem,
  });
}

class _BbChannel {
  final ValueNotifier<BbInspectState> notifier;
  int refCount = 1;

  _BbChannel(this.notifier);
}

class BbInspectService {
  BbInspectService._();
  static final BbInspectService instance = BbInspectService._();

  static const int _maxCacheEntries = 200;
  static const int _maxDeepCacheEntries = 60;
  static const int _maxConcurrency = 2;
  static const int _minSpacingMs = 340;
  static const int _jitterMs = 160;
  static const Duration _cooldownDuration = Duration(minutes: 2);

  final LinkedHashMap<String, BbInspectEntry> _cache =
      LinkedHashMap<String, BbInspectEntry>();
  final LinkedHashMap<String, BbDeepInspectData> _deepCache =
      LinkedHashMap<String, BbDeepInspectData>();
  final Map<String, _BbChannel> _channels = <String, _BbChannel>{};
  final Queue<String> _queue = Queue<String>();
  final Set<String> _queuedSet = <String>{};
  final Set<String> _inFlight = <String>{};
  final math.Random _rng = math.Random();

  int _activeCount = 0;
  DateTime _lastLaunchAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _cooldownUntil = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _pumpTimer;

  /// Session auto-folded items for one-tap restore.
  final ValueNotifier<List<BbFoldedItem>> foldedItems =
      ValueNotifier<List<BbFoldedItem>>(const []);
  final Set<String> restoredBvids = <String>{};

  bool get isInCooldown => DateTime.now().isBefore(_cooldownUntil);

  int get cooldownRemainingSec {
    final diff = _cooldownUntil.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  BbInspectEntry? getCached(String bvid) {
    final entry = _cache.remove(bvid);
    if (entry != null) {
      _cache[bvid] = entry;
    }
    return entry;
  }

  void _putCache(String bvid, BbInspectEntry entry) {
    _cache
      ..remove(bvid)
      ..[bvid] = entry;
    while (_cache.length > _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
  }

  void _putDeepCache(String bvid, BbDeepInspectData data) {
    _deepCache
      ..remove(bvid)
      ..[bvid] = data;
    while (_deepCache.length > _maxDeepCacheEntries) {
      _deepCache.remove(_deepCache.keys.first);
    }
  }

  BbInspectEntry analyzeDetailLite(BbVideoDetailLite detail) {
    final report = analyzeEngagementQuality(
      detail.stat,
      BbEngagementMeta(
        title: detail.title,
        desc: detail.desc,
        dynamicText: detail.dynamicText,
        tags: detail.tname.isNotEmpty ? detail.tname : detail.tnameV2,
        tname: detail.tname,
        tid: detail.tid,
        tnameV2: detail.tnameV2,
        tidV2: detail.tidV2,
        argueMsg: detail.argueMsg,
        honorText: detail.honorText,
        copyright: detail.copyright,
        durationSec: detail.durationSec,
        width: detail.width,
        height: detail.height,
        pageCount: detail.pageCount,
        isCoCreation: detail.isCoCreation,
        isUpowerExclusive: detail.isUpowerExclusive,
        hasSeason: detail.hasSeason,
        hasSubtitle: detail.hasSubtitle,
        pubdateSec: detail.pubdateSec,
        uid: detail.mid > 0 ? '${detail.mid}' : '',
      ),
    );
    final v2 = scoreVideoV2(
      V2ScoreInput(
        view: detail.stat.view,
        like: detail.stat.like,
        coin: detail.stat.coin,
        favorite: detail.stat.favorite,
        reply: detail.stat.reply,
        share: detail.stat.share,
        durationSec: detail.durationSec,
        pubdate: detail.pubdateSec,
        tname: detail.tname,
        tid: detail.tid,
        tnameV2: detail.tnameV2,
        tidV2: detail.tidV2,
        title: detail.title,
        desc: detail.desc,
      ),
    );
    final summary = buildCompactSummary(report, v2);
    final entry = BbInspectEntry(
      detail: detail,
      report: report,
      v2: v2,
      summary: summary,
      fetchedAt: DateTime.now(),
    );
    if (detail.bvid.isNotEmpty) {
      _putCache(detail.bvid, entry);
    }
    return entry;
  }

  /// Zero-extra-request playback page analysis directly from PiliPlus VideoDetailData.
  BbInspectEntry? analyzeVideoDetailData(VideoDetailData data) {
    final bvid = data.bvid;
    if (bvid == null || bvid.isEmpty || (data.stat?.view ?? 0) <= 0) {
      return null;
    }
    final lite = BbVideoDetailLite.fromVideoDetailData(data);
    return analyzeDetailLite(lite);
  }

  ValueNotifier<BbInspectState> acquireNotifier(String bvid) {
    final existing = _channels[bvid];
    if (existing != null) {
      existing.refCount++;
      final cached = getCached(bvid);
      if (cached != null && existing.notifier.value.status != BbInspectStatus.ready) {
        existing.notifier.value = BbInspectState(
          status: BbInspectStatus.ready,
          entry: cached,
        );
      }
      return existing.notifier;
    }
    final cached = getCached(bvid);
    final initial = cached != null
        ? BbInspectState(status: BbInspectStatus.ready, entry: cached)
        : isInCooldown
        ? BbInspectState.cooldown
        : BbInspectState.idle;
    final channel = _BbChannel(ValueNotifier<BbInspectState>(initial));
    _channels[bvid] = channel;
    return channel.notifier;
  }

  void releaseNotifier(String bvid) {
    final channel = _channels[bvid];
    if (channel == null) return;
    channel.refCount--;
    if (channel.refCount <= 0) {
      _channels.remove(bvid);
      _removeFromQueue(bvid);
      channel.notifier.dispose();
    }
  }

  void scheduleInspect(String bvid) {
    if (bvid.isEmpty) return;
    final cached = getCached(bvid);
    if (cached != null) {
      _notifyChannel(
        bvid,
        BbInspectState(status: BbInspectStatus.ready, entry: cached),
      );
      return;
    }
    if (isInCooldown) {
      _notifyChannel(bvid, BbInspectState.cooldown);
      return;
    }
    if (_inFlight.contains(bvid) || _queuedSet.contains(bvid)) {
      return;
    }
    _queuedSet.add(bvid);
    _queue.addLast(bvid);
    _notifyChannel(bvid, BbInspectState.loading);
    _pumpQueue();
  }

  void _removeFromQueue(String bvid) {
    if (_queuedSet.remove(bvid)) {
      _queue.remove(bvid);
    }
  }

  void _notifyChannel(String bvid, BbInspectState state) {
    final channel = _channels[bvid];
    if (channel != null) {
      channel.notifier.value = state;
    }
  }

  void _triggerCooldown() {
    _cooldownUntil = DateTime.now().add(_cooldownDuration);
    while (_queue.isNotEmpty) {
      final bvid = _queue.removeFirst();
      _queuedSet.remove(bvid);
      _notifyChannel(bvid, BbInspectState.cooldown);
    }
    _pumpTimer?.cancel();
    _pumpTimer = null;
  }

  void _pumpQueue() {
    if (isInCooldown) {
      _triggerCooldown();
      return;
    }
    if (_activeCount >= _maxConcurrency || _queue.isEmpty) return;

    final now = DateTime.now();
    final waitMs =
        (_minSpacingMs + _rng.nextInt(_jitterMs)) -
        now.difference(_lastLaunchAt).inMilliseconds;
    if (waitMs > 0) {
      _pumpTimer ??= Timer(Duration(milliseconds: waitMs), () {
        _pumpTimer = null;
        _pumpQueue();
      });
      return;
    }

    final bvid = _queue.removeFirst();
    _queuedSet.remove(bvid);
    if (!_channels.containsKey(bvid)) {
      // Card scrolled off-screen before its turn; skip network call.
      _pumpQueue();
      return;
    }

    _activeCount++;
    _inFlight.add(bvid);
    _lastLaunchAt = DateTime.now();
    _fetchAndStore(bvid).whenComplete(() {
      _activeCount = math.max(0, _activeCount - 1);
      _inFlight.remove(bvid);
      _pumpQueue();
    });

    if (_activeCount < _maxConcurrency && _queue.isNotEmpty) {
      _pumpQueue();
    }
  }

  Options _anonOptions() => Options(
    extra: {'account': AnonymousAccount()},
    receiveTimeout: const Duration(seconds: 8),
    sendTimeout: const Duration(seconds: 8),
  );

  Future<BbInspectEntry?> fetchDetailNow(String bvid) async {
    final cached = getCached(bvid);
    if (cached != null) return cached;
    if (isInCooldown) return null;
    return _fetchAndStore(bvid);
  }

  Future<BbInspectEntry?> _fetchAndStore(String bvid) async {
    try {
      final res = await Request().get(
        '/x/web-interface/view',
        queryParameters: {'bvid': bvid},
        options: _anonOptions(),
      );
      final body = res.data;
      if (body is! Map) {
        _notifyChannel(
          bvid,
          const BbInspectState(status: BbInspectStatus.error, error: '返回格式异常'),
        );
        return null;
      }
      final code = body['code'];
      if (code == -412 || code == -352) {
        _triggerCooldown();
        _notifyChannel(bvid, BbInspectState.cooldown);
        return null;
      }
      if (code != 0 || body['data'] is! Map) {
        _notifyChannel(
          bvid,
          BbInspectState(
            status: BbInspectStatus.error,
            error: '${body['message'] ?? '查询失败'}',
          ),
        );
        return null;
      }
      final lite = BbVideoDetailLite.fromViewJson(
        Map<String, dynamic>.from(body['data'] as Map),
      );
      final entry = analyzeDetailLite(lite);
      _notifyChannel(
        bvid,
        BbInspectState(status: BbInspectStatus.ready, entry: entry),
      );
      return entry;
    } on DioException catch (e) {
      if (e.response?.statusCode == 412) {
        _triggerCooldown();
        _notifyChannel(bvid, BbInspectState.cooldown);
      } else {
        _notifyChannel(
          bvid,
          const BbInspectState(status: BbInspectStatus.error, error: '网络超时'),
        );
      }
      return null;
    } catch (_) {
      _notifyChannel(
        bvid,
        const BbInspectState(status: BbInspectStatus.error, error: '验货失败'),
      );
      return null;
    }
  }

  /// On-demand deep inspect (only called when user opens Deep Inspect BottomSheet).
  Future<BbDeepInspectData> fetchDeepInspect(BbVideoDetailLite detail) async {
    final cached = _deepCache.remove(detail.bvid);
    if (cached != null) {
      _deepCache[detail.bvid] = cached;
      return cached;
    }
    if (isInCooldown) {
      return BbDeepInspectData(
        error: '风控冷却中（剩余 ${cooldownRemainingSec}s）',
      );
    }

    final results = await Future.wait<dynamic>([
      _fetchUpProfile(detail.mid),
      _fetchHiddenTags(detail.bvid, detail.title),
      _fetchHotComments(detail.aid, detail.mid, detail.stat.like),
    ]);

    final up = results[0] as BbUpProfile?;
    final tags = results[1] as List<BbHiddenTag>;
    final commentRes = results[2] as _BbCommentFetchResult;

    final data = BbDeepInspectData(
      up: up,
      tags: tags,
      comments: commentRes.comments,
      commentsClosed: commentRes.closed,
      webSelection: commentRes.webSelection,
      commerceCount: commentRes.commerceCount,
      aiCount: commentRes.aiCount,
      adCount: commentRes.adCount,
      debunkCount: commentRes.debunkCount,
      warnCount: commentRes.warnCount,
      qualityNoteCount: commentRes.qualityNoteCount,
      genericPraiseCount: commentRes.genericPraiseCount,
      upReplyCount: commentRes.upReplyCount,
      topCommentOverthrowRatio: commentRes.overthrowRatio,
      error: commentRes.error,
    );
    _putDeepCache(detail.bvid, data);
    return data;
  }

  Future<BbUpProfile?> _fetchUpProfile(int mid) async {
    if (mid <= 0) return null;
    try {
      final res = await Request().get(
        Api.memberCardInfo,
        queryParameters: {'mid': mid, 'photo': false},
        options: _anonOptions(),
      );
      final body = res.data;
      if (body is! Map || body['code'] != 0 || body['data'] is! Map) {
        return null;
      }
      final data = body['data'] as Map;
      final card = data['card'] is Map ? data['card'] as Map : const {};
      final follower =
          (data['follower'] as num?)?.toInt() ??
          (card['fans'] as num?)?.toInt() ??
          0;
      final archiveCount = (data['archive_count'] as num?)?.toInt() ?? 0;
      final levelInfo = card['level_info'];
      final level = levelInfo is Map
          ? ((levelInfo['current_level'] as num?)?.toInt() ?? 0)
          : 0;
      final official = card['Official'];
      final officialTitle = official is Map
          ? (official['title'] ?? '').toString().trim()
          : '';
      final sign = (card['sign'] ?? '').toString().trim();
      final signPromoHit = detectLeadGenPromoText(sign);
      final isLowFanHighOutput =
          follower > 0 && follower < 2000 && archiveCount >= 50;
      return BbUpProfile(
        follower: follower,
        archiveCount: archiveCount,
        level: level,
        officialTitle: officialTitle,
        sign: sign.length > 90 ? sign.substring(0, 90) : sign,
        signPromoHit: signPromoHit,
        isLowFanHighOutput: isLowFanHighOutput,
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<BbHiddenTag>> _fetchHiddenTags(String bvid, String title) async {
    if (bvid.isEmpty) return const [];
    try {
      final res = await Request().get(
        Api.videoTags,
        queryParameters: {'bvid': bvid},
        options: _anonOptions(),
      );
      final body = res.data;
      if (body is! Map || body['code'] != 0 || body['data'] is! List) {
        return const [];
      }
      final out = <BbHiddenTag>[];
      for (final raw in (body['data'] as List).take(12)) {
        if (raw is! Map) continue;
        final name = (raw['tag_name'] ?? '').toString().trim();
        if (name.isEmpty) continue;
        out.add(
          BbHiddenTag(name: name, kind: classifyHiddenTag(name, title)),
        );
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  Future<_BbCommentFetchResult> _fetchHotComments(
    int aid,
    int upMid,
    int videoLike,
  ) async {
    if (aid <= 0) return const _BbCommentFetchResult();
    try {
      final res = await Request().get(
        '${Api.replyList}/main',
        queryParameters: {
          'oid': aid,
          'type': 1,
          'mode': 3,
          'pagination_str': '{"offset":""}',
        },
        options: ReplyHttp.options,
      );
      final body = res.data;
      if (body is! Map) return const _BbCommentFetchResult();
      final code = body['code'];
      if (code == 12002 || code == 12061) {
        return const _BbCommentFetchResult(closed: true);
      }
      if (code == -412 || code == -352) {
        _triggerCooldown();
        return const _BbCommentFetchResult(error: '热评接口触发风控');
      }
      if (code != 0 || body['data'] is! Map) {
        return const _BbCommentFetchResult();
      }
      final data = body['data'] as Map;
      final control = data['control'];
      final webSelection = control is Map && control['web_selection'] == true;

      final rawItems = <(Map, bool)>[];
      final topReplies = data['top_replies'];
      if (topReplies is List) {
        for (final r in topReplies) {
          if (r is Map) rawItems.add((r, true));
        }
      }
      final replies = data['replies'];
      if (replies is List) {
        for (final r in replies.take(15)) {
          if (r is Map) rawItems.add((r, false));
        }
      }

      int commerceCount = 0;
      int aiCount = 0;
      int adCount = 0;
      int debunkCount = 0;
      int warnCount = 0;
      int qualityNoteCount = 0;
      int genericPraiseCount = 0;
      int upReplyCount = 0;
      int maxTopLike = 0;
      final parsed = <BbDeepCommentItem>[];

      for (final (item, isPinned) in rawItems) {
        final content = item['content'];
        final message = content is Map
            ? (content['message'] ?? '').toString().trim()
            : '';
        final jumpUrlRaw = content is Map ? content['jump_url'] : null;
        final jumpUrl = jumpUrlRaw is Map
            ? Map<String, dynamic>.from(jumpUrlRaw)
            : null;
        final member = item['member'];
        final author = member is Map
            ? (member['uname'] ?? '').toString()
            : '';
        final mid = (item['mid'] as num?)?.toInt() ?? 0;
        final likes = (item['like'] as num?)?.toInt() ?? 0;
        if (likes > maxTopLike && !isPinned) maxTopLike = likes;

        final upAction = item['up_action'];
        final isUpReply =
            (upMid > 0 && mid == upMid) ||
            (upAction is Map && upAction['reply'] == true);
        if (isUpReply) upReplyCount++;

        final warning = classifyCommentWarning(message, jumpUrl);
        if (warning != null) {
          switch (warning.kind) {
            case BbCommentWarningKind.commerce:
              commerceCount++;
            case BbCommentWarningKind.ai:
              aiCount++;
            case BbCommentWarningKind.ad:
              adCount++;
            case BbCommentWarningKind.debunk:
              debunkCount++;
            case BbCommentWarningKind.warning:
              warnCount++;
            case BbCommentWarningKind.greenlight:
              qualityNoteCount++;
            case BbCommentWarningKind.summary:
              break;
          }
        }
        if (isGenericPraiseComment(message)) genericPraiseCount++;

        parsed.add(
          BbDeepCommentItem(
            author: author,
            message: message,
            likes: likes,
            isPinned: isPinned,
            isUpReply: isUpReply,
            warning: warning,
          ),
        );
      }

      parsed.sort((a, b) {
        final pa = _commentSortPriority(a);
        final pb = _commentSortPriority(b);
        if (pa != pb) return pb.compareTo(pa);
        return b.likes.compareTo(a.likes);
      });

      final overthrowRatio =
          videoLike >= 100 && maxTopLike >= 100 ? maxTopLike / videoLike : 0.0;

      return _BbCommentFetchResult(
        comments: parsed,
        webSelection: webSelection,
        commerceCount: commerceCount,
        aiCount: aiCount,
        adCount: adCount,
        debunkCount: debunkCount,
        warnCount: warnCount,
        qualityNoteCount: qualityNoteCount,
        genericPraiseCount: genericPraiseCount,
        upReplyCount: upReplyCount,
        overthrowRatio: overthrowRatio,
      );
    } catch (_) {
      return const _BbCommentFetchResult();
    }
  }

  int _commentSortPriority(BbDeepCommentItem c) {
    if (c.isPinned) return 3;
    final kind = c.warning?.kind;
    if (kind == BbCommentWarningKind.commerce ||
        kind == BbCommentWarningKind.debunk ||
        kind == BbCommentWarningKind.ai ||
        kind == BbCommentWarningKind.ad ||
        kind == BbCommentWarningKind.warning) {
      return 2;
    }
    if (kind == BbCommentWarningKind.greenlight) return 1;
    return 0;
  }

  void recordFolded(BbFoldedItem item) {
    final cur = foldedItems.value;
    if (cur.any((e) => e.bvid == item.bvid)) return;
    final next = <BbFoldedItem>[item, ...cur];
    if (next.length > 100) {
      next.removeRange(100, next.length);
    }
    foldedItems.value = List<BbFoldedItem>.unmodifiable(next);
  }

  BbFoldedItem? restoreFolded(String bvid) {
    restoredBvids.add(bvid);
    final cur = foldedItems.value;
    final idx = cur.indexWhere((e) => e.bvid == bvid);
    if (idx < 0) return null;
    final item = cur[idx];
    final next = List<BbFoldedItem>.from(cur)..removeAt(idx);
    foldedItems.value = List<BbFoldedItem>.unmodifiable(next);
    return item;
  }

  void clearFolded() {
    foldedItems.value = const [];
  }
}

class _BbCommentFetchResult {
  final List<BbDeepCommentItem> comments;
  final bool closed;
  final bool webSelection;
  final int commerceCount;
  final int aiCount;
  final int adCount;
  final int debunkCount;
  final int warnCount;
  final int qualityNoteCount;
  final int genericPraiseCount;
  final int upReplyCount;
  final double overthrowRatio;
  final String? error;

  const _BbCommentFetchResult({
    this.comments = const [],
    this.closed = false,
    this.webSelection = false,
    this.commerceCount = 0,
    this.aiCount = 0,
    this.adCount = 0,
    this.debunkCount = 0,
    this.warnCount = 0,
    this.qualityNoteCount = 0,
    this.genericPraiseCount = 0,
    this.upReplyCount = 0,
    this.overthrowRatio = 0.0,
    this.error,
  });
}
