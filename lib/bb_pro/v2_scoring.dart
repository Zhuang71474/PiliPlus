import 'dart:math' as math;

import 'package:PiliPlus/bb_pro/v2_partition_tables.dart';

const String v2ModelVersion = 'v2';
const double v2Intercept = 59.218781618694265;
const double v2ZClip = 6.0;
const double v2WilsonZ = 1.96;
const double v2WilsonNewHours = 24.0;
const double descAigcPenalty = 12.0;
const double shortTemplateTalkPenalty = 5.0;

const List<String> v2FeatureOrder = [
  'coin_rate',
  'fav_rate',
  'coin_like_ratio',
  'reply_like_ratio',
  'like_rate',
  'share_rate',
  'log1p_view',
  'quality_note',
  'log1p_fav_like',
  'log1p_duration_sec',
];

const Map<String, double> v2Weights = {
  'coin_rate': 1.0609706809048192,
  'fav_rate': -0.5874693225256176,
  'coin_like_ratio': 4.000000000000001,
  'reply_like_ratio': -1.1137709772774855,
  'like_rate': -0.15532847260770685,
  'share_rate': -0.21471039421471275,
  'log1p_view': 1.7816878159424778,
  'quality_note': -0.47459905471722325,
  'log1p_fav_like': -0.9999999999999998,
  'log1p_duration_sec': 4.000000000000001,
};

class V2NormStat {
  final List<double> mean;
  final List<double> scale;

  const V2NormStat({
    required this.mean,
    required this.scale,
  });
}

const Map<String, V2NormStat> v2NormStats = {
  'global': V2NormStat(
    mean: [
      0.00541735008089682,
      0.025568908424318162,
      0.1360632640904952,
      0.15060636246448877,
      0.04007723657559348,
      0.004284698357818949,
      10.91807956731006,
      0.013422818791946308,
      0.46246117127527353,
      6.06735030833494,
    ],
    scale: [
      0.008697457603058636,
      0.03317478105133496,
      0.09589209316938888,
      0.14654406109003962,
      0.03203691057393016,
      0.005242196030452498,
      2.104254803990786,
      0.11507669932538453,
      0.34848975092106815,
      0.759045985710938,
    ],
  ),
  'knowledge': V2NormStat(
    mean: [
      0.005535883957354589,
      0.040025225477981145,
      0.1379278111739204,
      0.1296642428280181,
      0.04599328006648219,
      0.005401386231430697,
      10.871623162569906,
      0.013422818791946308,
      0.5871567333596334,
      6.235869040363477,
    ],
    scale: [
      0.005989481436770045,
      0.042826154750481314,
      0.09174881903456365,
      0.11921620777363333,
      0.02559438227764118,
      0.004870811343741467,
      2.0442149571147716,
      0.11507669932538453,
      0.35414616381177394,
      0.8259635139511295,
    ],
  ),
  'tech_commentary': V2NormStat(
    mean: [
      0.0031642554040396177,
      0.02835773813833607,
      0.17733665464091242,
      0.23563900059917497,
      0.021826483926408128,
      0.004102483119346946,
      7.8101191091904845,
      0.013422818791946308,
      0.7513481926027407,
      5.794214841307146,
    ],
    scale: [
      0.003245625134507843,
      0.02272435081290574,
      0.12961696688350535,
      0.22427102282270098,
      0.010839977403722207,
      0.00324222761409263,
      1.586685956231521,
      0.11507669932538453,
      0.4164041082908075,
      0.813184885870386,
    ],
  ),
  'entertainment': V2NormStat(
    mean: [
      0.005687126771575191,
      0.014538260611174603,
      0.13190208803048314,
      0.1716880938367184,
      0.03756318560829303,
      0.0038295722725727043,
      11.100104359155377,
      0.013422818791946308,
      0.3374157415804801,
      5.996438776529709,
    ],
    scale: [
      0.011231517282158973,
      0.020019867796590412,
      0.08728430240240159,
      0.1558305574769443,
      0.038763306662426715,
      0.005953169485534137,
      1.9224906748334536,
      0.11507669932538453,
      0.27098958917828453,
      0.6958749913575047,
    ],
  ),
};

abstract final class V2RiskRules {
  static const List<String> massTagPrefixes = [
    '超高产/译制',
    '量产/切片',
    '量产号',
    '低粉高产',
  ];
  static const List<String> promoTagPrefixes = [
    '评论带货/引流',
    '置顶带货/引流',
    '签名引流',
    '置顶引流',
    '简介引流',
    '热评软广/卖课',
  ];
  static const List<String> fanViewTagPrefixes = ['粉播背离'];
  static const List<String> hardRiskTagPrefixes = [
    '热评反杀',
    '热评打假/勘误',
    '热评AI/搬运',
    'UP精选控评',
    '疑似夸夸水军',
  ];
  static const List<String> strongPromoTagPrefixes = [
    '评论带货/引流',
    '签名引流',
    '置顶引流',
    '热评软广/卖课',
    '简介引流',
    '置顶带货/引流',
  ];

  static const int minEvidenceView = 1000;
  static const int minEvidenceLike = 30;
  static const double highEngagementFavRate = 0.015;
  static const double highEngagementCoinRate = 0.012;
  static const double lowEngagementFavRate = 0.006;
  static const double lowEngagementCoinRate = 0.005;
  static const double mildPenalty = 2.0;
  static const double combinedPenalty = 8.0;
  static const double lowTierBelow = 45.0;
  static const double riskBelow = 58.0;
}

class V2CommentSummary {
  final bool isPinned;
  final bool hasAdLink;

  const V2CommentSummary({
    this.isPinned = false,
    this.hasAdLink = false,
  });
}

class V2ScoreInput {
  final num view;
  final num like;
  final num coin;
  final num favorite;
  final num reply;
  final num share;
  final num durationSec;
  final int pubdate;
  final int? evaluationEpochSec;
  final bool hasQualityNote;
  final String? tname;
  final int? tid;
  final String? tnameV2;
  final int? tidV2;
  final String? title;
  final String? desc;
  final List<String> warningTags;
  final List<V2CommentSummary> topComments;
  final bool applyDeterministicFixes;

  const V2ScoreInput({
    this.view = 0,
    this.like = 0,
    this.coin = 0,
    this.favorite = 0,
    this.reply = 0,
    this.share = 0,
    this.durationSec = 0,
    this.pubdate = 0,
    this.evaluationEpochSec,
    this.hasQualityNote = false,
    this.tname,
    this.tid,
    this.tnameV2,
    this.tidV2,
    this.title,
    this.desc,
    this.warningTags = const [],
    this.topComments = const [],
    this.applyDeterministicFixes = true,
  });
}

class V2ScoreFlags {
  final bool enoughEvidence;
  final bool isProtected;
  final bool lowEngagement;
  final bool mass;
  final bool promo;
  final bool strongPromo;
  final bool fanView;
  final bool hardRisk;
  final bool combined;
  final bool mild;
  final bool lowTier;
  final bool warned;
  final String descAigcHit;
  final bool shortTemplateTalk;

  const V2ScoreFlags({
    required this.enoughEvidence,
    required this.isProtected,
    required this.lowEngagement,
    required this.mass,
    required this.promo,
    required this.strongPromo,
    required this.fanView,
    required this.hardRisk,
    required this.combined,
    required this.mild,
    required this.lowTier,
    required this.warned,
    required this.descAigcHit,
    required this.shortTemplateTalk,
  });
}

class V2ScoreResult {
  final String version;
  final double score;
  final double specScore;
  final double linearScore;
  final double specPenalty;
  final double extraPenalty;
  final String resolvedTname;
  final String categoryGroup;
  final Map<String, double> features;
  final V2ScoreFlags flags;

  const V2ScoreResult({
    required this.version,
    required this.score,
    required this.specScore,
    required this.linearScore,
    required this.specPenalty,
    required this.extraPenalty,
    required this.resolvedTname,
    required this.categoryGroup,
    required this.features,
    required this.flags,
  });

  int get roundedScore => score.round();
}

final RegExp _whitespaceCollapseRe = RegExp(r'\s+');
final RegExp _clauseSplitRe = RegExp(r'[\n\r。！？；;!?]+');
final RegExp _negationPrefixRe = RegExp(
  r'(?:非|无|绝无|没有|未(?:使用|采用|用)?|并非|不是|拒绝|禁止|杜绝|不(?:含|用|使用|采用|是))\s*(?:任何\s*)?$',
  caseSensitive: false,
);
final RegExp _reviewOrTutorialGuardRe = RegExp(
  r'(?:对比测评|测评|评测|实测|教程|教学|教你|手把手|识别|辨别|鉴别|科普|原理|分析|解读|工具|盘点|吐槽|起底|揭秘|揭露|泛滥|反感|避雷|怎么用|如何用|部署|安装|纯手动|纯手工|纯人工|真人实拍|真人配音)',
  caseSensitive: false,
);
final List<RegExp> _selfAttributionPatterns = [
  RegExp(
    r'(?:本视频|视频|内容|文案|脚本|配音|旁白|画面|剪辑|渲染|制作).{0,24}(?:由|使用|采用|通过|借助|靠|基于|全由|全部由|全程由).{0,24}(?:deepseek|kimi|chatgpt|gpt-?4|claude|gemini|豆包|文心|通义|讯飞|大模型|ai(?:大模型|工具|自动|配音|生成|剪辑|渲染|合成|制作)?).{0,60}(?:联合|共同|自动|全自动)?(?:生成|完成|制作|剪辑|渲染|配音|合成|撰写|产出)',
    caseSensitive: false,
  ),
  RegExp(
    r'(?:由|使用|采用|通过|借助|基于|全由|全部由|全程由)\s*(?:deepseek|kimi|chatgpt|gpt-?4|claude|gemini|豆包|文心|通义|大模型|ai).{0,60}(?:联合|共同|自动|全自动)?(?:生成|完成|制作|剪辑|渲染|配音|合成|撰写|产出)',
    caseSensitive: false,
  ),
  RegExp(
    r'(?:deepseek|kimi|大模型).{0,60}(?:联合完成|自动完成|自动生成|一键生成|批量生成|全自动(?:剪辑|渲染|配音|制作)|完成(?:剪辑|渲染|配音|文案|制作))',
    caseSensitive: false,
  ),
];
final RegExp _inlineNegationRe = RegExp(
  r'(?:未(?:使用|采用)|没有(?:使用|采用)|并非由|不是由|非由)',
);
final RegExp _directAigcTagRe = RegExp(
  r'(?:ai配音|ai生成|ai剪辑|ai自动剪辑|ai合成配音|数字人播报|全流程ai制作|纯ai生成)',
  caseSensitive: false,
);
final RegExp _repeatStripRe = RegExp(r'[\s\p{P}\p{S}]+', unicode: true);

double _clip(double value, double minVal, double maxVal) {
  if (value < minVal) return minVal;
  if (value > maxVal) return maxVal;
  return value;
}

double _log1p(double x) {
  if (x == 0.0) return 0.0;
  final u = 1.0 + x;
  if (u == 1.0) return x;
  return math.log(u) * (x / (u - 1.0));
}

String _safeSlice(String text, int maxLen) {
  return text.length > maxLen ? text.substring(0, maxLen) : text;
}

String resolveTname(
  String? rawTname, [
  int? tid,
  String? rawTnameV2,
  int? tidV2,
]) {
  final t1 = (rawTname ?? '').trim();
  if (t1.isNotEmpty) return t1;
  if (tid != null) {
    final legacy = legacyTidToTname[tid];
    if (legacy != null) return legacy;
  }
  final t2 = (rawTnameV2 ?? '').trim();
  if (t2.isNotEmpty) return t2;
  if (tidV2 != null) {
    final v2Name = tidV2ToTname[tidV2];
    if (v2Name != null) return v2Name;
  }
  return '';
}

String resolveCategoryGroup(
  String? tname, [
  int? tid,
  String? tnameV2,
  int? tidV2,
]) {
  final resolved = resolveTname(tname, tid, tnameV2, tidV2);
  final key = resolved.trim().toLowerCase();
  if (key.isNotEmpty) {
    final group = v2PartitionMap[key];
    if (group != null) return group;
  }
  return 'global';
}

double wilsonLowerBound(num successes, num view, double? ageHours) {
  final v = math.max(0.0, view.toDouble());
  if (v <= 0.0) return 0.0;
  final s = math.max(0.0, successes.toDouble());
  final knownAge = ageHours != null && ageHours.isFinite && ageHours >= 0.0;
  final n =
      v *
      (knownAge
          ? math.min(1.0, math.max(1.0, ageHours) / v2WilsonNewHours)
          : 1.0);
  if (n <= 0.0) return 0.0;
  final p = math.min(s, v) / v;
  const z = v2WilsonZ;
  const z2 = z * z;
  final denom = 1.0 + z2 / n;
  final center = p + z2 / (2.0 * n);
  final half = z * math.sqrt((p * (1.0 - p) + z2 / (4.0 * n)) / n);
  return math.max(0.0, (center - half) / denom);
}

bool _matchesAnyPrefix(List<String> tags, List<String> prefixes) {
  if (tags.isEmpty) return false;
  for (final raw in tags) {
    final t = raw.trim();
    if (t.isEmpty) continue;
    for (final prefix in prefixes) {
      if (t.startsWith(prefix)) return true;
    }
  }
  return false;
}

/// Fix #1: Detect explicit self-reported AIGC / LLM batch generation in video description.
String detectDescAigcSelfReport(String? desc) {
  final text = (desc ?? '').replaceAll(_whitespaceCollapseRe, ' ').trim();
  if (text.isEmpty) return '';
  final clauses = text
      .split(_clauseSplitRe)
      .map((c) => c.trim())
      .where((c) => c.isNotEmpty);

  for (final clause in clauses) {
    if (_reviewOrTutorialGuardRe.hasMatch(clause)) continue;
    for (final re in _selfAttributionPatterns) {
      final m = re.firstMatch(clause);
      if (m == null) continue;
      final prefix = clause.substring(0, m.start);
      if (_negationPrefixRe.hasMatch(prefix)) continue;
      final matched = m.group(0)!;
      if (_inlineNegationRe.hasMatch(matched)) continue;
      return _safeSlice(matched, 36);
    }
    final dm = _directAigcTagRe.firstMatch(clause);
    if (dm != null) {
      final prefix = clause.substring(0, dm.start);
      if (!_negationPrefixRe.hasMatch(prefix)) {
        return _safeSlice(dm.group(0)!, 28);
      }
    }
  }
  return '';
}

String _normalizeTextForRepeatCheck(String? text) {
  return (text ?? '').toLowerCase().replaceAll(_repeatStripRe, '').trim();
}

/// Fix #2: Short-form (< 300s) template talk video where description duplicates the title.
bool isShortTemplateDescRepeat(String? title, String? desc, num durationSec) {
  final sec = durationSec.toDouble();
  if (sec <= 0.0 || sec >= 300.0) return false;
  final normTitle = _normalizeTextForRepeatCheck(title);
  final normDesc = _normalizeTextForRepeatCheck(desc);
  if (normTitle.length < 6 || normDesc.length < 6) return false;
  if (normTitle == normDesc) return true;
  final shorter = normTitle.length <= normDesc.length ? normTitle : normDesc;
  final longer = normTitle.length <= normDesc.length ? normDesc : normTitle;
  return longer.startsWith(shorter) && shorter.length / longer.length >= 0.7;
}

V2ScoreResult scoreVideoV2(V2ScoreInput input) {
  final view = math.max(0.0, input.view.toDouble());
  final like = math.max(0.0, input.like.toDouble());
  final coin = math.max(0.0, input.coin.toDouble());
  final favorite = math.max(0.0, input.favorite.toDouble());
  final reply = math.max(0.0, input.reply.toDouble());
  final share = math.max(0.0, input.share.toDouble());
  final durationSec = math.max(0.0, input.durationSec.toDouble());
  final pubdate = input.pubdate;
  final evalEpochSec =
      input.evaluationEpochSec ??
      (DateTime.now().millisecondsSinceEpoch ~/ 1000);

  final double? ageHours = pubdate > 0 && evalEpochSec >= pubdate
      ? (evalEpochSec - pubdate) / 3600.0
      : null;

  final resolvedTname = resolveTname(
    input.tname,
    input.tid,
    input.tnameV2,
    input.tidV2,
  );
  final group = resolveCategoryGroup(
    resolvedTname,
    input.tid,
    input.tnameV2,
    input.tidV2,
  );
  final normStat = v2NormStats[group] ?? v2NormStats['global']!;

  final featureMap = <String, double>{
    'coin_rate': wilsonLowerBound(coin, view, ageHours),
    'fav_rate': wilsonLowerBound(favorite, view, ageHours),
    'coin_like_ratio': _log1p(coin / math.max(like, 1.0)),
    'reply_like_ratio': _log1p(reply / math.max(like, 1.0)),
    'like_rate': like / math.max(view, 1.0),
    'share_rate': share / math.max(view, 1.0),
    'log1p_view': _log1p(view),
    'quality_note': input.hasQualityNote ? 1.0 : 0.0,
    'log1p_fav_like': _log1p(favorite / math.max(like, 1.0)),
    'log1p_duration_sec': _log1p(durationSec),
  };

  double linear = v2Intercept;
  for (var i = 0; i < v2FeatureOrder.length; i++) {
    final name = v2FeatureOrder[i];
    final mean = normStat.mean[i];
    final scale = normStat.scale[i];
    final z = scale > 0.0
        ? _clip((featureMap[name]! - mean) / scale, -v2ZClip, v2ZClip)
        : 0.0;
    linear += v2Weights[name]! * z;
  }

  final warningTags = input.warningTags;
  final hasPinnedAdComment = input.topComments.any(
    (c) => c.isPinned && c.hasAdLink,
  );

  final mass = _matchesAnyPrefix(warningTags, V2RiskRules.massTagPrefixes);
  final promo = _matchesAnyPrefix(warningTags, V2RiskRules.promoTagPrefixes);
  final fanView = _matchesAnyPrefix(
    warningTags,
    V2RiskRules.fanViewTagPrefixes,
  );
  final hardRisk = _matchesAnyPrefix(
    warningTags,
    V2RiskRules.hardRiskTagPrefixes,
  );
  final strongPromo =
      _matchesAnyPrefix(warningTags, V2RiskRules.strongPromoTagPrefixes) ||
      hasPinnedAdComment;

  final rawFavRate = favorite / math.max(view, 1.0);
  final rawCoinRate = coin / math.max(view, 1.0);
  final rawCoinLikeRatio = like > 0.0 ? coin / like : 0.0;
  final enoughEvidence =
      view >= V2RiskRules.minEvidenceView &&
      like >= V2RiskRules.minEvidenceLike;
  final isProtected =
      enoughEvidence &&
      (rawFavRate >= V2RiskRules.highEngagementFavRate ||
          rawCoinRate >= V2RiskRules.highEngagementCoinRate);
  final lowEngagement =
      enoughEvidence &&
      rawFavRate < V2RiskRules.lowEngagementFavRate &&
      rawCoinRate < V2RiskRules.lowEngagementCoinRate;
  final combined = lowEngagement && (strongPromo || fanView);
  final mild = (!isProtected && (mass || promo)) || fanView;
  final double specPenalty = combined
      ? V2RiskRules.combinedPenalty
      : mild
      ? V2RiskRules.mildPenalty
      : 0.0;

  final specScore = _clip(linear - specPenalty, 0.0, 100.0);

  final applyFixes = input.applyDeterministicFixes;
  final descAigcRaw = applyFixes ? detectDescAigcSelfReport(input.desc) : '';
  final highCoinAiExempt =
      view >= 1000.0 && like >= 50.0 && rawCoinLikeRatio >= 0.2;
  final descAigcHit = descAigcRaw.isNotEmpty && !highCoinAiExempt
      ? descAigcRaw
      : '';
  final shortTemplateRaw = applyFixes
      ? isShortTemplateDescRepeat(input.title, input.desc, durationSec)
      : false;
  // Fix #2: Only high coin commitment (NOT fav_rate / isProtected) exempts short template talk penalty.
  final highCoinExempt =
      enoughEvidence &&
      (rawCoinRate >= V2RiskRules.highEngagementCoinRate ||
          rawCoinLikeRatio >= 0.2);
  final shortTemplateTriggered = shortTemplateRaw && !highCoinExempt;

  double extraPenalty = 0.0;
  if (descAigcHit.isNotEmpty) extraPenalty += descAigcPenalty;
  if (shortTemplateTriggered) extraPenalty += shortTemplateTalkPenalty;

  final finalScore = _clip(linear - specPenalty - extraPenalty, 0.0, 100.0);
  final lowTier =
      hardRisk ||
      combined ||
      descAigcHit.isNotEmpty ||
      finalScore < V2RiskRules.lowTierBelow;
  final warned =
      lowTier || promo || fanView || finalScore < V2RiskRules.riskBelow;

  return V2ScoreResult(
    version: v2ModelVersion,
    score: finalScore,
    specScore: specScore,
    linearScore: linear,
    specPenalty: specPenalty,
    extraPenalty: extraPenalty,
    resolvedTname: resolvedTname,
    categoryGroup: group,
    features: featureMap,
    flags: V2ScoreFlags(
      enoughEvidence: enoughEvidence,
      isProtected: isProtected,
      lowEngagement: lowEngagement,
      mass: mass,
      promo: promo,
      strongPromo: strongPromo,
      fanView: fanView,
      hardRisk: hardRisk,
      combined: combined,
      mild: mild,
      lowTier: lowTier,
      warned: warned,
      descAigcHit: descAigcHit,
      shortTemplateTalk: shortTemplateTriggered,
    ),
  );
}
