import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'database_helper.dart';

class MealPlan {
  final String title;
  final String description;
  final String macros;

  MealPlan({required this.title, required this.description, required this.macros});

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    return MealPlan(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      macros: json['macros'] ?? '',
    );
  }
}

class DailyMealPlan {
  final MealPlan breakfast;
  final MealPlan lunch;
  final MealPlan dinner;

  DailyMealPlan({required this.breakfast, required this.lunch, required this.dinner});

  factory DailyMealPlan.fromJson(Map<String, dynamic> json) {
    return DailyMealPlan(
      breakfast: MealPlan.fromJson(json['breakfast']),
      lunch: MealPlan.fromJson(json['lunch']),
      dinner: MealPlan.fromJson(json['dinner']),
    );
  }
}

class MealPlannerService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<DailyMealPlan?> generateMealPlan({
    required double protein,
    required double carbs,
    required double calories,
  }) async {
    if (_apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY not found in environment.');
    }

    final settings = await _dbHelper.getSettings();
    final allergies = await _dbHelper.getAllergies();

    final model = GenerativeModel(model: 'gemini-3.1-flash-lite', apiKey: _apiKey);

    final dietTypes = <String>[];
    if (settings['isVegan'] == 1) dietTypes.add('Vegan');
    if (settings['isVegetarian'] == 1) dietTypes.add('Vegetarian');
    if (settings['isKosher'] == 1) dietTypes.add('Kosher');
    if (settings['isHalal'] == 1) dietTypes.add('Halal');
    if (settings['isKeto'] == 1) dietTypes.add('Keto');
    if (settings['isGlutenFree'] == 1) dietTypes.add('Gluten Free');

    final prompt = '''
      You are an expert nutritionist. Generate a 1-day meal plan based on these requirements:
      
      TARGETS:
      - Calories: ${calories.toStringAsFixed(0)} kcal
      - Protein: ${protein.toStringAsFixed(0)}g
      - Carbs: ${carbs.toStringAsFixed(0)}g
      
      DIETARY CONSTRAINTS:
      - Diet Types: ${dietTypes.isEmpty ? 'None' : dietTypes.join(', ')}
      - STRICT ALLERGIES (DO NOT INCLUDE THESE): ${allergies.isEmpty ? 'None' : allergies.join(', ')}
      
      OUTPUT FORMAT:
      Return ONLY a JSON object with this exact structure:
      {
        "breakfast": {"title": "...", "description": "...", "macros": "..."},
        "lunch": {"title": "...", "description": "...", "macros": "..."},
        "dinner": {"title": "...", "description": "...", "macros": "..."}
      }
    ''';

    final response = await model.generateContent([Content.text(prompt)]);
    final text = response.text;

    if (text == null) return null;

    try {
      // Find the JSON block if Gemini adds markdown formatting
      final jsonMatch = RegExp(r'\{.*\}', dotAll: true).firstMatch(text);
      if (jsonMatch != null) {
        final jsonString = jsonMatch.group(0)!;
        return DailyMealPlan.fromJson(jsonDecode(jsonString));
      }
      return DailyMealPlan.fromJson(jsonDecode(text));
    } catch (e) {
      return null;
    }
  }
}
