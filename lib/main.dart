import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
        ],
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

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _allergyController = TextEditingController();

  bool _isVegan = false;
  bool _isVegetarian = false;
  bool _isKosher = false;
  bool _isHalal = false;
  bool _isKeto = false;
  bool _isGlutenFree = false;
  List<String> _allergies = [];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _dbHelper.getSettings();
    final allergies = await _dbHelper.getAllergies();
    setState(() {
      _isVegan = settings['isVegan'] == 1;
      _isVegetarian = settings['isVegetarian'] == 1;
      _isKosher = settings['isKosher'] == 1;
      _isHalal = settings['isHalal'] == 1;
      _isKeto = settings['isKeto'] == 1;
      _isGlutenFree = settings['isGlutenFree'] == 1;
      _allergies = allergies;
    });
  }

  Future<void> _toggleSetting(String key, bool value) async {
    await _dbHelper.updateSetting(key, value);
    setState(() {
      switch (key) {
        case 'isVegan':
          _isVegan = value;
          break;
        case 'isVegetarian':
          _isVegetarian = value;
          break;
        case 'isKosher':
          _isKosher = value;
          break;
        case 'isHalal':
          _isHalal = value;
          break;
        case 'isKeto':
          _isKeto = value;
          break;
        case 'isGlutenFree':
          _isGlutenFree = value;
          break;
      }
    });
  }

  Future<void> _addAllergy() async {
    final allergy = _allergyController.text.trim();
    if (allergy.isNotEmpty && !_allergies.contains(allergy)) {
      await _dbHelper.addAllergy(allergy);
      _allergyController.clear();
      _loadSettings();
    }
  }

  Future<void> _removeAllergy(String allergy) async {
    await _dbHelper.removeAllergy(allergy);
    _loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Dietary Preferences',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          _buildSwitchTile('Vegan', _isVegan, (val) => _toggleSetting('isVegan', val)),
          _buildSwitchTile('Vegetarian', _isVegetarian, (val) => _toggleSetting('isVegetarian', val)),
          _buildSwitchTile('Kosher', _isKosher, (val) => _toggleSetting('isKosher', val)),
          _buildSwitchTile('Halal', _isHalal, (val) => _toggleSetting('isHalal', val)),
          _buildSwitchTile('Keto', _isKeto, (val) => _toggleSetting('isKeto', val)),
          _buildSwitchTile('Gluten Free', _isGlutenFree, (val) => _toggleSetting('isGlutenFree', val)),
          const SizedBox(height: 32),
          const Divider(color: Color(0xFF4B0082)),
          const SizedBox(height: 24),
          Text(
            'Food Allergies',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _allergyController,
                  decoration: InputDecoration(
                    labelText: 'Add Allergy',
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: const Color(0xFF1A0033),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onFieldSubmitted: (_) => _addAllergy(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.add_circle, color: Color(0xFF9370DB), size: 32),
                onPressed: _addAllergy,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12.0,
            runSpacing: 8.0,
            children: _allergies.map((allergy) {
              return RawChip(
                label: Text(allergy),
                onDeleted: () => _removeAllergy(allergy),
                deleteIcon: const Icon(Icons.close, size: 18, color: Colors.white70),
                backgroundColor: const Color(0xFF2E0854),
                labelStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4), // Sharper corners for ribbon look
                  side: const BorderSide(color: Color(0xFF4B0082), width: 1.5),
                ),
                elevation: 4,
                shadowColor: Colors.black,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      value: value,
      onChanged: onChanged,
      activeTrackColor: const Color(0xFF4B0082),
      activeThumbColor: const Color(0xFF9370DB),
      contentPadding: EdgeInsets.zero,
    );
  }
}
