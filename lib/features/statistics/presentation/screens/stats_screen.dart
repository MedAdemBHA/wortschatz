import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/card.dart';
import '../../../review/data/review_repository.dart';
import '../../../review/presentation/providers/review_provider.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.strings;
    final stats = ref.watch(statsProvider);
    final streak = ref.watch(streakProvider);
    final daily = ref.watch(dailyReviewsProvider);
    final activity90 = ref.watch(dailyActivity90Provider);
    final difficult = ref.watch(difficultCardsProvider);
    final hasNoCards = stats.asData?.value['total'] == 0;

    return Scaffold(
      appBar: AppBar(title: Text(s.stats)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(statsProvider);
          ref.invalidate(streakProvider);
          ref.invalidate(dailyReviewsProvider);
          ref.invalidate(dailyActivity90Provider);
          ref.invalidate(difficultCardsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── 2×2 Stat tiles ──────────────────────────────
            Text(
              s.yourProgress,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            stats.when(
              data: (st) {
                final total = st['total'] ?? 0;
                if (total == 0) return _StatsEmptyState(strings: s);
                final masteredValue = total < 5
                    ? '${st['mastered'] ?? 0} / $total'
                    : '${(((st['mastered'] ?? 0) / total) * 100).round()}%';
                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _BigStat(
                      icon: '📚',
                      value: '$total',
                      label: s.totalCards,
                      color: AppColors.primary,
                    ),
                    _BigStat(
                      icon: '✅',
                      value: masteredValue,
                      label: total < 5 ? '${s.mastered} / $total' : s.mastered,
                      color: AppColors.success,
                    ),
                    streak.when(
                      data: (count) => _BigStat(
                        icon: '🔥',
                        value: '$count',
                        label: s.dayStreak,
                        color: AppColors.warning,
                      ),
                      loading: () => const _BigStatLoading(),
                      error: (e, _) => const SizedBox(),
                    ),
                    _BigStat(
                      icon: '📖',
                      value: '${st['learning'] ?? 0}',
                      label: total < 5 ? '${s.learning} / $total' : s.learning,
                      color: const Color(0xFF8B5CF6),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('${s.genericError}: $e'),
            ),
            if (!hasNoCards) ...[
              const SizedBox(height: 24),

              // ── Progress bars ───────────────────────────────
              stats.when(
                data: (st) {
                  final total = st['total'] ?? 0;
                  if (total == 0) return const SizedBox.shrink();
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            total < 5 ? '${s.yourCards} ($total)' : s.yourCards,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          _StatusBar(
                            label: s.statusMastered,
                            value: st['mastered'] ?? 0,
                            total: total,
                            color: AppColors.success,
                            showPercent: total >= 5,
                          ),
                          const SizedBox(height: 8),
                          _StatusBar(
                            label: s.statusLearning,
                            value: st['learning'] ?? 0,
                            total: total,
                            color: AppColors.warning,
                            showPercent: total >= 5,
                          ),
                          const SizedBox(height: 8),
                          _StatusBar(
                            label: s.statusNew,
                            value: st['new'] ?? 0,
                            total: total,
                            color: AppColors.primary,
                            showPercent: total >= 5,
                          ),
                        ],
                      ),
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (e, _) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),

              // ── Line chart ──────────────────────────────────
              Text(
                s.dailyReviewsLabel,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 180,
                    child: daily.when(
                      data: (counts) {
                        if (counts.every((c) => c == 0)) {
                          return Center(
                            child: Text(
                              s.noActivityYet,
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant),
                            ),
                          );
                        }
                        final maxVal = counts.reduce((a, b) => a > b ? a : b);
                        return LineChart(LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval:
                                maxVal > 0 ? (maxVal / 4).ceilToDouble() : 1,
                            getDrawingHorizontalLine: (v) => FlLine(
                              color: Theme.of(context).dividerColor,
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                interval: maxVal > 0
                                    ? (maxVal / 4).ceilToDouble()
                                    : 1,
                                getTitlesWidget: (v, _) => Text(
                                  '${v.toInt()}',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant),
                                ),
                              ),
                            ),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: counts
                                  .asMap()
                                  .entries
                                  .map((e) => FlSpot(
                                      e.key.toDouble(), e.value.toDouble()))
                                  .toList(),
                              isCurved: true,
                              color: AppColors.primary,
                              barWidth: 3,
                              dotData: FlDotData(
                                show: true,
                                checkToShowDot: (spot, _) => spot.y > 0,
                                getDotPainter: (spot, _, __, ___) =>
                                    FlDotCirclePainter(
                                  radius: 4,
                                  color: AppColors.primary,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                ),
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.primary.withOpacity(0.12),
                              ),
                            ),
                          ],
                        ));
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Text(s.genericError),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Activity heatmap ────────────────────────────
              Text(
                s.activity,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: activity90.when(
                    data: (counts) => _ActivityHeatmap(counts: counts),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text(s.genericError),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Difficult cards ─────────────────────────────
              difficult.when(
                data: (list) {
                  if (list.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.difficultCards,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () => context.push('/review'),
                            child: Text(s.reviewAllDifficult),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.difficultCardsSubtitle,
                        style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      ...list.map((item) => _DifficultCardTile(
                            front: item['front'] as String,
                            back: item['back'] as String,
                            type: item['type'] as String,
                            missCount: (item['miss_count'] as int?) ?? 0,
                            missLabel: s.missedLabel,
                          )),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (e, _) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),
              _RecentSessionsSection(strings: s),
            ],
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

// ── Widgets ──────────────────────────────────────────────────────

class _StatsEmptyState extends StatelessWidget {
  final AppStrings strings;

  const _StatsEmptyState({required this.strings});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('📚', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              strings.noCardsYet,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              strings.noCardsSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/decks'),
                    icon: const Icon(Icons.add),
                    label: Text(strings.addPaper),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/settings'),
                    icon: const Icon(Icons.upload_file_rounded),
                    label: Text(strings.importData),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityHeatmap extends StatelessWidget {
  final List<int> counts;
  const _ActivityHeatmap({required this.counts});

  @override
  Widget build(BuildContext context) {
    final maxVal = counts.isEmpty ? 1 : counts.reduce((a, b) => a > b ? a : b);
    // Show 13 weeks (91 days) in a grid: 7 rows × 13 cols
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 13,
            crossAxisSpacing: 3,
            mainAxisSpacing: 3,
            childAspectRatio: 1,
          ),
          itemCount: counts.length,
          itemBuilder: (ctx, i) {
            final c = counts[i];
            final intensity = maxVal == 0 ? 0.0 : c / maxVal;
            return Container(
              decoration: BoxDecoration(
                color: c == 0
                    ? Theme.of(context).dividerColor
                    : AppColors.primary.withOpacity(0.2 + 0.8 * intensity),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text('少',
                style: TextStyle(
                    fontSize: 10,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(width: 4),
            ...List.generate(5, (i) {
              final intensity = (i + 1) / 5;
              return Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2 + 0.8 * intensity),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
            const SizedBox(width: 4),
            Text('多',
                style: TextStyle(
                    fontSize: 10,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }
}

class _DifficultCardTile extends StatelessWidget {
  final String front, back, type;
  final int missCount;
  final String missLabel;

  const _DifficultCardTile({
    required this.front,
    required this.back,
    required this.type,
    required this.missCount,
    required this.missLabel,
  });

  @override
  Widget build(BuildContext context) {
    final cardType = CardType.values.firstWhere(
      (t) => t.name == type,
      orElse: () => CardType.sentence,
    );
    String icon;
    Color color;
    switch (cardType) {
      case CardType.verb:
        icon = '⚡';
        color = const Color(0xFF8B5CF6);
        break;
      case CardType.noun:
        icon = '📝';
        color = AppColors.success;
        break;
      case CardType.preposition:
        icon = '🔗';
        color = AppColors.primary;
        break;
      case CardType.sentence:
        icon = '💬';
        color = AppColors.warning;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child:
              Center(child: Text(icon, style: const TextStyle(fontSize: 18))),
        ),
        title: Text(front,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(back,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$missCount $missLabel',
            style: const TextStyle(
              color: AppColors.error,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _BigStat extends StatelessWidget {
  final String icon, value, label;
  final Color color;

  const _BigStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _BigStatLoading extends StatelessWidget {
  const _BigStatLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  final String label;
  final int value;
  final int total;
  final Color color;
  final bool showPercent;

  const _StatusBar({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
    this.showPercent = true,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : value / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(showPercent ? '$value (${(ratio * 100).toInt()}%)' : '$value',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: Theme.of(context).dividerColor,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

// ── Recent Sessions ───────────────────────────────────────────────

class _RecentSessionsSection extends StatefulWidget {
  final AppStrings strings;
  const _RecentSessionsSection({required this.strings});

  @override
  State<_RecentSessionsSection> createState() => _RecentSessionsSectionState();
}

class _RecentSessionsSectionState extends State<_RecentSessionsSection> {
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sessions = await ReviewRepository().getRecentSessions(limit: 5);
    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    if (_loading) return const SizedBox.shrink();
    if (_sessions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.sessionHistory,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => context.push('/history'),
              child: Text(s.seeHistory),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._sessions.map((session) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _CompactSessionTile(session: session, strings: s),
            )),
      ],
    );
  }
}

class _CompactSessionTile extends StatelessWidget {
  final Map<String, dynamic> session;
  final AppStrings strings;

  const _CompactSessionTile({
    required this.session,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final startedAt = session['started_at'] as int;
    final endedAt = session['ended_at'] as int?;
    final cardsReviewed = (session['cards_reviewed'] as int?) ?? 0;
    final correctCount = (session['correct_count'] as int?) ?? 0;

    final date = DateTime.fromMillisecondsSinceEpoch(startedAt);
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    final timeStr = '$h:$m';
    final dateStr = '${date.day}/${date.month}/${date.year}';

    final int? durationMinutes =
        endedAt != null ? ((endedAt - startedAt) / 60000).floor() : null;

    final int percent =
        cardsReviewed > 0 ? ((correctCount / cardsReviewed) * 100).round() : 0;

    final scoreColor = percent >= 70
        ? AppColors.success
        : percent >= 50
            ? AppColors.warning
            : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: scoreColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$percent%',
              style: TextStyle(
                color: scoreColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$dateStr  $timeStr',
              style: const TextStyle(fontSize: 13),
            ),
          ),
          Text(
            '📚 $cardsReviewed',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
          ),
          if (durationMinutes != null) ...[
            const SizedBox(width: 8),
            Text(
              '⏱️ ${durationMinutes > 0 ? '$durationMinutes د' : '< 1 د'}',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
