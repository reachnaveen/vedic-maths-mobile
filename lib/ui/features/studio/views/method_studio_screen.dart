import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/curriculum_models.dart';
import '../../../core/animated_world_backdrop.dart';
import '../../../core/app_themes.dart';
import '../../../core/confetti_overlay.dart';
import '../../home/view_models/home_view_model.dart';
import 'drag_build_tab.dart';
import 'quiz_race_tab.dart';
import 'step_by_step_tab.dart';
import 'watch_magic_tab.dart';

class MethodStudioScreen extends StatefulWidget {
  const MethodStudioScreen({
    super.key,
    required this.methodMeta,
    required this.homeViewModel,
  });

  final MethodMeta methodMeta;
  final HomeViewModel homeViewModel;

  @override
  State<MethodStudioScreen> createState() => _MethodStudioScreenState();
}

class _MethodStudioScreenState extends State<MethodStudioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  MethodDetail? _detail;
  String? _error;
  int _localConfetti = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    widget.homeViewModel.speechService.stop();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final d = await widget.homeViewModel.curriculumRepository.loadMethod(widget.methodMeta);
      if (mounted) setState(() => _detail = d);
    } catch (e) {
      if (mounted) setState(() => _error = 'Failed to load trick: $e');
    }
  }

  void _burst() {
    setState(() => _localConfetti++);
  }

  void _goToTab(int index) {
    if (index < 0 || index >= _tabController.length) return;
    widget.homeViewModel.audioService.playPop();
    _tabController.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.homeViewModel,
      builder: (context, _) {
        final progress = widget.homeViewModel.progress;
        final world = getWorldThemeById(progress.bgTheme);
        final island = kIslandStyles[widget.methodMeta.operation] ?? kIslandStyles['multiply']!;
        final earnedStars = progress.methodStars[widget.methodMeta.id] ?? 0;
        final dark = world.isDark;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              AnimatedWorldBackdrop(
                themeId: progress.bgTheme,
                customBgTop: progress.customBgTop,
                customBgBottom: progress.customBgBottom,
                child: SafeArea(
                  child: Column(
                    children: [
                      // Top Neon Arcade Header
                      Container(
                        margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                        padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: island.gradient),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: const Color(0xFFFEF08A), width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: island.gradient.first.withValues(alpha: 0.45),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Material(
                              color: Colors.black.withValues(alpha: 0.22),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Back to Map',
                                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                                onPressed: () {
                                  widget.homeViewModel.audioService.playClick();
                                  Navigator.of(context).pop();
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(widget.methodMeta.badge.icon, style: const TextStyle(fontSize: 28)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    toFriendlyTitle(widget.methodMeta.methodName),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.fredoka(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      shadows: const [
                                        Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 1.5)),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${widget.methodMeta.gradeLabel} • ${widget.methodMeta.topic}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white.withValues(alpha: 0.96),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Live 3-Star Progress Pill
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.26),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  3,
                                  (i) => Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: i < earnedStars
                                        ? const Color(0xFFFDE047)
                                        : Colors.white.withValues(alpha: 0.4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 4 Neon Arcade Mode Tabs
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          gradient: dark
                              ? const LinearGradient(
                                  colors: [Color(0xEB220B4A), Color(0xEB181548)],
                                )
                              : null,
                          color: dark ? null : Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: dark ? const Color(0xFF38BDF8) : const Color(0xFFBAE6FD),
                            width: 2.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (dark ? const Color(0xFF38BDF8) : Colors.black)
                                  .withValues(alpha: dark ? 0.25 : 0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TabBar(
                          controller: _tabController,
                          dividerColor: Colors.transparent,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF2E93), Color(0xFFFF6D00)],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF2E93).withValues(alpha: 0.45),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor:
                              dark ? const Color(0xFFE2E8F0) : const Color(0xFF475569),
                          labelStyle: GoogleFonts.fredoka(fontSize: 12.5, fontWeight: FontWeight.w700),
                          tabs: const [
                            Tab(height: 44, text: '🎬 Watch'),
                            Tab(height: 44, text: '🧩 Drag'),
                            Tab(height: 44, text: '🪜 Steps'),
                            Tab(height: 44, text: '🏆 Quiz'),
                          ],
                        ),
                      ),

                      // Tab Views
                      Expanded(
                        child: _error != null
                            ? Center(child: Text(_error!))
                            : _detail == null
                                ? const Center(child: CircularProgressIndicator())
                                : TabBarView(
                                    controller: _tabController,
                                    children: [
                                      WatchMagicTab(
                                        method: _detail!,
                                        homeViewModel: widget.homeViewModel,
                                        onNextMode: () => _goToTab(1),
                                      ),
                                      DragBuildTab(
                                        method: _detail!,
                                        homeViewModel: widget.homeViewModel,
                                        onCelebrate: _burst,
                                        onNextMode: () => _goToTab(2),
                                      ),
                                      StepByStepTab(
                                        method: _detail!,
                                        homeViewModel: widget.homeViewModel,
                                        onCelebrate: _burst,
                                        onNextMode: () => _goToTab(3),
                                      ),
                                      QuizRaceTab(
                                        method: _detail!,
                                        homeViewModel: widget.homeViewModel,
                                        onCelebrate: _burst,
                                      ),
                                    ],
                                  ),
                      ),
                    ],
                  ),
                ),
              ),
              ConfettiOverlay(burstKey: _localConfetti),
            ],
          ),
        );
      },
    );
  }
}
