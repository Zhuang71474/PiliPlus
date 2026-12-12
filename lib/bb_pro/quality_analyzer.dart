import 'dart:math' as math;

import 'package:PiliPlus/bb_pro/v2_scoring.dart';

enum BbVerdict {
  highValue,
  highSave,
  normal,
  lowTrust,
  aiWarn,
}

enum BbSignalTone {
  good,
  warn,
  danger,
  muted,
}

enum BbAutoFoldLevel {
  off('关闭（仅打标不自动折叠）'),
  ai('仅折叠 AI/AIGC 预警'),
  aiAndLow('折叠 AI + 低质预警（推荐）');

  final String label;
  const BbAutoFoldLevel(this.label);

  static BbAutoFoldLevel fromIndex(int index) {
    if (index >= 0 && index < values.length) {
      return values[index];
    }
    return BbAutoFoldLevel.aiAndLow;
  }
}

enum BbCardBadgeStyle {
  coverBadge('封面左下角角标（零增高，推荐）'),
  bottomBar('卡片底部评分条');

  final String label;
  const BbCardBadgeStyle(this.label);

  static BbCardBadgeStyle fromIndex(int index) {
    if (index >= 0 && index < values.length) {
      return values[index];
    }
    return BbCardBadgeStyle.coverBadge;
  }
}

String bbCategoryGroupLabel(String group) {
  return switch (group) {
    'knowledge' => '知识',
    'tech_commentary' => '科技/时评',
    'entertainment' => '娱乐/游戏',
    _ => '通用',
  };
}

class BbSignal {
  final String text;
  final BbSignalTone tone;
  final bool expandedOnly;
  final bool isPartition;

  const BbSignal({
    required this.text,
    required this.tone,
    this.expandedOnly = false,
    this.isPartition = false,
  });
}

class BbEngagementStat {
  final int view;
  final int like;
  final int coin;
  final int favorite;
  final int danmaku;
  final int reply;
  final int share;
  final bool hasCoin;
  final bool hasFavorite;
  final bool hasReply;
  final bool hasShare;

  const BbEngagementStat({
    this.view = 0,
    this.like = 0,
    this.coin = 0,
    this.favorite = 0,
    this.danmaku = 0,
    this.reply = 0,
    this.share = 0,
    this.hasCoin = true,
    this.hasFavorite = true,
    this.hasReply = true,
    this.hasShare = true,
  });
}

class BbEngagementMeta {
  final String title;
  final String desc;
  final String dynamicText;
  final String tags;
  final String tname;
  final int? tid;
  final String tnameV2;
  final int? tidV2;
  final String argueMsg;
  final String honorText;
  final int copyright;
  final int durationSec;
  final int width;
  final int height;
  final int pageCount;
  final bool isCoCreation;
  final bool isUpowerExclusive;
  final bool hasSeason;
  final bool hasSubtitle;
  final int pubdateSec;
  final String uid;

  const BbEngagementMeta({
    this.title = '',
    this.desc = '',
    this.dynamicText = '',
    this.tags = '',
    this.tname = '',
    this.tid,
    this.tnameV2 = '',
    this.tidV2,
    this.argueMsg = '',
    this.honorText = '',
    this.copyright = 0,
    this.durationSec = 0,
    this.width = 0,
    this.height = 0,
    this.pageCount = 1,
    this.isCoCreation = false,
    this.isUpowerExclusive = false,
    this.hasSeason = false,
    this.hasSubtitle = false,
    this.pubdateSec = 0,
    this.uid = '',
  });
}

class BbEngagementReport {
  final int view;
  final int like;
  final bool hasCoin;
  final bool hasFavorite;
  final int coin;
  final int favorite;
  final int danmaku;
  final int reply;
  final int share;
  final double coinRatio;
  final double favRatio;
  final double likeRatio;
  final double coinLikeRatio;
  final double favLikeRatio;
  final double dmRatio;
  final double replyRatio;
  final double replyLikeRatio;
  final double shareRatio;
  final bool hasReliableReplyRatio;
  final bool hasHighCommunityResonance;
  final bool hasOfficialAi;
  final bool isAiExemptByHighCoin;
  final String descAigcHit;
  final bool isShortTemplateTalk;
  final String aiMetaHit;
  final String argueMsg;
  final bool isNewsTopicPartition;
  final bool isNewsHotTopic;
  final bool isControversial;
  final bool isLowCoinFav;
  final bool isWateredLowCoin;
  final bool isHighViewLowInteract;
  final bool isLowResonance;
  final bool isDryGoodsHighFav;
  final bool isSoftHighSave;
  final bool isVertical;
  final bool isRepost;
  final bool isNewAccount;
  final bool isEmptyDesc;
  final bool isUpowerExclusive;
  final bool hasSeason;
  final bool hasSubtitle;
  final bool hasChapters;
  final bool hasHardcoreRef;
  final bool isFreshFastRising;
  final double coinPerHour;
  final String promoHit;
  final bool hasHiddenHashtagStuffing;
  final List<String> riskFactors;
  final String tname;
  final int pageCount;
  final bool isCoCreation;
  final String honorText;
  final List<BbSignal> signals;
  final BbVerdict verdict;
  final String label;

  const BbEngagementReport({
    required this.view,
    required this.like,
    required this.hasCoin,
    required this.hasFavorite,
    required this.coin,
    required this.favorite,
    required this.danmaku,
    required this.reply,
    required this.share,
    required this.coinRatio,
    required this.favRatio,
    required this.likeRatio,
    required this.coinLikeRatio,
    required this.favLikeRatio,
    required this.dmRatio,
    required this.replyRatio,
    required this.replyLikeRatio,
    required this.shareRatio,
    required this.hasReliableReplyRatio,
    required this.hasHighCommunityResonance,
    required this.hasOfficialAi,
    required this.isAiExemptByHighCoin,
    required this.descAigcHit,
    required this.isShortTemplateTalk,
    required this.aiMetaHit,
    required this.argueMsg,
    required this.isNewsTopicPartition,
    required this.isNewsHotTopic,
    required this.isControversial,
    required this.isLowCoinFav,
    required this.isWateredLowCoin,
    required this.isHighViewLowInteract,
    required this.isLowResonance,
    required this.isDryGoodsHighFav,
    required this.isSoftHighSave,
    required this.isVertical,
    required this.isRepost,
    required this.isNewAccount,
    required this.isEmptyDesc,
    required this.isUpowerExclusive,
    required this.hasSeason,
    required this.hasSubtitle,
    required this.hasChapters,
    required this.hasHardcoreRef,
    required this.isFreshFastRising,
    required this.coinPerHour,
    required this.promoHit,
    required this.hasHiddenHashtagStuffing,
    required this.riskFactors,
    required this.tname,
    required this.pageCount,
    required this.isCoCreation,
    required this.honorText,
    required this.signals,
    required this.verdict,
    required this.label,
  });
}

enum BbCommentWarningKind {
  commerce,
  ai,
  ad,
  debunk,
  warning,
  summary,
  greenlight,
}

class BbCommentWarning {
  final BbCommentWarningKind kind;
  final String word;
  final String label;

  const BbCommentWarning({
    required this.kind,
    required this.word,
    required this.label,
  });
}

// ============================================================
// L1 Enhanced Filter Rules (ported from filterEngine.js & defaults.js)
// ============================================================

const List<String> bbPresetBlockKeywords = [
  // shopping
  '私信领',
  '评论区置顶',
  '同款链接',
  '薅羊毛',
  '副业变现',
  '月入过万',
  '月薪过万',
  '零基础变现',
  '免费领资料',
  '点击下方链接',
  '闭眼入',
  '宽带办理',
  '电话卡推荐',
  '办卡推荐',
  '领优惠券',
  // clickbait
  '震惊',
  '看哭了',
  '全网最全',
  '细思极恐',
  '不看后悔',
  '终于有人说清了',
  '天花板级',
  '封神之作',
  '后悔没早知道',
  '直接封神',
  '看完破防',
  // entertainment / anxiety
  '塌房',
  '恋情曝光',
  '某顶流',
  '粉丝控评',
  '情绪价值',
  '人间清醒',
  '情感咨询',
  '相亲男',
  '相亲女',
  '男人必看',
  '女人必看',
  '内娱完了',
  '狠狠共情',
  '高收入粉丝',
  '月薪超5w',
  '月入5万',
  // aiSlop
  'ai一键',
  '数字人播报',
  '机翻',
  '关注我不迷路',
  '点个关注不迷路',
  // clipSpam
  '某音',
  '直播切片',
  '直播回放',
  '绷不住',
  '气笑我了',
  '全程高能',
  '高能名场面',
  '客服的操作',
];

const List<String> _strongAiTags = [
  'AI生成',
  'AIGC',
  'AI创作',
  'AI短剧',
  'AI短片',
  'AI漫剧',
  'AI手搓',
  'AI动画',
  'AI翻唱',
  'AI写歌',
  'AI重制',
  'AI复刻',
  '数字人',
  '即梦AI',
  '可灵AI',
  '可灵制作',
  '海螺AI',
  'Sora生成',
];

final RegExp _nonCjkAlnumRe = RegExp(r'[^\u4e00-\u9fa5a-z0-9]');
final RegExp _hashtagRe = RegExp(
  r'(?:^|[\s，。！？、,!?()（）【】])#([\p{L}\p{N}_-]{2,24})',
  unicode: true,
);
final RegExp _pureDigits4Re = RegExp(r'^\d{1,4}$');
final RegExp _exclRe = RegExp(r'[!！]');
final RegExp _questRe = RegExp(r'[?？]');
final RegExp _emojiRe = RegExp(r'[\u{1F300}-\u{1FAFF}]', unicode: true);
final RegExp _clickbaitBracketRe = RegExp(
  r'【\s*(震惊|必看|泪目|破防|爆|紧急|重磅|独家)\s*】',
);
final RegExp _lowInfoStripRe = RegExp(r'[\s\p{P}\p{S}]', unicode: true);
final RegExp _lowInfoTitleRe = RegExp(
  r'^(这谁顶得住|太真实了|懂的都懂|建议看看|真不错|绝了|狠狠|离谱|看看这个|分享日常|日常记录|今天发生的事)',
);
final RegExp _biliNumericAuthorRe1 = RegExp(r'^bili_\d{4,}$');
final RegExp _biliNumericAuthorRe2 = RegExp(r'\d{8,}$');
final RegExp _promoExactRe = RegExp(r'^(广告|商业推广|创作推广|品牌推广)$');
final RegExp _promoPartialRe = RegExp(
  r'(商业推广|创作推广|品牌推广|UP主推荐|好物推荐|百亿补贴|种草推荐)',
  caseSensitive: false,
);
final RegExp _aiDeclClauseSplitRe = RegExp(r'[\n，,。；;！？!?]|但是|不过|然而|但');
final RegExp _aiDeclTagRe = RegExp(
  r'AI\s*(?:生成内容|生成|合成|配音)|虚拟演绎|数字人演绎',
  caseSensitive: false,
);
final RegExp _aiDeclNegPrefixRe = RegExp(
  r'(?:未(?:使用|采用)|不(?:含有?|包含|使用)|没有(?:使用|采用)|并非|不是|非|无)\s*(?:任何\s*)?$',
  caseSensitive: false,
);
final RegExp _aiDeclPrefixMatchRe = RegExp(r'(?:包含|含有?|疑似)\s*$');
final RegExp _fakeDepthTitleRe = RegExp(
  r'(深度解析|深度拆解|深度剖析|深度揭秘|万字长文|万字解析|一口气看完|全网最全|底层逻辑|背后的真相)',
);
final RegExp _aiTutorialOrCritiqueRe = RegExp(
  r'(教程|入门|教学|实测|测评|评测|部署|安装|开源|怎么用|技巧|原理|体验|对比|指南|实战|工作流|整活放映厅|利益链|产业链|起底|揭秘|揭露|电子泔水|泛滥|吐槽|骗局|行业观察|行业|聊聊|亏损|商业模式|分析|解读|深度解析|底层逻辑|为什么)',
);
final RegExp _aiToolGeneratedRe = RegExp(
  r'(?:豆包|即梦|可灵|海螺|sora|runway|midjourney|通义万相|混元|vidu|pika).{0,6}(?:生成|制作|画的|做的|剪的|剪辑|配音|唱的|翻唱)',
  caseSensitive: false,
);
final RegExp _aiSlopTemplateRe = RegExp(
  r'(底层逻辑|深度拆解|深度剖析|一文看懂|万字长文|万字解析|为什么99%的人|90%的人不知道|背后的真相|究竟隐藏着什么|每天一个.{0,4}冷知识|外星人科普|正在被.{1,8}毁掉|是如何一步步.{0,4}(?:废掉|毁掉|掏空|毁灭|沦落)|大型纪录片[《【]|为何突然不香了|谁是幕后黑手|靠.{1,8}疯狂吸粉|(?:三|3|一|1)分钟学会(?:制作|打造|用)AI)',
  caseSensitive: false,
);
final RegExp _nonDigitRe = RegExp(r'\D');
final RegExp _chapterTimestampRe = RegExp(
  r'(?:^|[\s\n\r(\[【])(?:\d{1,2}:)?\d{1,2}:\d{2}(?=\s|$|[\])】\-–—:：])',
  multiLine: true,
);
final RegExp _hardcoreRefRe = RegExp(
  r'(?:github\.com|arxiv\.org|huggingface\.co|gitee\.com|gitlab\.com|readthedocs\.io|docs\.python\.org|developer\.mozilla\.org)',
  caseSensitive: false,
);
final RegExp _businessContactPrefixRe = RegExp(
  r'(?:商务(?:合作|联系|洽谈|咨询)?|合作(?:联系|洽谈|咨询)?|商业合作|广告合作|品牌合作|约稿|投稿)\s*[:：\-—]?\s*$',
  caseSensitive: false,
);
final RegExp _contactTokenRe = RegExp(
  r'^(?:加[vV微]|vx[:：]?|微信号|企微)$',
  caseSensitive: false,
);
final RegExp _leadGenPromoRe = RegExp(
  r'(加[vV微]|vx[:：]?|微信号|企微|私信领|私信.{0,6}(?:领|拿|获取|加).{0,8}(?:资料|项目|课程|户型|报价)|评论区领|置顶(?:评论)?(?:领|同款|链接)|同款(?:在置顶|见置顶|链接)|公众号(?:回复|搜).{0,6}领|免费领(?:资料|课|模板|安装包)|进群领|低价课|副业(?:变现|带飞)|限时免费课)',
  caseSensitive: false,
);
final RegExp _newsTopicPartitionRe = RegExp(r'(资讯|社会|热点|环球|民生|新闻|时政|法治|法律)');

// Comment & hidden tag classifiers (ported from inspectComments.js)
final RegExp _qualityNoteTimeRe = RegExp(r'\b\d{1,2}[:：]\d{2}\b');
final RegExp _qualityNoteNumRe = RegExp(
  r'(?:^|\s|。|；)[1-9][.、)）]|(?:①|②|③)',
);
final RegExp _qualityNoteKwRe = RegExp(
  r'(参考资料|原论文|源码|补充一下|完整时间轴|整理如下|笔记如下)',
);
final RegExp _genericPraiseGuardRe = RegExp(
  r'\d{1,2}[:：]\d{2}|\d{2,}|《[^》]{2,}》',
);
final RegExp _genericPraiseRe = RegExp(
  r'(讲得太好了|说得太好了|说得太对了|说得真好|讲得真好|受益匪浅|干货满满|醍醐灌顶|太通透了|人间清醒|太有道理了|学到了|已收藏|关注了|点赞收藏|很有启发|值得反复看|一针见血|太真实了|转发收藏|收藏了慢慢看|马住学习|听君一席话)',
);
final RegExp _commerceMsgRe = RegExp(
  r'(b23\.tv\/(?:mall|cm)|mall\.bilibili\.com|tb\.cn|taobao\.com|tmall\.com|jd\.com|u\.jd\.com|pinduoduo\.com|yangkeduo\.com|点击(?:下方|置顶)?链接|领券(?:买|购|立减)|点这里买|同款(?:链接|直达|在这|在置顶|见置顶)|蓝链|小黄车|橱窗同款|专属优惠券|下单立减)',
  caseSensitive: false,
);
final RegExp _commerceUrlRe = RegExp(
  r'(b23\.tv\/(?:mall|cm)|mall\.bilibili\.com|tb\.cn|taobao\.com|tmall\.com|jd\.com|pinduoduo\.com|yangkeduo\.com)',
  caseSensitive: false,
);
final RegExp _hiddenTagAiRe = RegExp(
  r'^(aigc|ai生成|ai漫剧|ai短剧|ai短片|ai动画|ai手搓|ai翻唱|ai写歌|ai重制|ai复刻|ai配音|数字人|即梦ai|即梦|可灵ai|可灵|海螺ai|sora生成|runway生成)$',
  caseSensitive: false,
);
final RegExp _hiddenTagCritiqueRe = RegExp(
  r'(教程|入门|教学|实测|测评|部署|安装|开源|怎么用|技巧|原理|对比|指南|实战|工作流|利益链|产业链|起底|揭秘|揭露|电子泔水|泛滥|吐槽|骗局|行业观察)',
);
final RegExp _hiddenTagWarnRe = RegExp(
  r'^(情感语录|认知提升|认知觉醒|搞钱思维|副业变现|副业搞钱|情感咨询|心灵鸡汤|心理鸡汤|人间清醒|情绪价值|男性觉醒|女性觉醒|高情商话术|相亲)$',
  caseSensitive: false,
);
final RegExp _commentAiRe = RegExp(
  r'(ai配音|ai合成|ai朗读|ai声音|ai洗稿|数字人|机器配音|机器读稿|语音合成|ai味|一看就是ai|一眼ai|听着像ai|全是ai|ai写的|文案.{0,4}ai|又是ai|网图拼接|营销号读稿|机翻|盗视频|盗搬|洗稿|(?:这是|全是|纯|就是|疑似|明显|感觉是)\s*ai(?:生成|视频|合成))',
  caseSensitive: false,
);
final RegExp _commentAdRe = RegExp(
  r'(恰饭|广子|软广|广告软文|卖课|割韭菜|智商税|纯带货|带货软文|商务植入|商业推广|引流卖课|拉人进群)',
  caseSensitive: false,
);
final RegExp _commentDebunkRe = RegExp(
  r'(作为从业者|从业者来说|完全搞反|搞反了|误导人|假科普|伪科普|胡说八道|造谣|漏洞百出|纯属胡扯|纯粹胡扯|一眼假|根本不是这样|辟谣|勘误|纠错)',
  caseSensitive: false,
);
final RegExp _commentWarnRe = RegExp(
  r'(营销号|标题党|避雷|水时长|纯水|纯扯淡|浪费时间|拉黑了|举报了)',
  caseSensitive: false,
);
final RegExp _commentSummaryRe = RegExp(
  r'(省流|课代表|总结一下|前排总结|直接空降|空降\s*\d{1,2}[:：]\d{2})',
);

bool isBluraySpamTitle(String? title) {
  if (title == null || title.isEmpty) return false;
  final lower = title.toLowerCase();
  final hasRes =
      lower.contains('1080p') ||
      lower.contains('2160p') ||
      lower.contains('4k');
  if (!hasRes) return false;
  final clean = lower.replaceAll(_nonCjkAlnumRe, '');
  const words = ['蓝光', '原盘', '完整版', '完版', '高码', '首发', '无删减', '修复'];
  return words.any(clean.contains);
}

int countTitleHashtags(String? title) {
  final raw = title ?? '';
  if (raw.isEmpty || !raw.contains('#')) return 0;
  int count = 0;
  for (final m in _hashtagRe.allMatches(raw)) {
    final tag = m.group(1) ?? '';
    if (_pureDigits4Re.hasMatch(tag)) continue;
    count++;
  }
  return count;
}

bool isCrosspostHashtagTitle(String? title) => countTitleHashtags(title) >= 3;

bool isClickbaitFormatTitle(String? title) {
  if (title == null || title.isEmpty) return false;
  final exclamations = _exclRe.allMatches(title).length;
  final questions = _questRe.allMatches(title).length;
  if (exclamations >= 4 || questions >= 4 || exclamations + questions >= 5) {
    return true;
  }
  final emojis = _emojiRe.allMatches(title).length;
  if (emojis >= 3) return true;
  return _clickbaitBracketRe.hasMatch(title);
}

bool isLowInfoTitle(String? title) {
  if (title == null || title.isEmpty) return false;
  final meaningful = title.replaceAll(_lowInfoStripRe, '');
  if (meaningful.isEmpty) return true;
  return meaningful.length <= 10 && _lowInfoTitleRe.hasMatch(meaningful);
}

bool isBiliNumericAuthor(String? author) {
  if (author == null || author.isEmpty) return false;
  final trimmed = author.trim();
  return _biliNumericAuthorRe1.hasMatch(trimmed) ||
      _biliNumericAuthorRe2.hasMatch(trimmed);
}

bool isPromoBadgeText(String? text) {
  final raw = (text ?? '').trim();
  if (raw.isEmpty) return false;
  return _promoExactRe.hasMatch(raw) || _promoPartialRe.hasMatch(raw);
}

String detectAiDeclarationTag(String? text) {
  final raw = text ?? '';
  if (raw.isEmpty) return '';
  final clauses = raw.split(_aiDeclClauseSplitRe);
  for (final clause in clauses) {
    final match = _aiDeclTagRe.firstMatch(clause);
    if (match == null) continue;
    final prefix = clause.substring(0, match.start);
    if (_aiDeclNegPrefixRe.hasMatch(prefix)) continue;
    final declPrefix = _aiDeclPrefixMatchRe.firstMatch(prefix)?.group(0) ?? '';
    return '$declPrefix${match.group(0)!}';
  }
  return '';
}

bool qualifiesForAiExemption({
  required num? view,
  required num? like,
  required num? coin,
}) {
  if (view == null || like == null || coin == null) return false;
  final v = view.toDouble();
  final l = like.toDouble();
  final c = coin.toDouble();
  if (!v.isFinite || !l.isFinite || !c.isFinite) return false;
  return v >= 1000.0 && l >= 50.0 && c / l >= 0.20;
}

bool isFakeDepthShortTitle(String? title, int durationSec) {
  if (title == null || title.isEmpty || durationSec <= 0 || durationSec >= 180) {
    return false;
  }
  return _fakeDepthTitleRe.hasMatch(title);
}

String detectAiProductionSignal(String? title, [String? tagsText]) {
  final text = '${title ?? ''} ${tagsText ?? ''}'.trim();
  if (text.isEmpty) return '';
  if (_aiTutorialOrCritiqueRe.hasMatch(text)) return '';
  final lower = text.toLowerCase();
  for (final kw in _strongAiTags) {
    if (lower.contains(kw.toLowerCase())) {
      return kw;
    }
  }
  final toolMatch = _aiToolGeneratedRe.firstMatch(text);
  if (toolMatch != null) {
    final hit = toolMatch.group(0)!;
    return hit.length > 12 ? hit.substring(0, 12) : hit;
  }
  return '';
}

bool isAiSlopTemplateTitle(String? title) {
  if (title == null || title.isEmpty) return false;
  return _aiSlopTemplateRe.hasMatch(title);
}

bool isNewSnowflakeUid(String? uid) {
  final digits = (uid ?? '').replaceAll(_nonDigitRe, '');
  return digits.length >= 15;
}

bool hasChapterTimestamps(String? desc) {
  if (desc == null || desc.isEmpty) return false;
  return _chapterTimestampRe.allMatches(desc).length >= 2;
}

bool hasHardcoreReferenceLink(String? desc) {
  if (desc == null || desc.isEmpty) return false;
  return _hardcoreRefRe.hasMatch(desc);
}

String detectLeadGenPromoText(String? text) {
  final raw = (text ?? '').trim();
  if (raw.isEmpty) return '';
  for (final m in _leadGenPromoRe.allMatches(raw)) {
    final hit = m.group(1) ?? '';
    if (hit.isEmpty) continue;
    if (_contactTokenRe.hasMatch(hit)) {
      final start = math.max(0, m.start - 16);
      final prefix = raw.substring(start, m.start);
      if (_businessContactPrefixRe.hasMatch(prefix)) continue;
    }
    return hit;
  }
  return '';
}

double _getViewDilutionScale(int viewCount) {
  final v = math.max(2000, viewCount).toDouble();
  final logV = math.log(v) / math.ln10;
  return math.max(0.72, 1.0 - 0.1 * math.max(0.0, logV - 3.3));
}

/// Evaluate L1 (zero-request feed-stage) enhanced block rules.
/// Returns a short block reason string, or `null` if the video should be kept.
String? evaluateL1Block({
  required String title,
  String? author,
  String? rcmdReason,
  int durationSec = 0,
  bool isFollowed = false,
  bool exemptFollowed = true,
}) {
  if (isPromoBadgeText(rcmdReason)) {
    return '商业/推广广告';
  }
  if (exemptFollowed && isFollowed) {
    return null;
  }
  if (isBiliNumericAuthor(author)) {
    return '数字营销/切片号';
  }
  final aiDecl = detectAiDeclarationTag(rcmdReason);
  if (aiDecl.isNotEmpty) {
    return 'AI声明:$aiDecl';
  }
  final aiSignal = detectAiProductionSignal(title);
  if (aiSignal.isNotEmpty) {
    return 'AI生成:$aiSignal';
  }
  if (isBluraySpamTitle(title)) {
    return '蓝光洗稿特征';
  }
  if (isCrosspostHashtagTitle(title)) {
    return '多标签搬运/矩阵号';
  }
  if (isClickbaitFormatTitle(title)) {
    return '标题党排版';
  }
  if (isFakeDepthShortTitle(title, durationSec)) {
    return '伪深度短片';
  }
  if (isLowInfoTitle(title)) {
    return '低信息标题';
  }
  final haystack = '$title ${author ?? ''} ${rcmdReason ?? ''}'.toLowerCase();
  for (final kw in bbPresetBlockKeywords) {
    if (haystack.contains(kw)) {
      return '低质词:$kw';
    }
  }
  return null;
}

// ============================================================
// Comment & Tag Classifiers (ported from inspectComments.js)
// ============================================================

bool isQualityNoteComment(String? message) {
  final raw = (message ?? '').trim();
  if (raw.length < 60) return false;
  if (_qualityNoteTimeRe.allMatches(raw).length >= 2) return true;
  if (_qualityNoteNumRe.allMatches(raw).length >= 2) return true;
  if (raw.length >= 85 && _qualityNoteKwRe.hasMatch(raw)) return true;
  return false;
}

bool isGenericPraiseComment(String? message) {
  final raw = (message ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
  if (raw.length < 2 || raw.length > 28) return false;
  if (_genericPraiseGuardRe.hasMatch(raw)) return false;
  return _genericPraiseRe.hasMatch(raw);
}

String detectCommentCommerceLink(
  String? message, [
  Map<String, dynamic>? jumpUrl,
]) {
  final raw = (message ?? '').trim();
  if (raw.isNotEmpty) {
    final m = _commerceMsgRe.firstMatch(raw);
    if (m != null) return m.group(1)!;
  }
  if (jumpUrl != null && jumpUrl.isNotEmpty) {
    for (final entry in jumpUrl.entries) {
      final link = entry.value;
      if (link is Map) {
        final extra = link['extra'];
        if (extra is Map) {
          final cm = extra['goods_cm_control'];
          final itemId = extra['goods_item_id'];
          final cmNum = cm is num ? cm : num.tryParse('${cm ?? ''}');
          final itemNum =
              itemId is num ? itemId : num.tryParse('${itemId ?? ''}');
          final hasCommerceFlag =
              cm == true ||
              cm == 'true' ||
              (cmNum != null && cmNum > 0) ||
              (itemNum != null && itemNum > 0);
          if (hasCommerceFlag) return '商品蓝链';
        }
        final candidates = [entry.key, link['pc_url'], link['url']];
        for (final u in candidates) {
          if (u is String && u.isNotEmpty) {
            final hit = _commerceUrlRe.firstMatch(u);
            if (hit != null) return hit.group(1)!;
          }
        }
      }
    }
  }
  return '';
}

/// Returns `'ai'`, `'warn'`, or `''`.
String classifyHiddenTag(String? tagName, [String? videoTitle]) {
  final name = (tagName ?? '').trim();
  if (name.isEmpty) return '';
  if (_hiddenTagAiRe.hasMatch(name)) {
    final isCritiqueOrTutorial =
        videoTitle != null &&
        videoTitle.isNotEmpty &&
        _hiddenTagCritiqueRe.hasMatch(videoTitle);
    return isCritiqueOrTutorial ? '' : 'ai';
  }
  if (_hiddenTagWarnRe.hasMatch(name)) {
    return 'warn';
  }
  return '';
}

BbCommentWarning? classifyCommentWarning(
  String? message, [
  Map<String, dynamic>? jumpUrl,
]) {
  final raw = (message ?? '').trim();
  final commerceHit = detectCommentCommerceLink(raw, jumpUrl);
  if (commerceHit.isNotEmpty) {
    return BbCommentWarning(
      kind: BbCommentWarningKind.commerce,
      word: commerceHit,
      label: '评论带货/引流',
    );
  }
  if (raw.isEmpty) return null;

  final aiMatch = _commentAiRe.firstMatch(raw);
  if (aiMatch != null) {
    return BbCommentWarning(
      kind: BbCommentWarningKind.ai,
      word: aiMatch.group(1)!,
      label: 'AI/搬运',
    );
  }
  final adMatch = _commentAdRe.firstMatch(raw);
  if (adMatch != null) {
    return BbCommentWarning(
      kind: BbCommentWarningKind.ad,
      word: adMatch.group(1)!,
      label: '软广/引流',
    );
  }
  final debunkMatch = _commentDebunkRe.firstMatch(raw);
  if (debunkMatch != null) {
    return BbCommentWarning(
      kind: BbCommentWarningKind.debunk,
      word: debunkMatch.group(1)!,
      label: '打假/勘误',
    );
  }
  final warnMatch = _commentWarnRe.firstMatch(raw);
  if (warnMatch != null) {
    return BbCommentWarning(
      kind: BbCommentWarningKind.warning,
      word: warnMatch.group(1)!,
      label: '排雷',
    );
  }
  final sumMatch = _commentSummaryRe.firstMatch(raw);
  if (sumMatch != null) {
    return BbCommentWarning(
      kind: BbCommentWarningKind.summary,
      word: sumMatch.group(1)!,
      label: '省流/空降',
    );
  }
  if (isQualityNoteComment(raw)) {
    return const BbCommentWarning(
      kind: BbCommentWarningKind.greenlight,
      word: '',
      label: '优质笔记',
    );
  }
  return null;
}

// ============================================================
// L2 Engagement Quality Analysis (ported from filterEngine.js)
// ============================================================

BbEngagementReport analyzeEngagementQuality(
  BbEngagementStat stat,
  BbEngagementMeta meta, {
  int? nowEpochSec,
}) {
  final view = math.max(0, stat.view);
  final like = math.max(0, stat.like);
  final hasCoin = stat.hasCoin;
  final hasFavorite = stat.hasFavorite;
  final coin = hasCoin ? math.max(0, stat.coin) : 0;
  final favorite = hasFavorite ? math.max(0, stat.favorite) : 0;
  final danmaku = math.max(0, stat.danmaku);
  final hasReply = stat.hasReply;
  final hasShare = stat.hasShare;
  final reply = hasReply ? math.max(0, stat.reply) : 0;
  final share = hasShare ? math.max(0, stat.share) : 0;

  final coinRatio = view > 0 ? coin / view : 0.0;
  final favRatio = view > 0 ? favorite / view : 0.0;
  final likeRatio = view > 0 ? like / view : 0.0;
  final coinLikeRatio = like > 0 ? coin / like : 0.0;
  final favLikeRatio = like > 0 ? favorite / like : 0.0;
  final dmRatio = view > 0 ? danmaku / view : 0.0;
  final replyRatio = view > 0 ? reply / view : 0.0;
  final replyLikeRatio = like > 0 ? reply / like : 0.0;
  final shareRatio = view > 0 ? share / view : 0.0;

  final title = meta.title.trim();
  final desc = meta.desc.trim();
  final dynamicText = meta.dynamicText.trim();
  final tname = resolveTname(meta.tname, meta.tid, meta.tnameV2, meta.tidV2);
  final argueMsg = meta.argueMsg.trim();
  final honorText = meta.honorText.trim();
  final copyright = meta.copyright;
  final durationSec = math.max(0, meta.durationSec);
  final width = math.max(0, meta.width);
  final height = math.max(0, meta.height);
  final pageCount = math.max(0, meta.pageCount);
  final isCoCreation = meta.isCoCreation;
  final isUpowerExclusive = meta.isUpowerExclusive;
  final hasSeason = meta.hasSeason;
  final hasSubtitle = meta.hasSubtitle;
  final pubdateSec = math.max(0, meta.pubdateSec);
  final nowSec =
      nowEpochSec ?? (DateTime.now().millisecondsSinceEpoch ~/ 1000);
  final ageHours =
      pubdateSec > 0 && nowSec > pubdateSec
          ? (nowSec - pubdateSec) / 3600.0
          : 0.0;
  final coinPerHour =
      ageHours > 0 && ageHours <= 48.0 ? coin / math.max(0.5, ageHours) : 0.0;
  final isFreshFastRising =
      ageHours > 0 && ageHours <= 48.0 && coin >= 30 && coinPerHour >= 15.0;
  final hasChapters = hasChapterTimestamps(desc);
  final hasHardcoreRef = hasHardcoreReferenceLink(desc);

  final isRepost = copyright == 2;
  final isVertical = width > 0 && height > 0 && height > width;
  final isNewAccount = isNewSnowflakeUid(meta.uid);
  final isEmptyDesc =
      desc.isEmpty || desc == '-' || (title.isNotEmpty && desc == title);
  final hiddenHashtagCount =
      countTitleHashtags(desc) + countTitleHashtags(dynamicText);
  final hasHiddenHashtagStuffing = hiddenHashtagCount >= 3;
  final promoHit = detectLeadGenPromoText('$desc $dynamicText');

  final hasOfficialAi = detectAiDeclarationTag(argueMsg).isNotEmpty;
  final descAigcHit = detectDescAigcSelfReport(desc);
  final aiMetaHit = detectAiProductionSignal(
    title,
    '${meta.tags} $desc $dynamicText',
  );
  final isV2HighCoinExempt =
      view >= 1000 &&
      like >= 30 &&
      (coinRatio >= 0.012 || coinLikeRatio >= 0.2);
  final isShortTemplateTalk =
      isShortTemplateDescRepeat(title, desc, durationSec) &&
      !isV2HighCoinExempt;

  final isNewsTopicPartition = _newsTopicPartitionRe.hasMatch(tname);
  final controversyThreshold = isNewsTopicPartition ? 0.5 : 0.2;
  final isNewsHotTopic =
      hasReply &&
      isNewsTopicPartition &&
      like >= 100 &&
      replyLikeRatio > 0.2 &&
      replyLikeRatio <= controversyThreshold;

  final isExtremeBacklash =
      hasReply && like >= 100 && replyLikeRatio >= 0.5 && coinLikeRatio < 0.08;
  final hasHighCommunityResonance =
      !isExtremeBacklash &&
      (dmRatio >= 0.01 || (hasShare && shareRatio >= 0.01));
  final highReplyStepThreshold = isNewsTopicPartition ? 0.65 : 0.45;
  final isControversial =
      hasReply &&
      !hasHighCommunityResonance &&
      ((like >= 100 &&
              replyLikeRatio > controversyThreshold &&
              coinLikeRatio < 0.05) ||
          (like >= 100 &&
              replyLikeRatio >= highReplyStepThreshold &&
              coinLikeRatio < 0.15) ||
          (view >= 10000 &&
              like < 100 &&
              reply >= (isNewsTopicPartition ? 150 : 80) &&
              coinRatio < 0.002));
  final isLowCoinFav =
      hasCoin &&
      hasFavorite &&
      view >= 20000 &&
      coinRatio < 0.0015 &&
      favRatio < 0.003 &&
      !(isNewsTopicPartition &&
          (isNewsHotTopic || dmRatio >= 0.0008 || replyRatio >= 0.001));
  final isWateredLowCoin =
      hasCoin &&
      !isNewsTopicPartition &&
      like >= 100 &&
      coinLikeRatio < 0.015 &&
      (durationSec == 0 || durationSec >= 120);
  final isHighViewLowInteract =
      hasCoin &&
      hasFavorite &&
      !isLowCoinFav &&
      !isWateredLowCoin &&
      view >= 50000 &&
      coinRatio <= 0.001 &&
      coinLikeRatio <= 0.06 &&
      favRatio < 0.01;
  final isLowResonance =
      hasShare && view >= 10000 && dmRatio < 0.0004 && shareRatio < 0.0004;
  final isHighSave =
      hasCoin &&
      hasFavorite &&
      view >= 1000 &&
      like >= 50 &&
      ((like >= 100 && favLikeRatio >= 0.6 && coinRatio >= 0.003) ||
          (favRatio >= 0.03 && coinRatio >= 0.005));
  final isDryGoodsHighFav = isHighSave && coinLikeRatio >= 0.22;
  final isSoftHighSave = isHighSave && !isDryGoodsHighFav;

  final riskFactors = <String>[];
  if (isVertical) riskFactors.add('竖屏');
  if (isRepost) riskFactors.add('转载');
  if (isNewAccount) riskFactors.add('新号');
  if (promoHit.isNotEmpty) riskFactors.add('简介引流');
  if (hasHiddenHashtagStuffing) riskFactors.add('藏标签');
  if (isWateredLowCoin) riskFactors.add('高赞低币');
  if (isLowResonance) riskFactors.add('低共鸣');
  if (isEmptyDesc &&
      (isVertical ||
          isRepost ||
          isNewAccount ||
          isWateredLowCoin ||
          isLowResonance)) {
    riskFactors.add('空简介');
  }

  final signals = <BbSignal>[];
  if (isControversial) {
    final ratioLabel = like >= 100
        ? '评赞${replyLikeRatio >= 1 ? '${replyLikeRatio.toStringAsFixed(1)}x' : '${(replyLikeRatio * 100).round()}%'}'
        : '异常$reply评';
    signals.add(
      BbSignal(
        text: isNewsTopicPartition ? '📰 热点争议($ratioLabel)' : '🔥 $ratioLabel',
        tone: BbSignalTone.danger,
      ),
    );
  } else if (isNewsHotTopic) {
    signals.add(const BbSignal(text: '📰 资讯热议', tone: BbSignalTone.muted));
  }
  if (promoHit.isNotEmpty) {
    signals.add(BbSignal(text: '📢 简介引流:$promoHit', tone: BbSignalTone.warn));
  }
  if (descAigcHit.isNotEmpty) {
    signals.add(const BbSignal(text: '🤖 简介AIGC声明', tone: BbSignalTone.danger));
  }
  if (isShortTemplateTalk) {
    signals.add(
      const BbSignal(text: '📝 短口播/无独立简介', tone: BbSignalTone.warn),
    );
  }
  if (hasHiddenHashtagStuffing) {
    signals.add(
      BbSignal(text: '# 藏$hiddenHashtagCount标签', tone: BbSignalTone.warn),
    );
  }
  if (isVertical) {
    signals.add(const BbSignal(text: '📱 竖屏', tone: BbSignalTone.warn));
  }
  if (isRepost) {
    signals.add(const BbSignal(text: '🔁 转载', tone: BbSignalTone.warn));
  }
  if (isWateredLowCoin) {
    signals.add(
      BbSignal(
        text: '💧 币赞${(coinLikeRatio * 100).toStringAsFixed(1)}%',
        tone: BbSignalTone.warn,
      ),
    );
  }
  if (isHighViewLowInteract) {
    signals.add(const BbSignal(text: '💧 高播低互动', tone: BbSignalTone.warn));
  }
  if (isLowResonance) {
    signals.add(const BbSignal(text: '🔇 弹转双低', tone: BbSignalTone.warn));
  }
  if (isNewAccount && riskFactors.length >= 2) {
    signals.add(const BbSignal(text: '🆕 新号', tone: BbSignalTone.warn));
  }
  if (isUpowerExclusive) {
    signals.add(const BbSignal(text: '⚡ 充电专属', tone: BbSignalTone.warn));
  }
  if (honorText.isNotEmpty) {
    signals.add(BbSignal(text: '🏆 $honorText', tone: BbSignalTone.good));
  }
  if (isFreshFastRising) {
    signals.add(
      BbSignal(
        text: '🚀 新稿发酵(${coinPerHour.round()}币/h)',
        tone: BbSignalTone.good,
      ),
    );
  }
  if (hasChapters) {
    signals.add(const BbSignal(text: '📑 章节目录', tone: BbSignalTone.good));
  }
  if (hasHardcoreRef) {
    signals.add(const BbSignal(text: '🔗 硬核外链', tone: BbSignalTone.good));
  }
  if (isCoCreation) {
    signals.add(const BbSignal(text: '🤝 联合投稿', tone: BbSignalTone.good));
  }
  if (hasSeason) {
    signals.add(
      const BbSignal(
        text: '📚 专题合集',
        tone: BbSignalTone.good,
        expandedOnly: true,
      ),
    );
  }
  if (hasSubtitle) {
    signals.add(
      const BbSignal(
        text: '📝 自带字幕',
        tone: BbSignalTone.good,
        expandedOnly: true,
      ),
    );
  }
  if (pageCount >= 2) {
    signals.add(BbSignal(text: '🗂 ${pageCount}P', tone: BbSignalTone.good));
  }
  if (hasShare && shareRatio >= 0.01 && view >= 3000) {
    signals.add(
      BbSignal(
        text: '↗ 分享${(shareRatio * 100).toStringAsFixed(1)}%',
        tone: BbSignalTone.good,
      ),
    );
  }
  if (tname.isNotEmpty) {
    signals.add(
      BbSignal(text: tname, tone: BbSignalTone.muted, isPartition: true),
    );
  }

  final isStrongReputation =
      hasCoin &&
      view >= 1000 &&
      like >= 50 &&
      (coinRatio >= 0.015 ||
          (coinRatio >= 0.007 && coinLikeRatio >= 0.25) ||
          (coinRatio >= 0.009 && coinLikeRatio >= 0.22) ||
          ((honorText.isNotEmpty || isCoCreation) &&
              coinRatio >= 0.006 &&
              coinLikeRatio >= 0.22));
  final hasHardRiskFactor =
      promoHit.isNotEmpty ||
      hasHiddenHashtagStuffing ||
      isWateredLowCoin ||
      isLowResonance;
  final baseV2Score = view > 0
      ? scoreVideoV2(
          V2ScoreInput(
            view: view,
            like: like,
            coin: coin,
            favorite: favorite,
            reply: reply,
            share: share,
            durationSec: durationSec,
            pubdate: pubdateSec,
            evaluationEpochSec: nowSec,
            tname: meta.tname,
            tid: meta.tid,
            tnameV2: meta.tnameV2,
            tidV2: meta.tidV2,
            title: title,
            desc: desc,
          ),
        ).score
      : null;
  final isLowLikeRate =
      view >= 3000 && likeRatio < 0.015 * _getViewDilutionScale(view);
  final hasHardComboRisk =
      promoHit.isNotEmpty ||
      isWateredLowCoin ||
      isLowResonance ||
      isLowLikeRate;
  final isHighScoreSoftRiskExempt =
      baseV2Score != null &&
      baseV2Score >= 60.0 &&
      (durationSec == 0 || durationSec >= 300) &&
      !hasHardComboRisk &&
      !isVertical;
  final isHighCoinAiExempt = qualifiesForAiExemption(
    view: view,
    like: like,
    coin: hasCoin ? coin : null,
  );
  final isQualityLongAiExempt =
      baseV2Score != null &&
      baseV2Score >= 60.0 &&
      durationSec >= 300 &&
      (hasChapters || hasSubtitle) &&
      favRatio >= 0.01;
  final isAiExempt = isHighCoinAiExempt || isQualityLongAiExempt;
  final isAiExemptByHighCoin = hasOfficialAi && isAiExempt;

  BbVerdict verdict = BbVerdict.normal;
  String label = '常规口碑';
  if (hasOfficialAi && !isAiExemptByHighCoin) {
    verdict = BbVerdict.aiWarn;
    label = 'AI/虚拟声明';
  } else if (descAigcHit.isNotEmpty && !isHighCoinAiExempt) {
    verdict = BbVerdict.aiWarn;
    label = '简介AIGC声明';
  } else if (aiMetaHit.isNotEmpty && !isAiExempt) {
    verdict = BbVerdict.aiWarn;
    label = '含AI:$aiMetaHit';
  } else if (isControversial && !isStrongReputation) {
    verdict = BbVerdict.lowTrust;
    label = isNewsTopicPartition ? '热点争议' : '争议预警';
  } else if (isLowCoinFav) {
    verdict = BbVerdict.lowTrust;
    label = '低币低藏';
  } else if (riskFactors.length >= 2 &&
      !isHighScoreSoftRiskExempt &&
      (!isStrongReputation || hasHardRiskFactor) &&
      (isVertical ||
          isRepost ||
          isWateredLowCoin ||
          isLowResonance ||
          promoHit.isNotEmpty ||
          hasHiddenHashtagStuffing)) {
    verdict = BbVerdict.lowTrust;
    label = '风险组合(${riskFactors.take(2).join('+')})';
  } else if (view >= 1000 &&
      like >= 50 &&
      (isStrongReputation ||
          isDryGoodsHighFav ||
          (hasCoin && hasShare && shareRatio >= 0.015 && coinRatio >= 0.006))) {
    verdict = BbVerdict.highValue;
    label = isDryGoodsHighFav && coinRatio < 0.015 ? '硬核干货' : '高含金量';
  } else if (isSoftHighSave) {
    verdict = BbVerdict.highSave;
    label = '高收藏';
  }

  return BbEngagementReport(
    view: view,
    like: like,
    hasCoin: hasCoin,
    hasFavorite: hasFavorite,
    coin: coin,
    favorite: favorite,
    danmaku: danmaku,
    reply: reply,
    share: share,
    coinRatio: coinRatio,
    favRatio: favRatio,
    likeRatio: likeRatio,
    coinLikeRatio: coinLikeRatio,
    favLikeRatio: favLikeRatio,
    dmRatio: dmRatio,
    replyRatio: replyRatio,
    replyLikeRatio: replyLikeRatio,
    shareRatio: shareRatio,
    hasReliableReplyRatio: hasReply && like >= 100 && reply > 0,
    hasHighCommunityResonance: hasHighCommunityResonance,
    hasOfficialAi: hasOfficialAi,
    isAiExemptByHighCoin: isAiExemptByHighCoin,
    descAigcHit: descAigcHit,
    isShortTemplateTalk: isShortTemplateTalk,
    aiMetaHit: aiMetaHit,
    argueMsg: argueMsg,
    isNewsTopicPartition: isNewsTopicPartition,
    isNewsHotTopic: isNewsHotTopic,
    isControversial: isControversial,
    isLowCoinFav: isLowCoinFav,
    isWateredLowCoin: isWateredLowCoin,
    isHighViewLowInteract: isHighViewLowInteract,
    isLowResonance: isLowResonance,
    isDryGoodsHighFav: isDryGoodsHighFav,
    isSoftHighSave: isSoftHighSave,
    isVertical: isVertical,
    isRepost: isRepost,
    isNewAccount: isNewAccount,
    isEmptyDesc: isEmptyDesc,
    isUpowerExclusive: isUpowerExclusive,
    hasSeason: hasSeason,
    hasSubtitle: hasSubtitle,
    hasChapters: hasChapters,
    hasHardcoreRef: hasHardcoreRef,
    isFreshFastRising: isFreshFastRising,
    coinPerHour: (coinPerHour * 10).round() / 10.0,
    promoHit: promoHit,
    hasHiddenHashtagStuffing: hasHiddenHashtagStuffing,
    riskFactors: riskFactors,
    tname: tname,
    pageCount: pageCount,
    isCoCreation: isCoCreation,
    honorText: honorText,
    signals: signals,
    verdict: verdict,
    label: label,
  );
}

/// Resolve final verdict combining L2 engagement report and V2 score.
BbVerdict resolveEffectiveVerdict(
  BbEngagementReport report,
  V2ScoreResult v2,
) {
  if (report.verdict == BbVerdict.aiWarn) return BbVerdict.aiWarn;
  final v2LowTier = v2.flags.enoughEvidence && v2.flags.lowTier;
  if (report.verdict == BbVerdict.lowTrust ||
      (v2LowTier && report.verdict != BbVerdict.highValue)) {
    return BbVerdict.lowTrust;
  }
  return report.verdict;
}

/// Whether this card should be automatically folded given user's fold level.
bool shouldAutoFoldInspect({
  required BbAutoFoldLevel level,
  required BbEngagementReport report,
  required V2ScoreResult v2,
  required bool isFollowed,
  required bool exemptFollowed,
}) {
  if (level == BbAutoFoldLevel.off) return false;
  if (exemptFollowed && isFollowed) return false;
  final effective = resolveEffectiveVerdict(report, v2);
  if (effective == BbVerdict.aiWarn) return true;
  if (level == BbAutoFoldLevel.aiAndLow && effective == BbVerdict.lowTrust) {
    return true;
  }
  return false;
}

/// Compact mobile 1-line summary (fits inside ~165dp 2-column cards with Zero CLS).
class BbCompactSummary {
  final BbVerdict verdict;
  final int score;
  final String primaryText;
  final String metricText;
  final bool showLowScoreWarn;
  final bool showAiExemptTag;

  const BbCompactSummary({
    required this.verdict,
    required this.score,
    required this.primaryText,
    required this.metricText,
    required this.showLowScoreWarn,
    required this.showAiExemptTag,
  });
}

BbCompactSummary buildCompactSummary(
  BbEngagementReport report,
  V2ScoreResult v2,
) {
  final effective = resolveEffectiveVerdict(report, v2);
  final scoreInt = v2.roundedScore;
  final coinPct = '${(report.coinRatio * 100).toStringAsFixed(1)}%';
  final coinLike = report.coinLikeRatio.toStringAsFixed(2);
  final showLowScoreWarn =
      v2.flags.enoughEvidence &&
      v2.score < 50.0 &&
      !v2.flags.protectedShortClip &&
      effective != BbVerdict.highValue &&
      effective != BbVerdict.aiWarn &&
      effective != BbVerdict.lowTrust;

  final String primaryText;
  switch (effective) {
    case BbVerdict.highValue:
      primaryText =
          report.isDryGoodsHighFav && report.coinRatio < 0.015
              ? '$scoreInt 干货'
              : '$scoreInt 含金';
    case BbVerdict.highSave:
      primaryText = '$scoreInt 收藏';
    case BbVerdict.aiWarn:
      primaryText = 'AI预警 $scoreInt';
    case BbVerdict.lowTrust:
      if (v2.flags.enoughEvidence &&
          v2.flags.lowTier &&
          report.verdict != BbVerdict.lowTrust) {
        primaryText = '低分 $scoreInt';
      } else {
        primaryText =
            report.label.length > 6
                ? report.label.substring(0, 6)
                : report.label;
      }
    case BbVerdict.normal:
      primaryText = showLowScoreWarn ? '偏低 $scoreInt' : 'V2 $scoreInt';
  }

  final String metricText;
  if (effective == BbVerdict.highValue) {
    metricText = '币$coinPct';
  } else if (effective == BbVerdict.highSave) {
    metricText = '藏${(report.favRatio * 100).toStringAsFixed(1)}%';
  } else if (report.hasReliableReplyRatio && report.replyLikeRatio >= 0.25) {
    final repStr = report.replyLikeRatio >= 1.0
        ? '${report.replyLikeRatio.toStringAsFixed(1)}x'
        : '${(report.replyLikeRatio * 100).round()}%';
    metricText = '评赞$repStr';
  } else {
    metricText = '币赞$coinLike';
  }

  return BbCompactSummary(
    verdict: effective,
    score: scoreInt,
    primaryText: primaryText,
    metricText: metricText,
    showLowScoreWarn: showLowScoreWarn,
    showAiExemptTag: report.isAiExemptByHighCoin,
  );
}
