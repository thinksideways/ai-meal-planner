import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'meal_planner_service.dart';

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

class MyHomePage extends StatefulWidget {
  final String title;
  const MyHomePage({super.key, required this.title});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final MealPlannerService _mealPlannerService = MealPlannerService();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();

  DailyMealPlan? _currentPlan;
  bool _isLoading = false;

  Future<void> _planMeals() async {
    final protein = double.tryParse(_proteinController.text) ?? 0;
    final carbs = double.tryParse(_carbsController.text) ?? 0;
    final calories = double.tryParse(_caloriesController.text) ?? 0;

    if (protein == 0 || carbs == 0 || calories == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid targets for all nutrients.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final plan = await _mealPlannerService.generateMealPlan(
        protein: protein,
        carbs: carbs,
        calories: calories,
      );
      setState(() {
        _currentPlan = plan;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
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
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                children: [
                  MealCard(
                    mealName: 'Breakfast',
                    mealData: _currentPlan?.breakfast,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 12),
                  MealCard(
                    mealName: 'Lunch',
                    mealData: _currentPlan?.lunch,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 12),
                  MealCard(
                    mealName: 'Dinner',
                    mealData: _currentPlan?.dinner,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFF4B0082)),
                  const SizedBox(height: 12),
                  NutrientField(label: 'Protein (g)', controller: _proteinController),
                  const SizedBox(height: 8),
                  NutrientField(label: 'Carbs (g)', controller: _carbsController),
                  const SizedBox(height: 8),
                  NutrientField(label: 'Calories', controller: _caloriesController),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _planMeals,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4B0082),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Plan Meals',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NutrientField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const NutrientField({super.key, required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
  final MealPlan? mealData;
  final bool isLoading;

  const MealCard({
    super.key,
    required this.mealName,
    this.mealData,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: mealData == null
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MealDetailPage(
                      mealName: mealName,
                      mealData: mealData!,
                    ),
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
                  child: Center(
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white54,
                            ),
                          )
                        : const Icon(Icons.fastfood, color: Colors.white54, size: 20),
                  ),
                ),
              ),
              // 80% Meal Name
              Expanded(
                flex: 8,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16.0,
                    horizontal: 16.0,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mealName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: const Color(0xFF9370DB),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                            ),
                      ),
                      if (mealData != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          mealData!.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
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
  final MealPlan mealData;

  const MealDetailPage({
    super.key,
    required this.mealName,
    required this.mealData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(mealName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mealData.title,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A0033),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF4B0082)),
              ),
              child: Column(
                children: [
                  _buildMacroRow(Icons.local_fire_department, mealData.calories),
                  const SizedBox(height: 12),
                  _buildMacroRow(Icons.fitness_center, mealData.protein),
                  const SizedBox(height: 12),
                  _buildMacroRow(Icons.bakery_dining, mealData.carbs),
                ],
              ),
            ),            const SizedBox(height: 32),
            Text(
              'Preparation',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF9370DB),
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              mealData.description,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 18,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF9370DB), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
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
  bool _isMeatRequired = false;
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
      _isMeatRequired = settings['isMeatRequired'] == 1;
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
        case 'isMeatRequired':
          _isMeatRequired = value;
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
          _buildSwitchTile('Daily Meat Required', _isMeatRequired, (val) => _toggleSetting('isMeatRequired', val)),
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
