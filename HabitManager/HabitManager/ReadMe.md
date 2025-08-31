
# Habit Tracker Application Documentation

## Table of Contents
1. [Enums](#enums)
2. [SwiftData Models](#swiftdata-models)
3. [SwiftUI Views](#swiftui-views)
4. [Helper Classes](#helper-classes)
5. [Extensions](#extensions)

---

## Enums

### HabitFrequency
**Purpose**: Defines how often a habit should be performed.

**Cases**:
- `daily`: Habit should be done every day
- `weekly`: Habit should be done weekly (with custom day selection)
- `monthly`: Habit should be done monthly (on a specific day)
- `custom`: User-defined frequency pattern

**Properties**:
- `displayName`: Human-readable string representation

**Usage**: Used to determine when habits are due and for scheduling reminders.

---

### HabitCategory
**Purpose**: Categorizes habits into logical groups for organization and filtering.

**Cases**:
- `health`: Health-related habits (medicine, checkups, etc.)
- `fitness`: Physical activity and exercise habits
- `productivity`: Work and task-related habits
- `learning`: Educational and skill-building habits
- `mindfulness`: Meditation, reflection, and mental wellness
- `social`: Relationship and social interaction habits
- `creativity`: Artistic and creative pursuits
- `finance`: Money management and financial habits
- `other`: Miscellaneous habits

**Properties**:
- `displayName`: Human-readable string representation
- `icon`: SF Symbol name for visual representation
- `color`: Default SwiftUI color for the category

**Usage**: Provides visual organization, filtering capabilities, and default styling for habits.

---

### HabitStatus
**Purpose**: Tracks the current state of a habit.

**Cases**:
- `active`: Habit is currently being tracked
- `paused`: Habit is temporarily suspended
- `completed`: Habit goal has been achieved
- `archived`: Habit is no longer active but preserved for history

**Properties**:
- `displayName`: Human-readable string representation

**Usage**: Controls which habits appear in active lists and determines available actions.

---

### CompletionStatus
**Purpose**: Records the outcome of a habit attempt.

**Cases**:
- `completed`: Habit was fully completed as intended
- `partial`: Habit was partially completed (less than target)
- `missed`: Habit was not attempted and deadline passed
- `skipped`: Habit was intentionally skipped for the day

**Properties**:
- `displayName`: Human-readable string representation
- `color`: SwiftUI color for visual status indication

**Usage**: Tracks habit performance and provides visual feedback in progress displays.

---

### HabitType
**Purpose**: Defines how habit completion is measured and tracked.

**Cases**:
- `boolean`: Simple yes/no completion (default)
- `numeric`: Track a specific number (steps, glasses of water, etc.)
- `duration`: Track time spent (minutes reading, exercising, etc.)
- `checkbox`: Multiple sub-tasks or checklist items

**Properties**:
- `displayName`: Human-readable string representation

**Usage**: Determines the input interface and validation rules for habit completion.

---

### WeekDay
**Purpose**: Represents days of the week for custom scheduling.

**Cases**:
- `sunday` through `saturday`: Standard weekdays with integer values 1-7

**Properties**:
- `displayName`: Full day name
- `shortName`: Three-letter abbreviation

**Usage**: Custom weekly scheduling and reminder configuration.

---

## SwiftData Models

### Habit
**Purpose**: Core entity representing a user's habit with all tracking and configuration data.

**Key Properties**:
- `id`: Unique identifier (UUID)
- `name`: Display name for the habit
- `habitDescription`: Optional detailed description
- `categoryRaw`/`category`: Category classification (stored as string, accessed as enum)
- `frequencyRaw`/`frequency`: How often the habit occurs
- `statusRaw`/`status`: Current status (active, paused, etc.)
- `typeRaw`/`type`: How completion is measured
- `targetValue`: Goal amount for completion
- `unit`: Measurement unit (optional)
- `colorHex`: Custom color in hex format
- `icon`: SF Symbol name
- `startDate`/`endDate`: Habit duration
- `currentStreak`/`longestStreak`: Streak tracking
- `totalCompletions`/`totalAttempts`: Success statistics

**Relationships**:
- `completions`: One-to-many with HabitCompletion
- `reminders`: One-to-many with HabitReminder
- `milestones`: One-to-many with HabitMilestone
- `tags`: Many-to-many with HabitTag

**Key Methods**:
- `updateStreak()`: Recalculates current and longest streaks
- `getCompletionStatus(for:)`: Returns completion status for specific date
- `getProgress(for:)`: Calculates completion percentage for date range
- `isValid`: Validates habit configuration
- `validateCompletion(value:)`: Validates completion value

**Usage**: Central data model for all habit tracking functionality.

---

### HabitCompletion
**Purpose**: Records individual instances of habit completion or attempts.

**Key Properties**:
- `id`: Unique identifier
- `date`: When the completion occurred
- `value`: Amount completed (matches habit's target system)
- `statusRaw`/`status`: Outcome of the attempt
- `notes`: Optional user notes
- `duration`: Time spent (in seconds)
- `mood`: User's mood rating (1-5 scale)
- `location`/`weather`: Context information

**Relationships**:
- `habit`: Many-to-one with Habit

**Computed Properties**:
- `completionPercentage`: Progress toward target as percentage
- `isPartialCompletion`: Whether completion was partial
- `displayValue`: Formatted string for UI display

**Usage**: Tracks individual habit events and provides data for analytics and progress visualization.

---

### HabitReminder
**Purpose**: Manages notification scheduling for habits.

**Key Properties**:
- `id`: Unique identifier
- `time`: When reminder should trigger
- `isEnabled`: Whether reminder is active
- `message`: Custom reminder text
- `soundName`: Notification sound
- `daysOfWeek`: Which days reminder is active

**Relationships**:
- `habit`: Many-to-one with Habit

**Methods**:
- `scheduleNotification()`: Registers with system notifications
- `cancelNotification()`: Removes scheduled notification

**Usage**: Enables proactive habit reminders and notification management.

---

### HabitMilestone
**Purpose**: Tracks achievement goals and rewards for habits.

**Key Properties**:
- `id`: Unique identifier
- `name`: Milestone description
- `targetValue`: Goal threshold
- `description`: Detailed description
- `isAchieved`/`achievedDate`: Achievement status and timing
- `reward`: Optional reward description

**Relationships**:
- `habit`: Many-to-one with Habit

**Usage**: Gamification and motivation through achievement tracking.

---

### HabitTag
**Purpose**: Enables flexible organization and grouping of habits.

**Key Properties**:
- `id`: Unique identifier
- `name`: Tag label
- `colorHex`: Visual color coding

**Relationships**:
- `habits`: Many-to-many with Habit

**Usage**: Custom organization beyond predefined categories.

---

### HabitTemplate
**Purpose**: Provides pre-configured habit templates for quick setup.

**Key Properties**:
- `id`: Unique identifier
- `name`: Template name
- `description`: Template description
- All habit configuration properties (category, frequency, type, etc.)
- `isPublic`: Whether template can be shared
- `usageCount`: Popularity tracking

**Methods**:
- `toHabit()`: Creates new Habit instance from template

**Usage**: Streamlines habit creation with common patterns and best practices.

---

### UserProfile
**Purpose**: Stores user preferences and global application settings.

**Key Properties**:
- `id`: Unique identifier
- `name`: User's display name
- `profileImageData`: Profile picture data
- `timeZone`: User's timezone
- `weekStartsOn`: First day of week preference
- `defaultReminderTime`: Default time for new reminders
- `notificationsEnabled`: Global notification preference
- `darkModeEnabled`: Theme preference
- `streakResetTime`: When daily streaks reset
- Statistics: `totalHabitsCreated`, `totalCompletions`, etc.

**Methods**:
- `updateStatistics(from:)`: Recalculates user statistics from habits
- `profileImage`: Computed SwiftUI Image from data

**Usage**: Personalizes the app experience and tracks overall progress.

---

## SwiftUI Views

### HabitListView
**Purpose**: Main dashboard displaying all user habits with filtering and management capabilities.

**Key Features**:
- **Today's Progress**: Header showing daily completion percentage
- **Searchable List**: Real-time search through habit names and descriptions
- **Advanced Filtering**: By category, frequency, and completion status
- **Flexible Sorting**: Multiple sort options with ascending/descending toggle
- **Swipe Actions**: Quick complete, edit, and delete gestures
- **Empty States**: Contextual guidance when no habits exist or match filters

**State Properties**:
- `showingAddHabit`: Controls add habit sheet presentation
- `showingFilters`: Controls filter sheet presentation
- `searchText`: Current search query
- `selectedCategory`/`selectedFrequency`: Active filters
- `sortOption`/`sortAscending`: Sorting configuration

**Computed Properties**:
- `filteredHabits`: Applies all filters and sorting to habit list
- `todaysHabits`: Habits that are due today

**Methods**:
- `deleteHabit(_:)`: Removes habit from database
- `completeHabit(_:)`: Marks habit as completed for today
- `isHabitDueToday(_:)`: Determines if habit is scheduled for today

**Usage**: Primary interface for habit management and daily tracking.

---

### AddHabitView
**Purpose**: Form interface for creating new habits with comprehensive configuration options.

**Key Features**:
- **Multi-Section Form**: Organized configuration sections
- **Dynamic Fields**: Form adapts based on habit type and frequency
- **Visual Customization**: Icon and color selection with live preview
- **Custom Scheduling**: Weekly day selection and monthly date picking
- **Form Validation**: Prevents saving invalid configurations
- **Template Integration**: Option to start from predefined templates

**State Properties**:
- Basic info: `name`, `description`
- Configuration: `selectedCategory`, `selectedFrequency`, `selectedType`
- Measurement: `targetValue`, `unit`
- Customization: `selectedIcon`, `selectedColor`
- Scheduling: `startDate`, `reminderTime`, `isReminderEnabled`
- Custom frequency: `selectedWeekDays`, `monthlyDay`

**Computed Properties**:
- `isFormValid`: Validates required fields before saving

**Methods**:
- `saveHabit()`: Creates new Habit entity and saves to database

**Usage**: Guided habit creation with comprehensive configuration options.

---

### HabitRowView
**Purpose**: Individual habit display component for list views.

**Key Features**:
- **Visual Identity**: Category icon with custom color scheme
- **Status Indicators**: Current streak, completion status, category badge
- **Quick Actions**: Tap for details, swipe for actions
- **Responsive Design**: Adapts to different habit types and states

**State Properties**:
- `showingDetail`: Controls detail view presentation

**Display Elements**:
- Category icon with color-coded background
- Habit name and metadata
- Current streak indicator (flame icon)
- Category and frequency badges
- Today's completion status

**Usage**: Reusable component for displaying habits in lists and grids.

---

### HabitDetailView
**Purpose**: Comprehensive view for individual habit management and analytics.

**Key Features**:
- **Header Section**: Visual summary with icon, name, and current streak
- **Quick Actions**: Today's completion interface with multiple options
- **Statistics Dashboard**: Performance metrics across different timeframes
- **Recent Activity**: Chronological completion history
- **Edit Integration**: Direct access to habit modification

**State Properties**:
- `showingEditView`: Controls edit sheet presentation
- `selectedTimeframe`: Analytics period selection

**Nested Types**:
- `TimeFrame`: Week, month, quarter, year options

**Subviews**:
- `HabitDetailHeaderView`: Visual summary section
- `HabitQuickActionsView`: Today's action interface
- `HabitStatisticsView`: Analytics dashboard
- `HabitRecentActivityView`: Activity timeline

**Usage**: Complete habit management interface with analytics and quick actions.

---

### TodaysProgressView
**Purpose**: Dashboard widget showing daily progress across all active habits.

**Key Features**:
- **Progress Bar**: Visual completion percentage
- **Completion Counter**: Numerical progress indicator
- **Celebration**: Special message when all habits completed
- **Responsive Design**: Adapts to different completion states

**Computed Properties**:
- `completedCount`: Number of habits completed today
- `progressPercentage`: Overall completion rate as decimal

**Usage**: Motivational dashboard element providing daily overview.

---

### CompletionStatusView
**Purpose**: Small component displaying habit completion status with visual indicators.

**Key Features**:
- **Status Colors**: Color-coded completion indicators
- **Value Display**: Shows completion amount or status
- **Compact Design**: Minimal space usage
- **Real-time Updates**: Reflects current completion state

**Computed Properties**:
- `todaysCompletion`: Today's completion record if exists

**Usage**: Status indicator for habit rows and summary displays.

---

### EmptyStateView
**Purpose**: Contextual guidance when no habits are displayed.

**Key Features**:
- **Contextual Messaging**: Different messages for no habits vs. no search results
- **Visual Appeal**: Large icon with explanatory text
- **Actionable Guidance**: Helpful suggestions for next steps

**Parameters**:
- `hasHabits`: Determines which empty state message to show

**Usage**: User guidance for empty list states and filtered results.

---

### IconPickerView
**Purpose**: Interface for selecting habit icons from categorized SF Symbols.

**Key Features**:
- **Categorized Icons**: 45+ icons organized by purpose
- **Visual Preview**: Live icon display with selection feedback
- **Category Organization**: Health, fitness, productivity, etc.
- **Selection Feedback**: Highlights currently selected icon

**Data Structure**:
- `iconCategories`: Dictionary mapping category names to icon arrays

**Usage**: Visual customization interface for habit creation and editing.

---

### ColorPickerView
**Purpose**: Interface for selecting habit colors from presets or custom values.

**Key Features**:
- **Preset Colors**: 18 predefined colors in organized grid
- **Custom Color**: Full color picker for unlimited options
- **Live Preview**: Large preview of selected color
- **Visual Feedback**: Selection highlighting and shadows

**Data Structure**:
- `colorOptions`: Array of predefined Color values

**Usage**: Visual customization interface for habit appearance.

---

### HabitFiltersView
**Purpose**: Advanced filtering interface for habit list customization.

**Key Features**:
- **Category Filter**: Filter by specific categories or show all
- **Frequency Filter**: Filter by scheduling frequency
- **Status Filter**: Show only completed habits option
- **Reset Option**: Clear all filters at once
- **Menu Integration**: Compact picker interfaces

**Binding Properties**:
- `selectedCategory`: Currently active category filter
- `selectedFrequency`: Currently active frequency filter
- `showingCompletedOnly`: Completion status filter toggle

**Usage**: Advanced list customization for large habit collections.

---

### CompletionSheetView
**Purpose**: Detailed interface for logging habit completions with context.

**Key Features**:
- **Flexible Input**: Adapts to different habit types
- **Value Entry**: Stepper or toggle based on habit type
- **Mood Tracking**: 5-star rating system
- **Notes Field**: Optional text notes for context
- **Target Display**: Shows habit target for reference

**State Properties**:
- `value`: Completion amount
- `notes`: Optional completion notes
- `mood`: User mood rating (1-5)

**Methods**:
- `saveCompletion()`: Creates HabitCompletion record with proper status

**Usage**: Detailed completion logging with mood and context tracking.

---

### EditHabitView
**Purpose**: Comprehensive interface for modifying existing habits.

**Key Features**:
- **Pre-filled Form**: Loads current habit configuration
- **Full Customization**: All habit properties editable
- **Live Preview**: Visual updates as changes are made
- **Validation**: Prevents invalid configurations
- **Non-destructive**: Changes only saved on confirmation

**State Properties**:
- All editable habit properties as individual state variables
- Sheet presentation controls for icon and color pickers

**Initialization**:
- Takes existing Habit and populates form fields

**Methods**:
- `saveChanges()`: Updates existing habit with form values

**Usage**: Complete habit modification interface preserving history.

---

### HabitDetailHeaderView
**Purpose**: Visual summary component for habit detail pages.

**Key Features**:
- **Large Icon**: Prominent visual identifier
- **Key Information**: Name, description, category, frequency
- **Streak Display**: Current streak with flame icon
- **Visual Hierarchy**: Clear information organization

**Usage**: Header component providing visual habit identity and key metrics.

---

### HabitQuickActionsView
**Purpose**: Today's action interface with context-aware options.

**Key Features**:
- **State Awareness**: Different interface if already completed
- **Multiple Actions**: Complete, custom entry, skip options
- **Visual Feedback**: Clear completion status display
- **Edit Access**: Modify today's completion if needed

**State Properties**:
- `showingCompletionSheet`: Controls detailed completion interface
- Completion form state variables

**Methods**:
- `completeHabit()`: Quick completion with default values
- `skipHabit()`: Records intentional skip

**Usage**: Primary interface for daily habit interaction.

---

### HabitStatisticsView
**Purpose**: Analytics dashboard with multiple timeframe views.

**Key Features**:
- **Timeframe Selection**: Week, month, quarter, year views
- **Key Metrics**: Completion rate, streaks, totals
- **Visual Cards**: Grid layout with colored stat cards
- **Real-time Calculation**: Dynamic statistics based on completion data

**Computed Properties**:
- `statsData`: Calculated statistics for selected timeframe

**Methods**:
- `getStats(for:)`: Calculates HabitStats for date period
- `getExpectedCompletions(for:)`: Determines expected completion count

**Usage**: Performance analytics and progress visualization.

---

### StatCardView
**Purpose**: Individual statistic display component with icon and value.

**Key Features**:
- **Visual Appeal**: Icon, large value, descriptive title
- **Color Coding**: Themed colors for different metrics
- **Compact Design**: Grid-friendly proportions
- **Accessibility**: Clear text hierarchy

**Parameters**:
- `title`: Statistic name
- `value`: Formatted statistic value
- `icon`: SF Symbol name
- `color`: Theme color

**Usage**: Reusable component for statistics dashboard.

---

### HabitRecentActivityView
**Purpose**: Timeline display of recent habit completions.

**Key Features**:
- **Chronological List**: Most recent completions first
- **Status Indicators**: Color-coded completion status
- **Value Display**: Formatted completion values
- **Limited History**: Shows last 10 completions for performance

**Computed Properties**:
- `recentCompletions`: Sorted and limited completion array

**Usage**: Activity timeline for habit detail pages.

---

### HabitTemplateView
**Purpose**: Interface for selecting from predefined habit templates.

**Key Features**:
- **Template Browser**: List of available templates
- **Quick Creation**: One-tap habit creation from template
- **Popularity Sorting**: Most-used templates first
- **Template Preview**: Shows template configuration

**Methods**:
- `createHabitFromTemplate(_:)`: Creates Habit from HabitTemplate

**Usage**: Streamlined habit creation using proven patterns.

---

### HabitTemplateRowView
**Purpose**: Individual template display component with selection action.

**Key Features**:
- **Template Preview**: Icon, name, description, metadata
- **Visual Consistency**: Matches habit row styling
- **Action Button**: Clear creation affordance
- **Information Display**: Category and frequency indicators

**Parameters**:
- `template`: HabitTemplate to display
- `onSelect`: Closure executed when template selected

**Usage**: Reusable component for template selection interfaces.

---

### HabitTrackerApp
**Purpose**: Main application container with model setup.

**Key Features**:
- **Model Container**: SwiftData container configuration
- **Sample Data**: Initial data creation on first launch
- **Root Navigation**: Primary app navigation structure

**Properties**:
- `modelContainer`: Configured ModelContainer instance

**Usage**: Application entry point and data initialization.

---

## Helper Classes

### HabitDataManager
**Purpose**: Centralized data management with common operations.

**Key Features**:
- **CRUD Operations**: Create, read, update, delete habits
- **Completion Management**: Various completion methods
- **Query Helpers**: Pre-built queries for common needs
- **Statistics**: Performance calculation utilities
- **Template Integration**: Template-to-habit conversion

**Key Methods**:
- `createHabit(_:)`: Insert new habit
- `updateHabit(_:)`: Save habit changes
- `deleteHabit(_:)`: Remove habit and related data
- `completeHabit(_:value:notes:mood:)`: Record completion
- `markHabitPartial(_:value:notes:)`: Record partial completion
- `skipHabit(_:notes:)`: Record intentional skip
- `getHabitsForToday()`: Query today's active habits
- `getHabitsForCategory(_:)`: Query by category
- `getCompletionStats(for:period:)`: Calculate performance metrics
- `createHabitFromTemplate(_:)`: Template conversion

**Usage**: Centralized business logic and data operations.

---

### SampleDataManager
**Purpose**: Creates initial sample data for new installations.

**Key Features**:
- **Sample Habits**: Diverse habit examples across categories
- **Sample Completions**: Realistic completion history
- **Sample Milestones**: Achievement examples
- **Sample Tags**: Organization examples
- **One-time Creation**: Checks for existing data

**Methods**:
- `createSampleData(in:)`: Populates ModelContext with sample data

**Usage**: Provides initial content for new users to explore features.

---

### HabitFilter
**Purpose**: Encapsulates filtering logic for habit lists.

**Key Features**:
- **Multiple Criteria**: Category, frequency, status, reminder, streak filters
- **Search Integration**: Text-based filtering
- **Flexible Configuration**: Individual filter enable/disable
- **Performance Optimized**: Efficient filtering algorithms

**Properties**:
- Filter sets for each criteria type
- Search text string
- Optional minimum values

**Methods**:
- `matches(_:)`: Determines if habit passes all active filters

**Usage**: Centralizes filtering logic for consistent behavior across views.

---

## Extensions

### Color Extension
**Purpose**: Adds hex color support for SwiftUI Color type.

**Key Features**:
- **Hex Initialization**: Create Color from hex string
- **Hex Conversion**: Convert Color to hex string
- **Format Support**: 3, 6, and 8 character hex formats
- **Error Handling**: Graceful fallback for invalid hex

**Methods**:
- `init?(hex:)`: Initialize from hex string
- `hexToString`: Convert to hex string representation

**Usage**: Enables color persistence and customization.

---

### Date Extension
**Purpose**: Adds calendar utilities for habit scheduling.

**Key Features**:
- **Week Boundaries**: Custom week start day support
- **Month Boundaries**: Start and end of month calculation
- **Calendar Integration**: Respects user's calendar preferences
- **Timezone Aware**: Proper date calculations

**Methods**:
- `startOfWeek(using:weekStartsOn:)`: Calculate week start
- `endOfWeek(using:weekStartsOn:)`: Calculate week end
- `startOfMonth(using:)`: Calculate month start
- `endOfMonth(using:)`: Calculate month end
- `daysInCurrentMonth(using:)`: Count days in month

**Usage**: Consistent date calculations across the application.

---

### Habit Extension (Query Predicates)
**Purpose**: Provides type-safe query predicates for SwiftData.

**Key Features**:
- **Type Safety**: Compile-time query validation
- **Performance**: Optimized database queries
- **Reusability**: Common query patterns
- **Consistency**: Standardized filtering across app

**Methods**:
- `activeHabits()`: Query for active status habits
- `habitsForCategory(_:)`: Query by category
- `habitsForFrequency(_:)`: Query by frequency
- `habitsWithStreak(minimum:)`: Query by minimum streak

**Usage**: Efficient and type-safe database queries.

---

### HabitCompletion Extension (Query Predicates)
**Purpose**: Provides query predicates for completion records.

**Methods**:
- `completionsForDate(_:)`: Single day completions
- `completionsForDateRange(_:_:)`: Date range completions
- `completedCompletions()`: Only successful completions

**Usage**: Targeted completion data retrieval for analytics.

---

### ModelContainer Extension
**Purpose**: Provides configured SwiftData container for the application.

**Key Features**:
- **Schema Definition**: All model types registered
- **CloudKit Integration**: Automatic cloud sync
- **Configuration**: Optimized for habit tracking use case
- **Error Handling**: Graceful failure handling

**Properties**:
- `habitTrackerContainer`: Pre-configured container instance

**Usage**: Centralized data persistence configuration.

---

## Supporting Structures

### HabitStats
**Purpose**: Value type containing calculated habit performance metrics.

**Properties**:
- Completion counts by status
- Value statistics (total, average)
- Success rates and percentages
- Streak information

**Computed Properties**:
- `totalAttempts`: Sum of all attempt types
- `successRate`: Percentage of successful completions

**Usage**: Data transfer object for statistics calculations.

---

### HabitSortOption
**Purpose**: Enumeration of available sorting methods for habit lists.

**Cases**:
- `name`: Alphabetical by habit name
- `createdDate`: Chronological by creation date
- `streak`: By current streak length
- `completionRate`: By success percentage
- `category`: By category name
- `frequency`: By frequency type

**Methods**:
- `sortDescriptor(ascending:)`: Returns SwiftData SortDescriptor

**Usage**: Provides consistent sorting options across the application.

---

### Export/Import Data Structures
**Purpose**: Codable structures for data backup and sharing.

**Key Structures**:
- `HabitExportData`: Complete export package
- `HabitExportItem`: Individual habit export format
- `CompletionExportItem`: Completion record export format

**Key Features**:
- **JSON Serialization**: Standard format for data exchange
- **Version Tracking**: Export metadata for compatibility
- **Selective Export**: Choose which data to include

**Methods**:
- `toExportItem()`: Convert Habit to export format
- `fromExportItem(_:)`: Create Habit from export data

**Usage**: Data portability and backup functionality.

---

## Architecture Notes

### Data Flow
1. **SwiftData Models**: Core data persistence and relationships
2. **SwiftUI Views**: User interface and interaction handling
3. **Helper Classes**: Business logic and data operations
4. **Extensions**: Utility functions and computed properties

### Key Design Patterns
- **MVVM**: Views observe SwiftData models directly
- **Composition**: Small, focused view components
- **Reactive UI**: State-driven interface updates
- **Type Safety**: Enums and computed properties prevent errors

### Performance Considerations
- **Lazy Loading**: Relationships loaded on demand
- **Efficient Queries**: Targeted predicates and sort descriptors
- **Memory Management**: Automatic cleanup via SwiftData
- **UI Responsiveness**: Background processing where appropriate

### Extensibility
- **Plugin Architecture**: Easy to add new habit types
- **Template System**: User and community template sharing
- **Export System**: Data portability and integration
- **Modular Design**: Components can be reused and extended

This documentation provides a complete reference for understanding and extending the habit tracker application. Each component is designed to work together while maintaining clear responsibilities and interfaces.
