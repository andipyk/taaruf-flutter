import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../home/home_screen.dart';
import '../questionnaire/questionnaire_screen.dart';
import '../topics/topics_screen.dart';
import '../timeline/timeline_screen.dart';
import '../decision/decision_screen.dart';
import '../../core/providers/app_providers.dart';
import '../../data/local_storage/pairing_storage.dart';

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({super.key});

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  String? _currentUserId;

  final List<Widget> _screens = [
    const HomeScreen(),
    const QuestionnaireScreen(),
    const TopicsScreen(),
    const TimelineScreen(),
    const DecisionScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final userId = await PairingStorage.getCurrentUserId();
    setState(() {
      _currentUserId = userId;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index != _currentIndex) {
      HapticFeedback.selectionClick();
      setState(() {
        _currentIndex = index;
      });
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final questionRepository = ref.watch(questionRepositoryProvider);
    final topicRepository = ref.watch(topicRepositoryProvider);
    
    final questions = questionRepository.getAllQuestions();
    final topics = topicRepository.getAllTopics();
    
    // Calculate badges
    final unansweredQuestions = _currentUserId != null
        ? questions.where((q) => !q.hasAnswerFrom(_currentUserId!)).length
        : 0;
    
    final pendingTopics = topics.where((t) => !t.isDiscussed).length;

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            activeIcon: const Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: _BadgeIcon(
              icon: const Icon(Icons.quiz),
              badgeCount: unansweredQuestions > 0 ? unansweredQuestions : null,
            ),
            activeIcon: _BadgeIcon(
              icon: const Icon(Icons.quiz),
              badgeCount: unansweredQuestions > 0 ? unansweredQuestions : null,
            ),
            label: 'Pertanyaan',
          ),
          BottomNavigationBarItem(
            icon: _BadgeIcon(
              icon: const Icon(Icons.topic),
              badgeCount: pendingTopics > 0 ? pendingTopics : null,
            ),
            activeIcon: _BadgeIcon(
              icon: const Icon(Icons.topic),
              badgeCount: pendingTopics > 0 ? pendingTopics : null,
            ),
            label: 'Topik',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.timeline),
            activeIcon: const Icon(Icons.timeline),
            label: 'Timeline',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.check_circle),
            activeIcon: const Icon(Icons.check_circle),
            label: 'Keputusan',
          ),
        ],
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  final Widget icon;
  final int? badgeCount;

  const _BadgeIcon({
    required this.icon,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    if (badgeCount == null || badgeCount == 0) {
      return icon;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: -8,
          top: -4,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(
              minWidth: 16,
              minHeight: 16,
            ),
            child: Text(
              badgeCount! > 9 ? '9+' : badgeCount.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
