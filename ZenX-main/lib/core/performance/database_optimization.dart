import 'package:drift/drift.dart';

/// Database optimization utilities for Drift database
/// 
/// This class provides helper methods for:
/// - Creating indexes on tables for better query performance
/// - Batch inserting data efficiently
/// - Paginating queries
/// 
/// Usage:
/// ```dart
/// // Create index
/// DatabaseOptimization.createIndex('idx_workout_user', workouts, workouts.userId);
/// 
/// // Batch insert
/// await DatabaseOptimization.batchInsert(db, workouts, workoutList, batchSize: 50);
/// 
/// // Paginate query
/// final paginatedQuery = DatabaseOptimization.paginate(
///   db.select(db.workouts)..where((w) => w.userId.equals(userId)),
///   limit: 20,
///   offset: 0,
/// );
/// ```
class DatabaseOptimization {
  DatabaseOptimization._();

  /// Create index on column for better query performance
  /// 
  /// Example indexes to create:
  /// - workouts.userId (for filtering workouts by user)
  /// - exercises.category (for filtering exercises by category)
  /// - sets.workoutExerciseId (for joining sets with workout exercises)
  /// - personalRecords.exerciseId (for filtering PRs by exercise)
  /// 
  /// Note: Indexes are defined in table definitions using Drift's Index API
  /// This method documents the pattern - actual indexes should be defined in table classes
  static void createIndex(String name, dynamic table, dynamic column) {
    // Indexes are created in table definitions using:
    // @override
    // List<Index> get indexes => [
    //   Index('idx_name', table: table, columns: [column]),
    // ];
    // 
    // Recommended indexes:
    // - Workouts: userId, createdAt (for sorting)
    // - Exercises: category, primaryMuscleGroup, equipmentRequired
    // - Sets: workoutExerciseId, completed
    // - PersonalRecords: userId, exerciseId, achievedAt
  }

  /// Create unique index
  /// 
  /// Use for columns that must be unique (e.g., exercise names per user)
  static void createUniqueIndex(String name, dynamic table, dynamic column) {
    // Unique indexes are created in table definitions using:
    // @override
    // List<Index> get indexes => [
    //   Index('idx_unique_name', table: table, columns: [column], unique: true),
    // ];
  }

  /// Create composite index for multi-column queries
  /// 
  /// Use for queries that filter/sort by multiple columns
  /// Example: (userId, createdAt) for user's workouts sorted by date
  static void createCompositeIndex(String name, dynamic table, List<dynamic> columns) {
    // Composite indexes are created in table definitions using:
    // @override
    // List<Index> get indexes => [
    //   Index('idx_composite', table: table, columns: columns),
    // ];
  }

  /// Batch insert helper for efficient bulk inserts
  /// 
  /// Processes items in batches to avoid memory issues and improve performance
  /// 
  /// Example:
  /// ```dart
  /// await DatabaseOptimization.batchInsert(
  ///   db,
  ///   db.sets,
  ///   setList,
  ///   batchSize: 100,
  /// );
  /// ```
  static Future<void> batchInsert<T>(
    dynamic database,
    dynamic table,
    List<T> items, {
    int batchSize = 100,
  }) async {
    if (items.isEmpty) return;
    
    // Process in batches
    for (var i = 0; i < items.length; i += batchSize) {
      final batchItems = items.skip(i).take(batchSize).toList();
      
      // Use Drift's batch API for efficient inserts
      await database.batch((batch) {
        for (final item in batchItems) {
          if (item is Insertable) {
            batch.insert(table, item as Insertable);
          }
        }
      });
    }
  }

  /// Paginated query helper
  /// 
  /// Adds limit and offset to queries for pagination
  /// 
  /// Example:
  /// ```dart
  /// final query = db.select(db.workouts)
  ///   ..where((w) => w.userId.equals(userId))
  ///   ..orderBy([(w) => OrderingTerm.desc(w.createdAt)]);
  /// 
  /// final paginated = DatabaseOptimization.paginate(query, limit: 20, offset: 0);
  /// final workouts = await paginated.get();
  /// ```
  static dynamic paginate(dynamic query, int limit, int offset) {
    // Drift queries support limit and offset directly
    // This helper provides a consistent interface
    return query..limit(limit, offset: offset);
  }

  /// Get recommended indexes for common queries
  /// 
  /// Returns a list of recommended index configurations
  static List<Map<String, dynamic>> getRecommendedIndexes() {
    return [
      {
        'name': 'idx_workouts_user_created',
        'table': 'workouts',
        'columns': ['userId', 'createdAt'],
        'description': 'For filtering and sorting user workouts',
      },
      {
        'name': 'idx_exercises_category',
        'table': 'exercises',
        'columns': ['category'],
        'description': 'For filtering exercises by category',
      },
      {
        'name': 'idx_sets_workout_exercise',
        'table': 'sets',
        'columns': ['workoutExerciseId'],
        'description': 'For joining sets with workout exercises',
      },
      {
        'name': 'idx_prs_user_exercise',
        'table': 'personalRecords',
        'columns': ['userId', 'exerciseId'],
        'description': 'For filtering PRs by user and exercise',
      },
    ];
  }
}

