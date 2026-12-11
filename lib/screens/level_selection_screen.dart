import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/page_routes.dart';
import '../models/level_model.dart';
import '../services/app_services.dart';
import '../services/sound_service.dart';
import '../widgets/animated_background.dart';
import '../widgets/custom_button.dart';
import '../widgets/level_card.dart';
import 'gameplay_screen.dart';

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  final _scroll = ScrollController();
  final _sectionKeys = {for (final d in Difficulty.values) d: GlobalKey()};

  @override
  void initState() {
    super.initState();
    // Bring the current level's section into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final current = AppScope.of(context).storage.currentLevel;
      final ctx = _sectionKeys[Difficulty.forLevel(current)]?.currentContext;
      if (ctx != null && current > 20) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final storage = services.storage;
    final total = services.levels.count;
    return Scaffold(
      body: AnimatedBackground(
        animate: false,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth + 120,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      children: [
                        RoundIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back',
                          onPressed: () {
                            services.sound.play(Sfx.tap);
                            Navigator.of(context).pop();
                          },
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text('Levels', style: AppTheme.heading),
                        ),
                        const Icon(Icons.star_rounded, color: AppColors.star),
                        const SizedBox(width: 4),
                        ListenableBuilder(
                          listenable: storage,
                          builder: (_, _) => Text(
                            '${storage.totalStars} / ${total * 3}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: storage,
                      builder: (context, _) => LayoutBuilder(
                        builder: (context, c) {
                          final columns = c.maxWidth > 560
                              ? 7
                              : (c.maxWidth > 380 ? 5 : 4);
                          final current = storage.currentLevel;
                          return CustomScrollView(
                            controller: _scroll,
                            physics: const BouncingScrollPhysics(),
                            slivers: [
                              for (final d in Difficulty.values)
                                ..._section(
                                  context,
                                  d,
                                  columns,
                                  total,
                                  current,
                                ),
                              SliverToBoxAdapter(
                                child: SizedBox(
                                  height:
                                      MediaQuery.paddingOf(context).bottom + 24,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    Difficulty d,
    int columns,
    int total,
    int current,
  ) {
    final services = AppScope.of(context);
    final storage = services.storage;
    final first = d.index * 20 + 1;
    if (first > total) return const [];
    final last = (first + 19).clamp(1, total);
    final done = [
      for (var i = first; i <= last; i++)
        if (storage.isCompleted(i)) i,
    ].length;
    return [
      SliverToBoxAdapter(
        key: _sectionKeys[d],
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.snake(d.index * 2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: d.label,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                    children: [
                      TextSpan(
                        text: '   Levels $first–$last',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$done/${last - first + 1}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate((context, i) {
            final n = first + i;
            return LevelCard(
              number: n,
              stars: storage.starsFor(n),
              unlocked: storage.isUnlocked(n),
              current: n == current && !storage.isCompleted(n),
              onTap: () async {
                services.sound.play(Sfx.tap);
                await Navigator.of(context)
                    .push(fadeRoute(GameplayScreen(levelNumber: n)));
              },
            );
          }, childCount: last - first + 1),
        ),
      ),
    ];
  }
}
