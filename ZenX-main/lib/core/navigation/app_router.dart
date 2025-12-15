import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/workouts/presentation/screens/workout_list_screen.dart';
import '../../features/workouts/presentation/screens/edit_workout_screen.dart';
import '../../features/workouts/presentation/screens/create_workout_screen.dart';
import '../../features/workouts/presentation/screens/active_workout_screen.dart';
import '../../features/workouts/presentation/screens/create_routine_screen.dart';
import '../../features/workouts/presentation/screens/explore_routines_screen.dart';
import '../../features/exercises/presentation/screens/exercise_library_screen.dart';
import '../../features/exercises/presentation/screens/exercise_detail_screen.dart';
import '../../features/exercises/presentation/screens/create_exercise_screen.dart';
import '../../features/exercises/presentation/screens/exercise_categories_screen.dart';
import '../../features/exercises/presentation/screens/add_exercise_screen.dart';
import '../../features/exercises/presentation/screens/select_equipment_screen.dart';
import '../../features/exercises/presentation/screens/select_muscle_screen.dart';
import '../../features/exercises/presentation/screens/select_exercise_type_screen.dart';
import '../../features/analytics/presentation/screens/progress_dashboard_screen.dart';
import '../../features/analytics/presentation/screens/personal_records_screen.dart';
import '../../features/analytics/presentation/screens/volume_analysis_screen.dart';
import '../../features/analytics/presentation/screens/strength_progression_screen.dart';
import '../../features/analytics/presentation/screens/set_count_per_muscle_screen.dart';
import '../../features/analytics/presentation/screens/body_distribution_screen.dart';
import '../../features/analytics/presentation/screens/muscle_distribution_screen.dart';
import '../../features/analytics/presentation/screens/october_report_screen.dart';
import '../../features/profile/presentation/screens/user_profile_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/profile/presentation/screens/body_measurements_screen.dart';
import '../../features/profile/presentation/screens/about_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/workout_settings_screen.dart';
import '../../features/profile/presentation/screens/sounds_settings_screen.dart';
import '../../features/profile/presentation/screens/account_settings_screen.dart';
import '../../features/profile/presentation/screens/subscription_screen.dart';
import '../../features/profile/presentation/screens/notifications_settings_screen.dart';
import '../../features/profile/presentation/screens/privacy_settings_screen.dart';
import '../../features/profile/presentation/screens/units_settings_screen.dart';
import '../../features/profile/presentation/screens/language_settings_screen.dart';
import '../../features/profile/presentation/screens/apple_health_screen.dart';
import '../../features/profile/presentation/screens/integrations_screen.dart';
import '../../features/analytics/presentation/screens/statistics_screen.dart';
import '../../features/main/presentation/screens/main_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/notifications_screen.dart';
import '../../features/home/presentation/screens/search_screen.dart';
import '../../features/home/presentation/screens/invite_friends_screen.dart';
import '../../features/analytics/presentation/screens/main_exercises_screen.dart';
import '../../features/analytics/presentation/screens/calendar_screen.dart';
import '../../features/exercises/presentation/screens/leaderboard_exercises_screen.dart';
import 'route_guards.dart';

/// Application router configuration
class AppRouter {
  AppRouter._();

  /// Root navigator key
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  /// Router configuration
  static GoRouter get router => _router;

  static final _router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/auth/login',
    redirect: RouteGuards.globalRedirect,
    routes: [
      // Authentication Flow
      GoRoute(
        path: '/auth',
        redirect: (context, state) => '/auth/login',
      ),
      GoRoute(
        path: '/auth/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/auth/reset-password',
        name: 'resetPassword',
        builder: (context, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          return ResetPasswordScreen(token: token);
        },
      ),

      // Main App Flow (Requires Authentication)
      GoRoute(
        path: '/',
        redirect: (context, state) => '/home',
      ),
      ShellRoute(
        builder: (context, state, child) => MainScreen(child: child),
        redirect: (context, state) async {
          final isAuthenticated = await RouteGuards.checkAuth();
          if (!isAuthenticated) {
            return '/auth/login';
          }
          return null;
        },
        routes: [
                // Home Tab
                GoRoute(
                  path: '/home',
                  name: 'home',
                  builder: (context, state) => const HomeScreen(),
                ),
                GoRoute(
                  path: '/notifications',
                  name: 'notifications',
                  builder: (context, state) => const NotificationsScreen(),
                ),
                GoRoute(
                  path: '/search',
                  name: 'search',
                  builder: (context, state) => const SearchScreen(),
                ),
                GoRoute(
                  path: '/invite-friends',
                  name: 'inviteFriends',
                  builder: (context, state) => const InviteFriendsScreen(),
                ),

          // Workouts Tab
          GoRoute(
            path: '/workouts',
            name: 'workouts',
            builder: (context, state) => const WorkoutListScreen(),
          ),
          // Specific routes must come before parameterized routes
          GoRoute(
            path: '/workouts/create',
            name: 'createWorkout',
            builder: (context, state) => const CreateWorkoutScreen(),
          ),
          GoRoute(
            path: '/workouts/routines/create',
            name: 'createRoutine',
            builder: (context, state) => const CreateRoutineScreen(),
          ),
          GoRoute(
            path: '/workouts/routines/explore',
            name: 'exploreRoutines',
            builder: (context, state) => const ExploreRoutinesScreen(),
          ),
          GoRoute(
            path: '/workouts/active',
            name: 'activeWorkout',
            builder: (context, state) {
              final extra = state.extra;
              final List<String>? initialExercises = extra is Map<String, dynamic> 
                  ? extra['exercises'] as List<String>?
                  : null;
              return ActiveWorkoutScreen(
                workoutId: 'new',
                initialExercises: initialExercises,
              );
            },
          ),
          GoRoute(
            path: '/workouts/:id/active',
            name: 'activeWorkoutWithId',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return ActiveWorkoutScreen(workoutId: id);
            },
          ),
          GoRoute(
            path: '/workouts/:id/edit',
            name: 'editWorkout',
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? '';
              return EditWorkoutScreen(workoutId: id);
            },
          ),
          GoRoute(
            path: '/workouts/:id',
            name: 'workoutDetail',
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? '';
              // For now, redirect to edit - can be changed to detail view later
              return EditWorkoutScreen(workoutId: id);
            },
          ),

          // Exercises Tab
          GoRoute(
            path: '/exercises',
            name: 'exercises',
            builder: (context, state) => const ExerciseLibraryScreen(),
          ),
          GoRoute(
            path: '/exercises/:id',
            name: 'exerciseDetail',
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? '';
              return ExerciseDetailScreen(exerciseId: id);
            },
          ),
          GoRoute(
            path: '/exercises/create',
            name: 'createExercise',
            builder: (context, state) => const CreateExerciseScreen(),
          ),
          GoRoute(
            path: '/exercises/categories',
            name: 'exerciseCategories',
            builder: (context, state) => const ExerciseCategoriesScreen(),
          ),
          GoRoute(
            path: '/exercises/add',
            name: 'addExercise',
            builder: (context, state) => const AddExerciseScreen(),
          ),
          GoRoute(
            path: '/exercises/select-equipment',
            name: 'selectEquipment',
            builder: (context, state) => const SelectEquipmentScreen(),
          ),
          GoRoute(
            path: '/exercises/select-muscle',
            name: 'selectMuscle',
            builder: (context, state) => const SelectMuscleScreen(),
          ),
          GoRoute(
            path: '/exercises/select-exercise-type',
            name: 'selectExerciseType',
            builder: (context, state) => const SelectExerciseTypeScreen(),
          ),
          GoRoute(
            path: '/exercises/select-secondary-muscles',
            name: 'selectSecondaryMuscles',
            builder: (context, state) => const SelectMuscleScreen(), // Reuse for now
          ),
          GoRoute(
            path: '/exercises/leaderboard',
            name: 'leaderboardExercises',
            builder: (context, state) => const LeaderboardExercisesScreen(),
          ),

          // Analytics Tab
          GoRoute(
            path: '/analytics',
            name: 'analytics',
            redirect: (context, state) => '/analytics/statistics',
          ),
          GoRoute(
            path: '/analytics/dashboard',
            name: 'analyticsDashboard',
            builder: (context, state) => const ProgressDashboardScreen(),
          ),
          GoRoute(
            path: '/analytics/personal-records',
            name: 'personalRecords',
            builder: (context, state) => const PersonalRecordsScreen(),
          ),
          GoRoute(
            path: '/analytics/volume-analysis',
            name: 'volumeAnalysis',
            builder: (context, state) => const VolumeAnalysisScreen(),
          ),
          GoRoute(
            path: '/analytics/strength-progression',
            name: 'strengthProgression',
            builder: (context, state) => const StrengthProgressionScreen(),
          ),
          GoRoute(
            path: '/analytics/set-count-per-muscle',
            name: 'setCountPerMuscle',
            builder: (context, state) => const SetCountPerMuscleScreen(),
          ),
          GoRoute(
            path: '/analytics/body-distribution',
            name: 'bodyDistribution',
            builder: (context, state) => const BodyDistributionScreen(),
          ),
          GoRoute(
            path: '/analytics/muscle-distribution',
            name: 'muscleDistribution',
            builder: (context, state) => const MuscleDistributionScreen(),
          ),
          GoRoute(
            path: '/analytics/monthly-report',
            name: 'monthlyReport',
            builder: (context, state) => const OctoberReportScreen(),
          ),
          GoRoute(
            path: '/analytics/statistics',
            name: 'statistics',
            builder: (context, state) => const StatisticsScreen(),
          ),
          GoRoute(
            path: '/analytics/main-exercises',
            name: 'mainExercises',
            builder: (context, state) => const MainExercisesScreen(),
          ),
          GoRoute(
            path: '/analytics/calendar',
            name: 'calendar',
            builder: (context, state) => const CalendarScreen(),
          ),

          // Profile Tab
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const UserProfileScreen(),
          ),
          GoRoute(
            path: '/profile/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/settings/sounds',
            name: 'sounds',
            builder: (context, state) => const SoundsSettingsScreen(),
          ),
          GoRoute(
            path: '/profile/measurements',
            name: 'bodyMeasurements',
            builder: (context, state) => const BodyMeasurementsScreen(),
          ),
          GoRoute(
            path: '/profile/about',
            name: 'about',
            builder: (context, state) => const AboutScreen(),
          ),
          GoRoute(
            path: '/profile/edit',
            name: 'editProfile',
            builder: (context, state) => const EditProfileScreen(),
          ),
          GoRoute(
            path: '/profile/workout-settings',
            name: 'workoutSettings',
            builder: (context, state) => const WorkoutSettingsScreen(),
          ),
          GoRoute(
            path: '/profile/sounds-settings',
            name: 'soundsSettings',
            builder: (context, state) => const SoundsSettingsScreen(),
          ),
          GoRoute(
            path: '/profile/account-settings',
            name: 'accountSettings',
            builder: (context, state) => const AccountSettingsScreen(),
          ),
          GoRoute(
            path: '/profile/subscription',
            name: 'subscription',
            builder: (context, state) => const SubscriptionScreen(),
          ),
          GoRoute(
            path: '/profile/notifications-settings',
            name: 'notificationsSettings',
            builder: (context, state) => const NotificationsSettingsScreen(),
          ),
          GoRoute(
            path: '/profile/privacy-settings',
            name: 'privacySettings',
            builder: (context, state) => const PrivacySettingsScreen(),
          ),
          GoRoute(
            path: '/profile/units-settings',
            name: 'unitsSettings',
            builder: (context, state) => const UnitsSettingsScreen(),
          ),
          GoRoute(
            path: '/profile/language-settings',
            name: 'languageSettings',
            builder: (context, state) => const LanguageSettingsScreen(),
          ),
          GoRoute(
            path: '/profile/apple-health',
            name: 'appleHealth',
            builder: (context, state) => const AppleHealthScreen(),
          ),
          GoRoute(
            path: '/profile/integrations',
            name: 'integrations',
            builder: (context, state) => const IntegrationsScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}

