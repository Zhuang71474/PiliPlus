import 'dart:convert';
import 'dart:io';

import 'package:PiliPlus/bb_pro/quality_analyzer.dart';
import 'package:PiliPlus/bb_pro/v2_partition_tables.dart';
import 'package:PiliPlus/bb_pro/v2_scoring.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('V2 Scoring 1:1 JS Parity', () {
    test('matches golden fixture from v2Scoring.js within 1e-9', () {
      final file = File('test/bb_pro/fixtures/v2_golden.json');
      expect(file.existsSync(), isTrue);
      final List<dynamic> cases = jsonDecode(file.readAsStringSync()) as List<dynamic>;
      expect(cases.length, greaterThanOrEqualTo(10));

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

        expect(prodRes.resolvedTname, exp['resolvedTname'], reason: '$name tname');
        expect(prodRes.categoryGroup, exp['categoryGroup'], reason: '$name group');
        expect(
          (specRes.score - (exp['specScore'] as num).toDouble()).abs(),
          lessThan(1e-9),
          reason: '$name specScore mismatch: got ${specRes.score} vs ${exp['specScore']}',
        );
        expect(
          (prodRes.score - (exp['prodScore'] as num).toDouble()).abs(),
          lessThan(1e-9),
          reason: '$name prodScore mismatch: got ${prodRes.score} vs ${exp['prodScore']}',
        );
        expect(
          (prodRes.linearScore - (exp['linearScore'] as num).toDouble()).abs(),
          lessThan(1e-9),
          reason: '$name linearScore mismatch',
        );
        expect(prodRes.specPenalty, (exp['specPenalty'] as num).toDouble(), reason: '$name specPenalty');
        expect(prodRes.extraPenalty, (exp['extraPenalty'] as num).toDouble(), reason: '$name extraPenalty');
        expect(prodRes.flags.enoughEvidence, exp['enoughEvidence'], reason: '$name enoughEvidence');
        expect(prodRes.flags.isProtected, exp['isProtected'], reason: '$name isProtected');
        expect(prodRes.flags.lowEngagement, exp['lowEngagement'], reason: '$name lowEngagement');
        expect(prodRes.flags.combined, exp['combined'], reason: '$name combined');
        expect(prodRes.flags.mild, exp['mild'], reason: '$name mild');
        expect(prodRes.flags.lowTier, exp['lowTier'], reason: '$name lowTier');
        expect(prodRes.flags.warned, exp['warned'], reason: '$name warned');
        expect(prodRes.flags.descAigcHit, exp['descAigcHit'], reason: '$name descAigcHit');
        expect(prodRes.flags.shortTemplateTalk, exp['shortTemplateTalk'], reason: '$name shortTemplateTalk');
      }
    });

    test('100% partition coverage for legacy and v2 tids', () {
      final unmappedLegacy = legacyTidToTname.entries
          .where((e) => resolveCategoryGroup(e.value) == 'global')
          .toList();
      final unmappedV2 = tidV2ToTname.entries
          .where((e) => resolveCategoryGroup(e.value) == 'global')
          .toList();
      expect(unmappedLegacy, isEmpty);
      expect(unmappedV2, isEmpty);

      expect(resolveCategoryGroup('AI影像'), 'entertainment');
      expect(resolveCategoryGroup('AI影视'), 'entertainment');
      expect(resolveCategoryGroup('AI音乐'), 'entertainment');
      expect(resolveCategoryGroup('AI学习'), 'tech_commentary');
      expect(resolveCategoryGroup('野生技术协会'), 'knowledge');
    });

    test('Fix #1 desc AIGC self-report guards & multi-model match', () {
      expect(
        detectDescAigcSelfReport(
          '本视频的剪辑、渲染、配音由 DeepSeek V4.1 Flash 1017 和 Kimi K3.1 Pro 联合完成。',
        ),
        isNotEmpty,
      );
      expect(detectDescAigcSelfReport('文案由Kimi自动生成，配音为AI配音'), isNotEmpty);
      expect(
        detectDescAigcSelfReport('手把手教你本地部署 DeepSeek R1 与 Kimi API 对比测评'),
        isEmpty,
      );
      expect(
        detectDescAigcSelfReport('本视频非AI配音，绝无AI生成内容，全程纯手动剪辑'),
        isEmpty,
      );
      expect(
        detectDescAigcSelfReport('手把手教你如何识别AI生成视频与AI配音的原理分析'),
        isEmpty,
      );
    });

    test('Fix #2 short template talk coin-only exemption', () {
      expect(
        isShortTemplateDescRepeat(
          '学会不动声色的报复那个恶人！',
          '学会不动声色的报复那个恶人',
          180,
        ),
        isTrue,
      );
      expect(
        isShortTemplateDescRepeat(
          '学会不动声色的报复那个恶人',
          '学会不动声色的报复那个恶人',
          360,
        ),
        isFalse,
      );
    });
  });

  group('Quality Analyzer & Comment Classifiers', () {
    test('detectAiDeclarationTag respects negations', () {
      expect(detectAiDeclarationTag('包含AI生成内容'), '包含AI生成内容');
      expect(detectAiDeclarationTag('本视频不含AI生成内容'), isEmpty);
      expect(detectAiDeclarationTag('未使用AI配音，真人实拍'), isEmpty);
    });

    test('high-coin AI exemption keeps video out of aiWarn', () {
      final report = analyzeEngagementQuality(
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
      expect(report.hasOfficialAi, isTrue);
      expect(report.isAiExemptByHighCoin, isTrue);
      expect(report.verdict, isNot(BbVerdict.aiWarn));
    });

    test('L1 filter catches bluray spam, multi-hashtag, numeric author, clickbait', () {
      expect(evaluateL1Block(title: '电影完整版 4K 蓝光原盘'), '蓝光洗稿特征');
      expect(evaluateL1Block(title: '标题 #标签一 #标签二 #标签三'), '多标签搬运/矩阵号');
      expect(evaluateL1Block(title: '正常标题', author: 'bili_882910'), '数字营销/切片号');
      expect(evaluateL1Block(title: '【震惊】必看！！！！'), '标题党排版');
      expect(
        evaluateL1Block(
          title: '【震惊】必看！！！！',
          isFollowed: true,
          exemptFollowed: true,
        ),
        isNull,
      );
    });

    test('comment warning & hidden tag classifiers', () {
      expect(classifyHiddenTag('AI生成', '日常短剧'), 'ai');
      expect(classifyHiddenTag('AI生成', '手把手教你部署开源AI生成工作流教程'), isEmpty);
      expect(classifyHiddenTag('AI', '大模型原理'), isEmpty);
      expect(
        classifyCommentWarning('同款链接见置顶 b23.tv/mall-abc')?.kind,
        BbCommentWarningKind.commerce,
      );
      expect(
        classifyCommentWarning('纯属胡扯，作为从业者来说完全搞反了')?.kind,
        BbCommentWarningKind.debunk,
      );
      expect(
        isQualityNoteComment(
          '整理如下完整笔记：\n01:20 第一部分背景介绍非常详细\n05:45 第二部分原理解析与对比总结\n12:10 第三部分结论与实操建议',
        ),
        isTrue,
      );
    });
  });
}
