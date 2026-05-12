import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Meal Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4B0082),
          brightness: Brightness.dark,
          surface: const Color(0xFF1A0033),
        ),
        scaffoldBackgroundColor: const Color(0xFF0D001A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2E0854),
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF2E0854),
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF4B0082), width: 1),
          ),
        ),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'AI Meal Planner'),
    );
  }
}

class MyHomePage extends StatelessWidget {
  final String title;
  const MyHomePage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const MealCard(mealName: 'Breakfast'),
            const SizedBox(height: 16),
            const MealCard(mealName: 'Lunch'),
            const SizedBox(height: 16),
            const MealCard(mealName: 'Dinner'),
            const SizedBox(height: 32),
            const Divider(color: Color(0xFF4B0082)),
            const SizedBox(height: 24),
            Text(
              'Target Daily Nutrients',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            const NutrientField(label: 'Protein (g)'),
            const SizedBox(height: 12),
            const NutrientField(label: 'Carbs (g)'),
            const SizedBox(height: 12),
            const NutrientField(label: 'Calories'),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // Future implementation for Gemini API call
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4B0082),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              child: const Text(
                'Plan Meals',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class NutrientField extends StatelessWidget {
  final String label;

  const NutrientField({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: const Color(0xFF1A0033),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF4B0082)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF4B0082), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF9370DB), width: 2),
        ),
      ),
    );
  }
}

class MealCard extends StatelessWidget {
  final String mealName;

  const MealCard({super.key, required this.mealName});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MealDetailPage(mealName: mealName),
            ),
          );
        },
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 20% Image Placeholder
              Expanded(
                flex: 2,
                child: Container(
                  color: const Color(0xFF4B0082).withAlpha(128),
                  child: const Center(
                    child: Icon(Icons.fastfood, color: Colors.white54),
                  ),
                ),
              ),
              // 80% Meal Name
              Expanded(
                flex: 8,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 32.0,
                    horizontal: 16.0,
                  ),
                  child: Text(
                    mealName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MealDetailPage extends StatelessWidget {
  final String mealName;

  const MealDetailPage({super.key, required this.mealName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(mealName),
      ),
      body: Center(
        child: Text(
          mealName,
          style: Theme.of(context).textTheme.displayMedium,
        ),
      ),
    );
  }
}
