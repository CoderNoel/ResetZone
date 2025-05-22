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
  HobbySuggestion(
    id: "9", 
    title: "Eye Relaxation",
    description: "Close your eyes and gently cover them with your palms without pressure. Feel the darkness and warmth for 30 seconds. This simple exercise can reduce eye fatigue.",
    iconName: "visibility",
    tags: ["health", "indoor", "relax"],
    timeRequired: 1,
  ),
  HobbySuggestion(
    id: "10", 
    title: "Drink Water",
    description: "Break time is a great time to hydrate. Get up and pour yourself a glass of water. Staying hydrated helps maintain mental clarity and focus.",
    iconName: "local_drink",
    tags: ["health", "indoor", "hydration"],
    timeRequired: 2,
  ),
  HobbySuggestion(
    id: "11", 
    title: "Yoga Stretches",
    description: "Try simple yoga poses like Cat-Cow, Downward Dog, or a simple twist. These movements can help relieve tension from sitting for long periods.",
    iconName: "self_improvement",
    tags: ["fitness", "yoga", "indoor"],
    timeRequired: 5,
  ),
  HobbySuggestion(
    id: "12", 
    title: "Listen to a Song",
    description: "Play a song you enjoy and listen to it completely with your eyes closed. Music can change your mood and help you regain energy.",
    iconName: "headphones",
    tags: ["music", "relax", "indoor"],
    timeRequired: 5,
  ),
  HobbySuggestion(
    id: "13", 
    title: "Clean Your Desk",
    description: "Take a few minutes to organize your physical desk. A clean work environment can improve focus and productivity.",
    iconName: "cleaning_services",
    tags: ["productivity", "organization", "indoor"],
    timeRequired: 5,
  ),
  HobbySuggestion(
    id: "14", 
    title: "Meditation",
    description: "Sit in a comfortable position, close your eyes, and focus on your breathing. Try to clear your mind and focus on the present moment. Even a few minutes of meditation can help reduce stress.",
    iconName: "spa",
    tags: ["mindfulness", "meditation", "indoor"],
    timeRequired: 5,
  ),
  HobbySuggestion(
    id: "15", 
    title: "20 Push-ups",
    description: "A quick workout can increase your heart rate, increase blood flow, and give you an energy boost. If standard push-ups are too difficult, try knee push-ups.",
    iconName: "fitness_center",
    tags: ["fitness", "exercise", "indoor"],
    timeRequired: 3,
  ),
  HobbySuggestion(
    id: "16", 
    title: "Look Outside",
    description: "Walk to a window and relax your eyes by looking into the distance. Find the furthest object and focus on it for a few seconds. This helps reduce eye strain and gives you a break from the screen.",
    iconName: "window",
    tags: ["relax", "eyecare", "indoor"],
    timeRequired: 2,
  ),
]; 