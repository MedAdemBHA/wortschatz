import 'package:go_router/go_router.dart';
import '../../features/home/presentation/screens/main_scaffold.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/decks/presentation/screens/decks_list_screen.dart';
import '../../features/decks/presentation/screens/deck_detail_screen.dart';
import '../../features/cards/presentation/screens/add_card_screen.dart';
import '../../features/review/presentation/screens/review_session_screen.dart';
import '../../features/practice/models/practice_config.dart';
import '../../features/practice/presentation/screens/practice_screen.dart';
import '../../features/practice/presentation/screens/practice_session_screen.dart';
import '../../features/practice/presentation/screens/conjugation_practice_screen.dart';
import '../../features/practice/presentation/screens/stammformen_practice_screen.dart';
import '../../features/practice/presentation/screens/speaking_practice_screen.dart';
import '../../features/practice/presentation/screens/gender_practice_screen.dart';
import '../../features/practice/logic/typing_exercise.dart';
import '../../features/practice/logic/cloze_exercise.dart';
import '../../features/statistics/presentation/screens/stats_screen.dart';
import '../../features/statistics/presentation/screens/history_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../shared/models/card.dart';

GoRouter buildRouter({String initialLocation = '/splash'}) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) => MainScaffold(child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: '/decks',
              builder: (context, state) => const DecksListScreen(),
            ),
            GoRoute(
              path: '/practice',
              builder: (context, state) => const PracticeScreen(),
            ),
            GoRoute(
              path: '/stats',
              builder: (context, state) => const StatsScreen(),
            ),
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/decks/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return DeckDetailScreen(deckId: id);
          },
        ),
        GoRoute(
          path: '/decks/:id/add',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            final typeStr = state.uri.queryParameters['type'];
            CardType? initialType;
            if (typeStr != null) {
              initialType = CardType.values.firstWhere(
                (t) => t.name == typeStr,
                orElse: () => CardType.sentence,
              );
            }
            return AddCardScreen(deckId: id, initialType: initialType);
          },
        ),
        GoRoute(
          path: '/decks/:id/cards/:cardId',
          builder: (context, state) {
            final deckId = int.parse(state.pathParameters['id']!);
            final cardId = int.parse(state.pathParameters['cardId']!);
            return AddCardScreen(deckId: deckId, editCardId: cardId);
          },
        ),
        GoRoute(
          path: '/review/:deckId',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['deckId']!);
            return ReviewSessionScreen(deckId: id);
          },
        ),
        GoRoute(
          path: '/review',
          builder: (context, state) => ReviewSessionScreen(
            deckId: null,
            config: state.extra as PracticeConfig?,
          ),
        ),
        GoRoute(
          path: '/practice/typing',
          builder: (context, state) {
            final config = state.extra as PracticeConfig?;
            return PracticeSessionScreen(
              exercise: TypingExercise(reverse: config?.reverse ?? false),
              config: config,
            );
          },
        ),
        GoRoute(
          path: '/practice/cloze',
          builder: (context, state) => PracticeSessionScreen(
            exercise: const ClozeExercise(),
            config: state.extra as PracticeConfig?,
          ),
        ),
        GoRoute(
          path: '/practice/conjugation',
          builder: (context, state) => ConjugationPracticeScreen(
            config: state.extra as PracticeConfig?,
          ),
        ),
        GoRoute(
          path: '/practice/stammformen',
          builder: (context, state) => StammformenPracticeScreen(
            config: state.extra as PracticeConfig?,
          ),
        ),
        GoRoute(
          path: '/practice/speaking',
          builder: (context, state) => SpeakingPracticeScreen(
            config: state.extra as PracticeConfig?,
          ),
        ),
        GoRoute(
          path: '/practice/gender',
          builder: (context, state) => GenderPracticeScreen(
            config: state.extra as PracticeConfig?,
          ),
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => const HistoryScreen(),
        ),
      ],
    );
