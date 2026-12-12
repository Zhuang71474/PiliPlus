import 'dart:convert';
import 'dart:io';

import 'package:PiliPlus/bb_pro/quality_analyzer.dart';
import 'package:PiliPlus/bb_pro/v2_partition_tables.dart';
import 'package:PiliPlus/bb_pro/v2_scoring.dart';

int _passed = 0;
int _failed = 0;

void _check(bool condition, String message) {
  if (condition) {
    _passed++;
  } else {
    _failed++;
    stderr.writeln('FAIL: $message');
  }
}

void _checkEq(Object? actual, Object? expected, String message) {
  _check(actual == expected, '$message (got: $actual, expected: $expected)');
}

void _checkClose(double actual, double expected, double eps, String message) {
  final diff = (actual - expected).abs();
  _check(
    diff < eps,
    '$message (got: $actual, expected: $expected, diff: $diff)',
  );
}

void main() {
  // 1. V2 golden parity against original JS v2Scoring.js (< 1e-9)
  final file = File('test/bb_pro/fixtures/v2_golden.json');
  _check(file.existsSync(), 'v2_golden.json must exist');
  final cases = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  _check(cases.length >= 10, 'v2_golden.json should have >= 10 cases');

  for (final raw in cases) {
    final tc = raw as Map<String, dynamic>;
    final name = tc['name'] as String;
    final inp = tc['input'] as Map<String, dynamic>;
    final exp = tc['expected'] as Map<String, dynamic>;

    final warningTags = ((inp['warning_tags'] as List<dynamic>?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final topComments = ((inp['top_comments'] as List<dynamic>?) ?? const [])
        .map((e) {
          final m = e as Map<String, dynamic>;
          return V2CommentSummary(
            isPinned: m['is_pinned'] == true,
            hasAdLink: m['has_ad_link'] == true,
          );
        })
        .toList();

    V2ScoreInput makeInput(bool applyFixes) => V2ScoreInput(
      view: (inp['view'] as num?) ?? 0,
      like: (inp['like'] as num?) ?? 0,
      coin: (inp['coin'] as num?) ?? 0,
      favorite: (inp['favorite'] as num?) ?? 0,
      reply: (inp['reply'] as num?) ?? 0,
      share: (inp['share'] as num?) ?? 0,
      durationSec: (inp['duration_sec'] as num?) ?? 0,
      pubdate: (inp['pubdate'] as int?) ?? 0,
      evaluationEpochSec: inp['evaluation_epoch_s'] as int?,
      hasQualityNote: inp['has_quality_note'] == true,
      tname: inp['tname'] as String?,
      tid: inp['tid'] as int?,
      tnameV2: inp['tname_v2'] as String?,
      tidV2: inp['tid_v2'] as int?,
      title: inp['title'] as String?,
      desc: inp['desc'] as String?,
      warningTags: warningTags,
      topComments: topComments,
      applyDeterministicFixes: applyFixes,
    );

    final specRes = scoreVideoV2(makeInput(false));
    final prodRes = scoreVideoV2(makeInput(true));

    _checkEq(prodRes.resolvedTname, exp['resolvedTname'], '$name tname');
    _checkEq(prodRes.categoryGroup, exp['categoryGroup'], '$name group');
    _checkClose(
      specRes.score,
      (exp['specScore'] as num).toDouble(),
      1e-9,
      '$name specScore',
    );
    _checkClose(
      prodRes.score,
      (exp['prodScore'] as num).toDouble(),
      1e-9,
      '$name prodScore',
    );
    _checkClose(
      prodRes.linearScore,
      (exp['linearScore'] as num).toDouble(),
      1e-9,
      '$name linearScore',
    );
    _checkEq(
      prodRes.specPenalty,
      (exp['specPenalty'] as num).toDouble(),
      '$name specPenalty',
    );
    _checkEq(
      prodRes.extraPenalty,
      (exp['extraPenalty'] as num).toDouble(),
      '$name extraPenalty',
    );
    _checkEq(
      prodRes.flags.enoughEvidence,
      exp['enoughEvidence'],
      '$name enoughEvidence',
    );
    _checkEq(
      prodRes.flags.isProtected,
      exp['isProtected'],
      '$name isProtected',
    );
    _checkEq(
      prodRes.flags.protectedShortClip,
      exp['protectedShortClip'] ?? false,
      '$name protectedShortClip',
    );
    _checkEq(
      prodRes.flags.lowEngagement,
      exp['lowEngagement'],
      '$name lowEngagement',
    );
    _checkEq(prodRes.flags.combined, exp['combined'], '$name combined');
    _checkEq(prodRes.flags.mild, exp['mild'], '$name mild');
    _checkEq(prodRes.flags.lowTier, exp['lowTier'], '$name lowTier');
    _checkEq(prodRes.flags.warned, exp['warned'], '$name warned');
    _checkEq(
      prodRes.flags.descAigcHit,
      exp['descAigcHit'],
      '$name descAigcHit',
    );
    _checkEq(
      prodRes.flags.shortTemplateTalk,
      exp['shortTemplateTalk'],
      '$name shortTemplateTalk',
    );
  }

  // 2. 100% partition coverage for legacy and v2 tids
  final unmappedLegacy = legacyTidToTname.entries
      .where((e) => resolveCategoryGroup(e.value) == 'global')
      .toList();
  final unmappedV2 = tidV2ToTname.entries
      .where((e) => resolveCategoryGroup(e.value) == 'global')
      .toList();
  _check(unmappedLegacy.isEmpty, 'unmappedLegacy: $unmappedLegacy');
  _check(unmappedV2.isEmpty, 'unmappedV2: $unmappedV2');
  _checkEq(resolveCategoryGroup('AI影像'), 'entertainment', 'AI影像 group');
  _checkEq(resolveCategoryGroup('AI影视'), 'entertainment', 'AI影视 group');
  _checkEq(resolveCategoryGroup('AI音乐'), 'entertainment', 'AI音乐 group');
  _checkEq(resolveCategoryGroup('AI学习'), 'tech_commentary', 'AI学习 group');
  _checkEq(resolveCategoryGroup('野生技术协会'), 'knowledge', '野生技术协会 group');

  // 3. Fix #1 desc AIGC self-report guards & multi-model match
  _check(
    detectDescAigcSelfReport(
      '本视频的剪辑、渲染、配音由 DeepSeek V4.1 Flash 1017 和 Kimi K3.1 Pro 联合完成。',
    ).isNotEmpty,
    'detect multi-model AIGC self-report',
  );
  _check(
    detectDescAigcSelfReport('文案由Kimi自动生成，配音为AI配音').isNotEmpty,
    'detect Kimi + AI配音',
  );
  _check(
    detectDescAigcSelfReport('手把手教你本地部署 DeepSeek R1 与 Kimi API 对比测评').isEmpty,
    'guard tutorial/review',
  );
  _check(
    detectDescAigcSelfReport('本视频非AI配音，绝无AI生成内容，全程纯手动剪辑').isEmpty,
    'guard negation',
  );
  _check(
    detectDescAigcSelfReport('手把手教你如何识别AI生成视频与AI配音的原理分析').isEmpty,
    'guard identification tutorial',
  );

  // 4. Fix #2 short template talk
  _check(
    isShortTemplateDescRepeat(
      '学会不动声色的报复那个恶人！',
      '学会不动声色的报复那个恶人',
      180,
    ),
    'detect short repeated desc',
  );
  _check(
    !isShortTemplateDescRepeat(
      '学会不动声色的报复那个恶人',
      '学会不动声色的报复那个恶人',
      360,
    ),
    'ignore >=300s repeated desc',
  );

  // 5. AI declaration & high-coin exemption
  _checkEq(detectAiDeclarationTag('包含AI生成内容'), '包含AI生成内容', 'AI decl match');
  _checkEq(detectAiDeclarationTag('本视频不含AI生成内容'), '', 'AI decl negation 1');
  _checkEq(detectAiDeclarationTag('未使用AI配音，真人实拍'), '', 'AI decl negation 2');

  final exemptReport = analyzeEngagementQuality(
    const BbEngagementStat(
      view: 20000,
      like: 500,
      coin: 150,
      favorite: 300,
      danmaku: 100,
      reply: 30,
      share: 20,
    ),
    const BbEngagementMeta(
      title: '哲学短剧实验',
      argueMsg: '包含AI生成内容',
      durationSec: 600,
      tname: '日常',
    ),
  );
  _check(exemptReport.hasOfficialAi, 'exempt hasOfficialAi');
  _check(exemptReport.isAiExemptByHighCoin, 'exempt isAiExemptByHighCoin');
  _check(
    exemptReport.verdict != BbVerdict.aiWarn,
    'high-coin AI video must not be aiWarn',
  );

  // 6. L1 filters
  _checkEq(evaluateL1Block(title: '电影完整版 4K 蓝光原盘'), '蓝光洗稿特征', 'L1 bluray');
  _checkEq(
    evaluateL1Block(title: '标题 #标签一 #标签二 #标签三'),
    '多标签搬运/矩阵号',
    'L1 crosspost hashtags',
  );
  _checkEq(
    evaluateL1Block(title: '正常标题', author: 'bili_882910'),
    '数字营销/切片号',
    'L1 numeric author',
  );
  _checkEq(evaluateL1Block(title: '【震惊】必看！！！！'), '标题党排版', 'L1 clickbait');
  _checkEq(
    evaluateL1Block(
      title: '【震惊】必看！！！！',
      isFollowed: true,
      exemptFollowed: true,
    ),
    null,
    'L1 followed exempt',
  );
  _check(
    evaluateL1Block(title: '豆包给我生成的王者荣耀五杀视频') != null,
    'L1 catches colloquial AI tool generation',
  );
  _checkEq(
    evaluateL1Block(title: '手把手教你用豆包生成高清视频教程'),
    null,
    'L1 exempts AI tutorial',
  );

  // 7. Comment warning & hidden tag classifiers
  _checkEq(classifyHiddenTag('AI生成', '日常短剧'), 'ai', 'tag AI生成');
  _checkEq(
    classifyHiddenTag('AI生成', '手把手教你部署开源AI生成工作流教程'),
    '',
    'tag AI生成 tutorial exempt',
  );
  _checkEq(classifyHiddenTag('AI', '大模型原理'), '', 'bare AI tag safe');
  _checkEq(
    classifyCommentWarning('同款链接见置顶 b23.tv/mall-abc')?.kind,
    BbCommentWarningKind.commerce,
    'comment commerce',
  );
  _checkEq(
    classifyCommentWarning('纯属胡扯，作为从业者来说完全搞反了')?.kind,
    BbCommentWarningKind.debunk,
    'comment debunk',
  );
  _check(
    isQualityNoteComment(
      '整理如下完整笔记：\n01:20 第一部分背景介绍非常详细\n05:45 第二部分原理解析与对比总结\n12:10 第三部分结论与实操建议',
    ),
    'quality note comment',
  );

  // 8. V3-D model version & Holdout v2 rule fixes
  _checkEq(v2ModelVersion, 'v3', 'model version is v3');
  _checkEq(
    detectLeadGenPromoText('全网中文最好的韩国人up主 商务vx：arsenalfv'),
    '',
    'business contact 商务vx exempt',
  );
  _checkEq(
    detectLeadGenPromoText('正经社科频道 商务合作v：YEJUNXshi'),
    '',
    'business contact 商务合作v exempt',
  );
  _checkEq(
    detectLeadGenPromoText('上海主城区好房子，首付90万起，私信66拿项目资料。'),
    '私信66拿项目资料',
    'real-estate DM lead-gen caught',
  );
  _checkEq(
    detectAiProductionSignal(
      '不许重生逆袭了！短剧团队几乎全面亏损，聊聊AI短剧行业底层逻辑',
      '短剧 AI AI短剧 行业 底层逻辑',
    ),
    '',
    'AI industry analysis exempt',
  );
  _checkEq(resolveTname('日常', 21, '', 2088), '社会观察', 'tid_v2 overrides 日常');
  _checkEq(resolveTname('搞笑', 138, '', 2207), '梗百科', 'tid_v2 2207 mapped');
  _checkEq(
    resolveCategoryGroup('搞笑', 138, '', 2207),
    'entertainment',
    'tid_v2 2207 entertainment group',
  );

  final mrBeastReport = analyzeEngagementQuality(
    const BbEngagementStat(
      view: 215937,
      like: 7002,
      coin: 794,
      favorite: 1990,
      danmaku: 1200,
      reply: 496,
      share: 342,
    ),
    const BbEngagementMeta(
      title: '在GTA6里赚多少钱我都兑现，前提是不能违法',
      desc: '挑战 #GTA6 #MrBeast #挑战 #游戏 #实况',
      tname: '单机游戏',
      tid: 17,
      tidV2: 2079,
      durationSec: 2501,
      copyright: 3,
      uid: '3707039702321329',
    ),
  );
  _checkEq(
    mrBeastReport.verdict,
    BbVerdict.normal,
    '70-score long video with 新号+藏标签 protected from lowTrust',
  );

  final scienceAiReport = analyzeEngagementQuality(
    const BbEngagementStat(
      view: 1653842,
      like: 30306,
      coin: 3785,
      favorite: 18143,
      danmaku: 1985,
      reply: 6765,
      share: 3639,
    ),
    const BbEngagementMeta(
      title: '扛过零下20℃，怎么栽在了南方的冬天？',
      desc: '00:00 序 00:48 一 · 湿空气背了黑锅 01:53 二 · 破甲黑手',
      tname: '科学科普',
      tid: 201,
      tidV2: 2094,
      argueMsg: '内容疑似包含AI生成内容',
      durationSec: 639,
      hasSubtitle: true,
      uid: '428870',
    ),
  );
  _check(
    scienceAiReport.isAiExemptByHighCoin &&
        scienceAiReport.verdict != BbVerdict.aiWarn,
    'high-craft long science video exempt from aiWarn',
  );

  stdout.writeln('bb_pro verification: $_passed passed, $_failed failed');
  if (_failed > 0) {
    exit(1);
  }
}
