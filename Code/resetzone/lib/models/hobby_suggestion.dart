class HobbySuggestion {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final List<String> tags;
  final int timeRequired; // Time in minutes
  final bool isActive;
  
  HobbySuggestion({
    required this.id,
    required this.title,
    required this.description, 
    required this.iconName,
    required this.tags,
    required this.timeRequired,
    this.isActive = true,
  });
}

// Examples of hobby suggestions
final List<HobbySuggestion> defaultHobbySuggestions = [
  HobbySuggestion(
    id: "1",
    title: "5-Minute Journaling",
    description: "Write down three things you're grateful for today",
    iconName: "edit",
    tags: ["mindfulness", "writing", "indoor"],
    timeRequired: 5,
  ),
  HobbySuggestion(
    id: "2",
    title: "Quick Stretch",
    description: "Do a quick full-body stretch routine to refresh your mind",
    iconName: "self_improvement",
    tags: ["fitness", "health", "indoor"],
    timeRequired: 5,
  ),
  HobbySuggestion(
    id: "3",
    title: "Deep Breathing",
    description: "Take 10 deep breaths, focusing on your breathing pattern",
    iconName: "air",
    tags: ["mindfulness", "health", "indoor"],
    timeRequired: 2,
  ),
  HobbySuggestion(
    id: "4",
    title: "Doodling",
    description: "Grab paper and pen and doodle whatever comes to mind",
    iconName: "brush",
    tags: ["art", "creativity", "indoor"],
    timeRequired: 10,
  ),
  HobbySuggestion(
    id: "5",
    title: "Take a Walk",
    description: "Step outside for a quick walk around the block",
    iconName: "directions_walk",
    tags: ["fitness", "outdoor", "health"],
    timeRequired: 15,
  ),
  HobbySuggestion(
    id: "6",
    title: "Reading Break",
    description: "Read a few pages from your current book",
    iconName: "menu_book",
    tags: ["reading", "learning", "indoor"],
    timeRequired: 15,
  ),
  HobbySuggestion(
    id: "7",
    title: "Play an Instrument",
    description: "Spend a few minutes playing your instrument",
    iconName: "music_note",
    tags: ["music", "creativity", "indoor"],
    timeRequired: 10,
  ),
  HobbySuggestion(
    id: "8", 
    title: "Language Practice",
    description: "Practice a few phrases in a language you're learning",
    iconName: "translate",
    tags: ["learning", "language", "indoor"],
    timeRequired: 5,
  ),
]; 