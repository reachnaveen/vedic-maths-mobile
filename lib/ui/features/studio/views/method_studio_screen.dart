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

  @override
  Widget build(BuildContext context) {
    final progress = widget.homeViewModel.progress;
    final island = kIslandStyles[widget.methodMeta.operation] ?? kIslandStyles['multiply']!;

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
                  // Top Toy Theater Header
                  Container(
                    margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    padding: const EdgeInsets.fromLTRB(8, 10, 14, 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: island.gradient),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                          onPressed: () {
                            widget.homeViewModel.audioService.playClick();
                            Navigator.of(context).pop();
                          },
                        ),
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
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${widget.methodMeta.gradeLabel} • ${widget.methodMeta.topic}',
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white.withValues(alpha: 0.92),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 4 Kid-Friendly Mode Tabs
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFBAE6FD), width: 2),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: const Color(0xFF475569),
                      labelStyle: GoogleFonts.fredoka(fontSize: 12.5, fontWeight: FontWeight.w700),
                      tabs: const [
                        Tab(text: '🎬 Watch'),
                        Tab(text: '🧩 Drag'),
                        Tab(text: '🪜 Steps'),
                        Tab(text: '🏆 Quiz'),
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
                                  ),
                                  DragBuildTab(
                                    method: _detail!,
                                    homeViewModel: widget.homeViewModel,
                                    onCelebrate: _burst,
                                  ),
                                  StepByStepTab(
                                    method: _detail!,
                                    homeViewModel: widget.homeViewModel,
                                    onCelebrate: _burst,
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
  }
}
