/// GraphQL queries and mutations for ZenX
/// These will be used by the GraphQL client to communicate with the API Gateway

class GraphQLQueries {
  GraphQLQueries._();

  // Authentication
  static const String login = '''
    mutation Login(\$email: String!, \$password: String!) {
      login(email: \$email, password: \$password) {
        accessToken
        refreshToken
        user {
          id
          email
          name
        }
      }
    }
  ''';

  static const String register = '''
    mutation Register(\$email: String!, \$password: String!, \$name: String!) {
      register(email: \$email, password: \$password, name: \$name) {
        accessToken
        refreshToken
        user {
          id
          email
          name
        }
      }
    }
  ''';

  // Workouts
  static const String getWorkouts = '''
    query GetWorkouts(\$userId: ID!, \$limit: Int, \$offset: Int) {
      workouts(userId: \$userId, limit: \$limit, offset: \$offset) {
        id
        userId
        name
        notes
        startedAt
        completedAt
        durationSeconds
        totalVolumeKg
        createdAt
        updatedAt
      }
    }
  ''';

  static const String getWorkout = '''
    query GetWorkout(\$id: ID!) {
      workout(id: \$id) {
        id
        userId
        name
        notes
        startedAt
        completedAt
        durationSeconds
        totalVolumeKg
        exercises {
          id
          exerciseId
          orderIndex
          exercise {
            id
            name
            primaryMuscleGroup
          }
          sets {
            id
            setNumber
            reps
            weightKg
            rpe
            notes
            completed
          }
        }
        createdAt
        updatedAt
      }
    }
  ''';

  static const String createWorkout = '''
    mutation CreateWorkout(\$input: CreateWorkoutInput!) {
      createWorkout(input: \$input) {
        id
        userId
        name
        createdAt
      }
    }
  ''';

  static const String updateWorkout = '''
    mutation UpdateWorkout(\$id: ID!, \$input: UpdateWorkoutInput!) {
      updateWorkout(id: \$id, input: \$input) {
        id
        name
        notes
        updatedAt
      }
    }
  ''';

  // Exercises
  static const String getExercises = '''
    query GetExercises(\$category: String, \$muscleGroup: String, \$limit: Int, \$offset: Int) {
      exercises(category: \$category, muscleGroup: \$muscleGroup, limit: \$limit, offset: \$offset) {
        id
        name
        description
        category
        primaryMuscleGroup
        secondaryMuscleGroups
        equipmentRequired
        difficultyLevel
        isCustom
        createdAt
      }
    }
  ''';

  static const String getExercise = '''
    query GetExercise(\$id: ID!) {
      exercise(id: \$id) {
        id
        name
        description
        category
        primaryMuscleGroup
        secondaryMuscleGroups
        equipmentRequired
        difficultyLevel
        isCustom
        createdAt
      }
    }
  ''';

  static const String createExercise = '''
    mutation CreateExercise(\$input: CreateExerciseInput!) {
      createExercise(input: \$input) {
        id
        name
        description
        category
        primaryMuscleGroup
        equipmentRequired
        createdAt
      }
    }
  ''';

  // Analytics
  static const String getPersonalRecords = '''
    query GetPersonalRecords(\$userId: ID!, \$exerciseId: ID) {
      personalRecords(userId: \$userId, exerciseId: \$exerciseId) {
        id
        userId
        exerciseId
        recordType
        value
        achievedAt
        workoutId
      }
    }
  ''';

  // Profile
  static const String getBodyMeasurements = '''
    query GetBodyMeasurements(\$userId: ID!, \$limit: Int, \$offset: Int) {
      bodyMeasurements(userId: \$userId, limit: \$limit, offset: \$offset) {
        id
        userId
        measurementDate
        weightKg
        bodyFatPercentage
        muscleMassKg
        measurements
        createdAt
      }
    }
  ''';

  static const String createBodyMeasurement = '''
    mutation CreateBodyMeasurement(\$input: CreateBodyMeasurementInput!) {
      createBodyMeasurement(input: \$input) {
        id
        userId
        measurementDate
        weightKg
        bodyFatPercentage
        muscleMassKg
        createdAt
      }
    }
  ''';

  static const String updateBodyMeasurement = '''
    mutation UpdateBodyMeasurement(\$id: ID!, \$input: UpdateBodyMeasurementInput!) {
      updateBodyMeasurement(id: \$id, input: \$input) {
        id
        measurementDate
        weightKg
        bodyFatPercentage
        muscleMassKg
        updatedAt
      }
    }
  ''';

  static const String deleteBodyMeasurement = '''
    mutation DeleteBodyMeasurement(\$id: ID!) {
      deleteBodyMeasurement(id: \$id)
    }
  ''';

  static const String updateProfile = '''
    mutation UpdateProfile(\$input: UpdateProfileInput!) {
      updateProfile(input: \$input) {
        id
        nickname
        avatarUrl
        bio
        dateOfBirth
        gender
      }
    }
  ''';

  static const String updateSettings = '''
    mutation UpdateSettings(\$input: UpdateSettingsInput!) {
      updateSettings(input: \$input) {
        id
        unitSystem
        language
        notificationsEnabled
        emailNotifications
        pushNotifications
      }
    }
  ''';

  // Notifications
  static const String getNotifications = '''
    query GetNotifications(\$limit: Int, \$cursor: String, \$status: String) {
      notifications(limit: \$limit, cursor: \$cursor, status: \$status) {
        id
        userId
        type
        title
        body
        relatedId
        isRead
        createdAt
      }
    }
  ''';

  static const String markNotificationRead = '''
    mutation MarkNotificationRead(\$notificationId: ID!) {
      markNotificationRead(notificationId: \$notificationId) {
        id
        isRead
      }
    }
  ''';

  static const String markAllNotificationsRead = '''
    mutation MarkAllNotificationsRead {
      markAllNotificationsRead
    }
  ''';

  // Social Feed
  static const String getHomeFeed = '''
    query GetHomeFeed(\$limit: Int, \$cursor: String) {
      homeFeed(limit: \$limit, cursor: \$cursor) {
        posts {
          id
          workoutId
          author {
            id
            name
            email
            avatarUrl
          }
          workout {
            id
            name
            totalVolumeKg
            durationSeconds
            exercises {
              id
              exerciseId
              exercise {
                id
                name
              }
              sets {
                id
                reps
                weightKg
              }
            }
          }
          imageUrl
          caption
          likesCount
          commentsCount
          isLiked
          likedByUserIds
          createdAt
        }
        nextCursor
      }
    }
  ''';

  static const String getDiscoverFeed = '''
    query GetDiscoverFeed(\$limit: Int, \$cursor: String) {
      discoverFeed(limit: \$limit, cursor: \$cursor) {
        posts {
          id
          workoutId
          author {
            id
            name
            email
            avatarUrl
          }
          workout {
            id
            name
            totalVolumeKg
            durationSeconds
            exercises {
              id
              exerciseId
              exercise {
                id
                name
              }
              sets {
                id
                reps
                weightKg
              }
            }
          }
          imageUrl
          caption
          likesCount
          commentsCount
          isLiked
          likedByUserIds
          createdAt
        }
        nextCursor
      }
    }
  ''';

  static const String getPostComments = '''
    query GetPostComments(\$postId: ID!, \$limit: Int, \$cursor: String) {
      postComments(postId: \$postId, limit: \$limit, cursor: \$cursor) {
        id
        postId
        author {
          id
          name
          email
          avatarUrl
        }
        content
        createdAt
      }
    }
  ''';

  static const String addComment = '''
    mutation AddComment(\$postId: ID!, \$content: String!) {
      addComment(postId: \$postId, content: \$content) {
        id
        postId
        author {
          id
          name
          email
        }
        content
        createdAt
      }
    }
  ''';

  static const String likePost = '''
    mutation LikePost(\$postId: ID!) {
      likePost(postId: \$postId) {
        id
        likesCount
        isLiked
      }
    }
  ''';

  static const String followUser = '''
    mutation FollowUser(\$userId: ID!) {
      followUser(userId: \$userId) {
        id
        isFollowing
      }
    }
  ''';

  static const String getSuggestedAthletes = '''
    query GetSuggestedAthletes(\$limit: Int) {
      suggestedAthletes(limit: \$limit) {
        id
        user {
          id
          name
          email
          avatarUrl
        }
        reason
        mutualFollowersCount
      }
    }
  ''';

  static const String searchUsers = '''
    query SearchUsers(\$query: String!, \$limit: Int) {
      searchUsers(query: \$query, limit: \$limit) {
        id
        name
        email
        avatarUrl
      }
    }
  ''';

  static const String createWorkoutPost = '''
    mutation CreateWorkoutPost(\$workoutId: ID!, \$caption: String, \$imageUrl: String) {
      createWorkoutPost(workoutId: \$workoutId, caption: \$caption, imageUrl: \$imageUrl) {
        id
        workoutId
        caption
        imageUrl
        likesCount
        commentsCount
        createdAt
      }
    }
  ''';

  static const String createWorkoutTemplate = '''
    mutation CreateWorkoutTemplate(\$input: CreateWorkoutTemplateInput!) {
      createWorkoutTemplate(input: \$input) {
        id
        name
        exercises {
          exerciseId
          order
        }
        createdAt
      }
    }
  ''';
}

/// GraphQL subscriptions for real-time updates
class GraphQLSubscriptions {
  GraphQLSubscriptions._();

  static const String workoutUpdates = '''
    subscription WorkoutUpdates(\$workoutId: ID!) {
      workoutUpdates(workoutId: \$workoutId) {
        id
        type
        data
        timestamp
      }
    }
  ''';

  static const String feedUpdates = '''
    subscription FeedUpdates {
      feedUpdates {
        type
        postId
        timestamp
      }
    }
  ''';

  static const String postUpdates = '''
    subscription PostUpdates(\$postId: ID!) {
      postUpdates(postId: \$postId) {
        type
        data
        timestamp
      }
    }
  ''';

  static const String notifications = '''
    subscription Notifications(\$userId: ID!) {
      notifications(userId: \$userId) {
        id
        type
        title
        body
        isRead
        createdAt
      }
    }
  ''';
}
