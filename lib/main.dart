import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const TipperManagerApp());
}

// -------------------------------------------------------------
// FORMATTERS
// -------------------------------------------------------------
class AppFormatters {
  static String formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }

  static String formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  static String formatDateLong(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  static String formatMonthYear(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

// -------------------------------------------------------------
// APP CONFIGURATION
// -------------------------------------------------------------
class TipperManagerApp extends StatelessWidget {
  const TipperManagerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tipper Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.blue[100],
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[700],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// -------------------------------------------------------------
// DATA MODEL
// -------------------------------------------------------------
class TripModel {
  final String id;
  final DateTime date;
  final String material;
  final double adi; // NEW
  final String fromLocation;
  final String toLocation;
  final double totalCost;
  final double totalAmount;
  final double fuelExpense;
  final double maintenanceExpense;
  final String maintenanceNote;
  final double driverAmount;
  final double creshierAmount;
  final double balance;

  TripModel({
    required this.id,
    required this.date,
    this.material = 'Unknown',
    this.adi = 0.0, // NEW
    required this.fromLocation,
    required this.toLocation,
    required this.totalCost,
    this.totalAmount = 0.0,
    required this.fuelExpense,
    required this.maintenanceExpense,
    this.maintenanceNote = '',
    required this.driverAmount,
    this.creshierAmount = 0.0,
    required this.balance,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'material': material,
      'adi': adi, // NEW
      'fromLocation': fromLocation,
      'toLocation': toLocation,
      'totalCost': totalCost,
      'totalAmount': totalAmount,
      'fuelExpense': fuelExpense,
      'maintenanceExpense': maintenanceExpense,
      'maintenanceNote': maintenanceNote,
      'driverAmount': driverAmount,
      'creshierAmount': creshierAmount,
      'balance': balance,
    };
  }

  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: json['id'],
      date: DateTime.parse(json['date']),
      material: json['material'] ?? 'Unknown',
      adi: json['adi']?.toDouble() ?? 0.0, // NEW
      fromLocation: json['fromLocation'],
      toLocation: json['toLocation'],
      totalCost: json['totalCost']?.toDouble() ?? 0.0,
      totalAmount: json['totalAmount']?.toDouble() ?? 0.0,
      fuelExpense: json['fuelExpense']?.toDouble() ?? 0.0,
      maintenanceExpense: json['maintenanceExpense']?.toDouble() ?? 0.0,
      maintenanceNote: json['maintenanceNote'] ?? '',
      driverAmount: json['driverAmount']?.toDouble() ?? 0.0,
      creshierAmount: json['creshierAmount']?.toDouble() ?? 0.0,
      balance: json['balance']?.toDouble() ?? 0.0,
    );
  }
}

// -------------------------------------------------------------
// STORAGE SERVICE
// -------------------------------------------------------------
class StorageService {
  static const String _storageKey = 'trips_data';

  static Future<List<TripModel>> getTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tripsString = prefs.getString(_storageKey);
    if (tripsString == null) return [];

    try {
      final List<dynamic> decodedList = jsonDecode(tripsString);
      return decodedList.map((item) => TripModel.fromJson(item)).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      debugPrint('Error parsing trips: $e');
      return [];
    }
  }

  static Future<void> saveTrip(TripModel trip) async {
    final prefs = await SharedPreferences.getInstance();
    final List<TripModel> currentTrips = await getTrips();
    currentTrips.add(trip);
    final String encodedList = jsonEncode(
      currentTrips.map((t) => t.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encodedList);
  }

  static Future<void> updateTrip(TripModel updatedTrip) async {
    final prefs = await SharedPreferences.getInstance();
    final List<TripModel> currentTrips = await getTrips();

    final index = currentTrips.indexWhere((t) => t.id == updatedTrip.id);
    if (index != -1) {
      currentTrips[index] = updatedTrip;
      final String encodedList = jsonEncode(
        currentTrips.map((t) => t.toJson()).toList(),
      );
      await prefs.setString(_storageKey, encodedList);
    }
  }
}

// -------------------------------------------------------------
// NAVIGATION CONTROLLER
// -------------------------------------------------------------
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  List<TripModel> _trips = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    final trips = await StorageService.getTrips();
    setState(() {
      _trips = trips;
      _isLoading = false;
    });
  }

  void _onTripAdded() {
    _loadData();
    setState(() {
      _currentIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      DashboardScreen(
        trips: _trips,
        isLoading: _isLoading,
        onRefresh: _loadData,
      ),
      AddTripScreen(trips: _trips, onTripAdded: _onTripAdded),
      TripHistoryScreen(
        trips: _trips,
        isLoading: _isLoading,
        onRefresh: _loadData,
      ),
      ReportsScreen(trips: _trips, isLoading: _isLoading),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue[700],
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle),
            label: 'Add Trip',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// DASHBOARD SCREEN
// -------------------------------------------------------------
class DashboardScreen extends StatelessWidget {
  final List<TripModel> trips;
  final bool isLoading;
  final VoidCallback onRefresh;

  const DashboardScreen({
    Key? key,
    required this.trips,
    required this.isLoading,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayTrips = trips
        .where(
          (t) =>
              t.date.year == now.year &&
              t.date.month == now.month &&
              t.date.day == now.day,
        )
        .toList();

    double todayIncome = 0;
    double todayExpense = 0;
    double todayBalance = 0;

    Map<DateTime, Map<String, double>> monthlyStats = {};

    for (var trip in todayTrips) {
      todayIncome += trip.totalCost;
      todayExpense +=
          (trip.fuelExpense +
          trip.maintenanceExpense +
          trip.driverAmount +
          trip.creshierAmount);
      todayBalance += trip.balance;
    }

    for (var trip in trips) {
      DateTime monthKey = DateTime(trip.date.year, trip.date.month);
      monthlyStats.putIfAbsent(
        monthKey,
        () => {
          'income': 0,
          'totalAmount': 0,
          'driver': 0,
          'fuel': 0,
          'creshier': 0,
          'maintenance': 0,
          'expense': 0,
          'balance': 0,
        },
      );

      monthlyStats[monthKey]!['income'] =
          (monthlyStats[monthKey]!['income'] ?? 0) + trip.totalCost;
      monthlyStats[monthKey]!['totalAmount'] =
          (monthlyStats[monthKey]!['totalAmount'] ?? 0) + trip.totalAmount;
      monthlyStats[monthKey]!['driver'] =
          (monthlyStats[monthKey]!['driver'] ?? 0) + trip.driverAmount;
      monthlyStats[monthKey]!['fuel'] =
          (monthlyStats[monthKey]!['fuel'] ?? 0) + trip.fuelExpense;
      monthlyStats[monthKey]!['creshier'] =
          (monthlyStats[monthKey]!['creshier'] ?? 0) + trip.creshierAmount;
      monthlyStats[monthKey]!['maintenance'] =
          (monthlyStats[monthKey]!['maintenance'] ?? 0) +
          trip.maintenanceExpense;
      monthlyStats[monthKey]!['expense'] =
          (monthlyStats[monthKey]!['expense'] ?? 0) +
          (trip.fuelExpense +
              trip.maintenanceExpense +
              trip.driverAmount +
              trip.creshierAmount);
      monthlyStats[monthKey]!['balance'] =
          (monthlyStats[monthKey]!['balance'] ?? 0) + trip.balance;
    }

    var sortedMonthKeys = monthlyStats.keys.toList()
      ..sort((a, b) => a.compareTo(b));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Muttayi-Tipper services'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: onRefresh),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => onRefresh(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Overview",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Income',
                            amount: todayIncome,
                            color: Colors.green,
                            icon: Icons.arrow_downward,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _StatCard(
                            title: 'Expense',
                            amount: todayExpense,
                            color: Colors.red,
                            icon: Icons.arrow_upward,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _StatCard(
                      title: "Today's Balance",
                      amount: todayBalance,
                      color: Colors.blue,
                      icon: Icons.account_balance_wallet,
                      isLarge: true,
                    ),

                    if (monthlyStats.isNotEmpty) ...[
                      const SizedBox(height: 32),
                      const Text(
                        "Monthly Summaries",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 250,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: sortedMonthKeys.length,
                          itemBuilder: (context, index) {
                            DateTime key = sortedMonthKeys[index];
                            String monthLabel = AppFormatters.formatMonthYear(
                              key,
                            );
                            Map<String, double> stats = monthlyStats[key]!;

                            return Container(
                              width: 260,
                              margin: const EdgeInsets.only(right: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.blueGrey.shade100,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    spreadRadius: 1,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Text(
                                    monthLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.blueGrey,
                                    ),
                                  ),
                                  const Divider(),
                                  // Removed Total Cost and added Maintenance
                                  _SummaryRow(
                                    label: 'Total Amt:',
                                    val: stats['totalAmount']!,
                                  ),
                                  _SummaryRow(
                                    label: 'Driver (20%):',
                                    val: stats['driver']!,
                                    isExpense: true,
                                  ),
                                  _SummaryRow(
                                    label: 'Fuel Exp:',
                                    val: stats['fuel']!,
                                    isExpense: true,
                                  ),
                                  _SummaryRow(
                                    label: 'Creshier:',
                                    val: stats['creshier']!,
                                    isExpense: true,
                                  ),
                                  _SummaryRow(
                                    label: 'Maint Exp:',
                                    val: stats['maintenance']!,
                                    isExpense: true,
                                  ),
                                  const Divider(),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Balance:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        AppFormatters.formatCurrency(
                                          stats['balance']!,
                                        ),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: stats['balance']! >= 0
                                              ? Colors.green.shade700
                                              : Colors.red.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                    if (todayTrips.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Today's Trips",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AppFormatters.formatDate(now),
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: todayTrips.length,
                        itemBuilder: (context, index) {
                          return TripListTile(
                            trip: todayTrips[index],
                            onEdit: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddTripScreen(
                                    trips: trips,
                                    onTripAdded: onRefresh,
                                    existingTrip: todayTrips[index],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double val;
  final bool isExpense;

  const _SummaryRow({
    required this.label,
    required this.val,
    this.isExpense = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          Text(
            AppFormatters.formatCurrency(val),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isExpense ? Colors.red.shade400 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final double amount;
  final MaterialColor color;
  final IconData icon;
  final bool isLarge;

  const _StatCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isLarge ? 24 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: color.shade100.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: color.shade700,
                  size: isLarge ? 24 : 20,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: isLarge ? 16 : 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isLarge ? 16 : 12),
          Text(
            AppFormatters.formatCurrency(amount),
            style: TextStyle(
              fontSize: isLarge ? 32 : 24,
              fontWeight: FontWeight.bold,
              color: color.shade900,
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// ADD TRIP / EDIT TRIP SCREEN
// -------------------------------------------------------------
class AddTripScreen extends StatefulWidget {
  final List<TripModel> trips;
  final VoidCallback onTripAdded;
  final TripModel? existingTrip;

  const AddTripScreen({
    Key? key,
    required this.trips,
    required this.onTripAdded,
    this.existingTrip,
  }) : super(key: key);

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  String? _selectedMaterial;

  final List<String> _materials = [
    "4-MM",
    "6-MM",
    "12-MM",
    "20-MM",
    "40-MM",
    "GSB",
    "M-SAND",
    "P-SAND",
    "BOLLER",
    "QUARY WASTE",
    "CEMENT BRICK",
  ];

  final _adiController = TextEditingController(); // NEW
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _costController = TextEditingController();
  final _totalAmountController = TextEditingController();
  final _driverController = TextEditingController();
  final _creshierController = TextEditingController();
  final _fuelController = TextEditingController();
  final _maintenanceController = TextEditingController();
  final _maintenanceNoteController = TextEditingController();

  double _calculatedBalance = 0;
  bool _isSaving = false;
  bool _isAutoCalculatingDriver = true;

  @override
  void initState() {
    super.initState();

    if (widget.existingTrip != null) {
      final t = widget.existingTrip!;
      _selectedDate = t.date;
      _selectedMaterial = _materials.contains(t.material) ? t.material : null;
      _adiController.text = t.adi > 0 ? t.adi.toStringAsFixed(0) : ''; // NEW
      _fromController.text = t.fromLocation;
      _toController.text = t.toLocation;
      _costController.text = t.totalCost > 0
          ? t.totalCost.toStringAsFixed(0)
          : '';
      _totalAmountController.text = t.totalAmount > 0
          ? t.totalAmount.toStringAsFixed(0)
          : '';
      _driverController.text = t.driverAmount > 0
          ? t.driverAmount.toStringAsFixed(0)
          : '';
      _creshierController.text = t.creshierAmount > 0
          ? t.creshierAmount.toStringAsFixed(0)
          : '';
      _fuelController.text = t.fuelExpense > 0
          ? t.fuelExpense.toStringAsFixed(0)
          : '';
      _maintenanceController.text = t.maintenanceExpense > 0
          ? t.maintenanceExpense.toStringAsFixed(0)
          : '';
      _maintenanceNoteController.text = t.maintenanceNote;
      _calculatedBalance = t.balance;
      _isAutoCalculatingDriver = false;
    }

    _costController.addListener(_calculateBalance);
    _totalAmountController.addListener(_onTotalAmountChanged);
    _driverController.addListener(_calculateBalance);
    _creshierController.addListener(_calculateBalance);
    _fuelController.addListener(_calculateBalance);
    _maintenanceController.addListener(_calculateBalance);
  }

  @override
  void dispose() {
    _adiController.dispose();
    _fromController.dispose();
    _toController.dispose();
    _costController.dispose();
    _totalAmountController.dispose();
    _driverController.dispose();
    _creshierController.dispose();
    _fuelController.dispose();
    _maintenanceController.dispose();
    _maintenanceNoteController.dispose();
    super.dispose();
  }

  bool get _hasFuelForSelectedDate {
    return widget.trips.any(
      (t) =>
          t.date.year == _selectedDate.year &&
          t.date.month == _selectedDate.month &&
          t.date.day == _selectedDate.day &&
          t.fuelExpense > 0 &&
          t.id != widget.existingTrip?.id,
    );
  }

  void _onTotalAmountChanged() {
    if (_isAutoCalculatingDriver) {
      double totalAmount = double.tryParse(_totalAmountController.text) ?? 0;
      double autoDriverAmount = totalAmount * 0.20;
      if (autoDriverAmount > 0) {
        _driverController.text = autoDriverAmount.toStringAsFixed(0);
      } else {
        _driverController.text = '';
      }
    }
    _calculateBalance();
  }

  void _calculateBalance() {
    double cost = double.tryParse(_costController.text) ?? 0;
    double driver = double.tryParse(_driverController.text) ?? 0;
    double creshier = double.tryParse(_creshierController.text) ?? 0;
    double maintenance = double.tryParse(_maintenanceController.text) ?? 0;

    double fuel = 0;
    if (!_hasFuelForSelectedDate) {
      fuel = double.tryParse(_fuelController.text) ?? 0;
    }

    setState(() {
      _calculatedBalance = cost - (fuel + maintenance + creshier + driver);
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _calculateBalance();
    }
  }

  Future<void> _saveTrip() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        final newTrip = TripModel(
          id:
              widget.existingTrip?.id ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          date: _selectedDate,
          material: _selectedMaterial ?? 'Unknown',
          adi: double.tryParse(_adiController.text) ?? 0.0, // NEW
          fromLocation: _fromController.text.trim(),
          toLocation: _toController.text.trim(),
          totalCost: double.parse(_costController.text),
          totalAmount: double.tryParse(_totalAmountController.text) ?? 0,
          fuelExpense: _hasFuelForSelectedDate
              ? 0
              : (double.tryParse(_fuelController.text) ?? 0),
          maintenanceExpense: double.tryParse(_maintenanceController.text) ?? 0,
          maintenanceNote: _maintenanceNoteController.text.trim(),
          driverAmount: double.tryParse(_driverController.text) ?? 0,
          creshierAmount: double.tryParse(_creshierController.text) ?? 0,
          balance: _calculatedBalance,
        );

        if (widget.existingTrip != null) {
          await StorageService.updateTrip(newTrip);
        } else {
          await StorageService.saveTrip(newTrip);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Record Saved!'),
              backgroundColor: Colors.green,
            ),
          );

          if (widget.existingTrip != null && Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            _adiController.clear();
            _fromController.clear();
            _toController.clear();
            _costController.clear();
            _totalAmountController.clear();
            _driverController.clear();
            _creshierController.clear();
            _fuelController.clear();
            _maintenanceController.clear();
            _maintenanceNoteController.clear();
            setState(() {
              _selectedDate = DateTime.now();
              _selectedMaterial = null;
              _calculatedBalance = 0;
              _isAutoCalculatingDriver = true;
            });
          }

          widget.onTripAdded();
        }
      } catch (e) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error saving trip: $e'),
              backgroundColor: Colors.red,
            ),
          );
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool hideFuel = _hasFuelForSelectedDate;
    bool isEditing = widget.existingTrip != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Trip' : 'Add New Trip')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Trip Date (Full Width)
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Trip Date',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    AppFormatters.formatDate(_selectedDate),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Material and ADI (Split Row)
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      value: _selectedMaterial,
                      decoration: const InputDecoration(
                        labelText: 'Material',
                        prefixIcon: Icon(Icons.layers, color: Colors.blueGrey),
                      ),
                      items: _materials
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setState(() => _selectedMaterial = val),
                      validator: (value) => value == null ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _adiController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'ADI',
                        prefixIcon: Icon(Icons.numbers, color: Colors.blueGrey),
                      ),
                      validator: (value) =>
                          value != null &&
                              value.isNotEmpty &&
                              double.tryParse(value) == null
                          ? 'Invalid'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _fromController,
                      decoration: const InputDecoration(
                        labelText: 'From Location',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Icon(Icons.arrow_forward),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: _toController,
                      decoration: const InputDecoration(
                        labelText: 'To Location',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _costController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Total Amount From party (₹)',
                        prefixIcon: const Icon(
                          Icons.attach_money,
                          color: Colors.green,
                        ),
                        filled: true,
                        fillColor: Colors.green.shade50,
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.green.shade400,
                            width: 2,
                          ),
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Required';
                        if (double.tryParse(value) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _totalAmountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Total Amount (₹)',
                        prefixIcon: const Icon(
                          Icons.account_balance_wallet,
                          color: Colors.blue,
                        ),
                        filled: true,
                        fillColor: Colors.blue.shade50,
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Required';
                        if (double.tryParse(value) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _driverController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Driver (20%)',
                        prefixIcon: const Icon(
                          Icons.person,
                          color: Colors.indigo,
                        ),
                        filled: true,
                        fillColor: Colors.indigo.shade50,
                      ),
                      onTap: () => _isAutoCalculatingDriver = false,
                      validator: (value) =>
                          value != null &&
                              value.isNotEmpty &&
                              double.tryParse(value) == null
                          ? 'Invalid'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _creshierController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Creshier (₹)',
                        prefixIcon: const Icon(
                          Icons.point_of_sale,
                          color: Colors.teal,
                        ),
                        filled: true,
                        fillColor: Colors.teal.shade50,
                      ),
                      validator: (value) =>
                          value != null &&
                              value.isNotEmpty &&
                              double.tryParse(value) == null
                          ? 'Invalid'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (!hideFuel) ...[
                TextFormField(
                  controller: _fuelController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Fuel (₹)',
                    prefixIcon: Icon(
                      Icons.local_gas_station,
                      color: Colors.orange,
                    ),
                  ),
                  validator: (value) =>
                      value != null &&
                          value.isNotEmpty &&
                          double.tryParse(value) == null
                      ? 'Invalid'
                      : null,
                ),
                const SizedBox(height: 16),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.orange.shade800,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "Fuel expense has already been recorded for this date.",
                          style: TextStyle(color: Colors.orange, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Maintenance / Repairs",
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _maintenanceNoteController,
                            decoration: const InputDecoration(
                              labelText: 'Notes ',
                              prefixIcon: Icon(
                                Icons.note_alt,
                                color: Colors.brown,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            controller: _maintenanceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Amount (₹)',
                            ),
                            validator: (value) =>
                                value != null &&
                                    value.isNotEmpty &&
                                    double.tryParse(value) == null
                                ? 'Invalid'
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _calculatedBalance >= 0
                      ? Colors.blue.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _calculatedBalance >= 0
                        ? Colors.blue.shade200
                        : Colors.red.shade200,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'FINAL BALANCE AMOUNT',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppFormatters.formatCurrency(_calculatedBalance),
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: _calculatedBalance >= 0
                            ? Colors.blue.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveTrip,
                  icon: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Icon(Icons.save, size: 28),
                  label: Text(
                    isEditing ? 'UPDATE RECORD' : 'SAVE RECORD',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// HISTORY SCREEN (With Live Search)
// -------------------------------------------------------------
class TripHistoryScreen extends StatefulWidget {
  final List<TripModel> trips;
  final bool isLoading;
  final VoidCallback onRefresh;

  const TripHistoryScreen({
    Key? key,
    required this.trips,
    required this.isLoading,
    required this.onRefresh,
  }) : super(key: key);

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    List<TripModel> filteredTrips = widget.trips.where((trip) {
      if (_searchQuery.isEmpty) return true;
      String q = _searchQuery.toLowerCase();
      return trip.fromLocation.toLowerCase().contains(q) ||
          trip.toLocation.toLowerCase().contains(q) ||
          trip.material.toLowerCase().contains(q) ||
          trip.maintenanceNote.toLowerCase().contains(q) ||
          trip.adi.toString().contains(q); // Allow searching by ADI number too
    }).toList();

    if (widget.trips.isEmpty)
      return Scaffold(
        appBar: AppBar(title: const Text('Daily Trip Reports')),
        body: const Center(
          child: Text(
            'No trips recorded yet.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
      );

    Map<String, List<TripModel>> groupedTrips = {};
    for (var t in filteredTrips) {
      String dateKey = AppFormatters.formatDateLong(t.date);
      if (!groupedTrips.containsKey(dateKey)) groupedTrips[dateKey] = [];
      groupedTrips[dateKey]!.add(t);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Trip Reports'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search location, material, ADI, notes...',
                prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      backgroundColor: Colors.blue[200],
      body: filteredTrips.isEmpty
          ? const Center(
              child: Text(
                "No matches found.",
                style: TextStyle(color: Colors.blue, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: groupedTrips.length,
              itemBuilder: (context, index) {
                String dateKey = groupedTrips.keys.elementAt(index);
                List<TripModel> dayTrips = groupedTrips[dateKey]!;

                double dayIncome = 0;
                double dayExpense = 0;
                double dayBalance = 0;
                for (var t in dayTrips) {
                  dayIncome += t.totalCost;
                  dayExpense +=
                      (t.fuelExpense +
                      t.maintenanceExpense +
                      t.driverAmount +
                      t.creshierAmount);
                  dayBalance += t.balance;
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade700,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                        child: Text(
                          dateKey,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: dayTrips.length,
                        itemBuilder: (context, idx) {
                          return TripListTile(
                            trip: dayTrips[idx],
                            onEdit: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddTripScreen(
                                    trips: widget.trips,
                                    onTripAdded: widget.onRefresh,
                                    existingTrip: dayTrips[idx],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blueGrey.shade50,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Daily Income / Expense',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  '${AppFormatters.formatCurrency(dayIncome)} / ${AppFormatters.formatCurrency(dayExpense)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'Day Balance',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  AppFormatters.formatCurrency(dayBalance),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: dayBalance >= 0
                                        ? Colors.blue.shade800
                                        : Colors.red.shade800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class TripListTile extends StatelessWidget {
  final TripModel trip;
  final VoidCallback onEdit;

  const TripListTile({Key? key, required this.trip, required this.onEdit})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Generate ADI string if entered
    String adiText = trip.adi > 0
        ? '  |  ADI: ${trip.adi.toStringAsFixed(0)}'
        : '';

    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.circle, size: 12, color: Colors.blueGrey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trip.fromLocation,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trip.toLocation,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blueGrey.shade50,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Material: ${trip.material}$adiText',
              style: TextStyle(
                color: Colors.blueGrey.shade800,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Amount From Party',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    AppFormatters.formatCurrency(trip.totalCost),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tot. Amt',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    AppFormatters.formatCurrency(trip.totalAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Driver',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(AppFormatters.formatCurrency(trip.driverAmount)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Creshier',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    AppFormatters.formatCurrency(trip.creshierAmount),
                    style: const TextStyle(color: Colors.teal),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fuel',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(AppFormatters.formatCurrency(trip.fuelExpense)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Bal.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    AppFormatters.formatCurrency(trip.balance),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: trip.balance >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (trip.maintenanceExpense > 0 ||
              trip.maintenanceNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Maint: ${trip.maintenanceNote.isNotEmpty ? trip.maintenanceNote : 'N/A'}',
                  style: TextStyle(
                    color: Colors.brown.shade600,
                    fontStyle: FontStyle.italic,
                    fontSize: 12,
                  ),
                ),
                Text(
                  AppFormatters.formatCurrency(trip.maintenanceExpense),
                  style: TextStyle(
                    color: Colors.brown.shade800,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],

          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit, size: 18, color: Colors.blueGrey),
                label: const Text(
                  'Edit Trip',
                  style: TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// REPORTS SCREEN
// -------------------------------------------------------------
class ReportsScreen extends StatelessWidget {
  final List<TripModel> trips;
  final bool isLoading;

  const ReportsScreen({Key? key, required this.trips, required this.isLoading})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading)
      return Scaffold(
        appBar: AppBar(title: const Text('Reports')),
        body: const Center(child: CircularProgressIndicator()),
      );

    double totalIncome = 0;
    double totalFuel = 0;
    double totalMaintenance = 0;
    double totalDriverAmount = 0;
    double totalCreshier = 0;
    double totalProfit = 0;

    Map<DateTime, double> monthlyProfits = {};

    for (var trip in trips) {
      totalIncome += trip.totalCost;
      totalFuel += trip.fuelExpense;
      totalMaintenance += trip.maintenanceExpense;
      totalDriverAmount += trip.driverAmount;
      totalCreshier += trip.creshierAmount;
      totalProfit += trip.balance;

      DateTime monthKey = DateTime(trip.date.year, trip.date.month);
      monthlyProfits[monthKey] = (monthlyProfits[monthKey] ?? 0) + trip.balance;
    }

    var sortedMonthKeys = monthlyProfits.keys.toList()
      ..sort((a, b) => a.compareTo(b));

    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Analysis')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Overall Business Summary",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blueGrey.shade700, Colors.blueGrey.shade900],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blueGrey.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'TOTAL LIFETIME PROFIT',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppFormatters.formatCurrency(totalProfit),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            const Text(
              "Expense Breakdown",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            _ReportRow(
              title: 'Total Revenue Generated',
              amount: totalIncome,
              icon: Icons.account_balance,
              color: Colors.green,
            ),
            const Divider(),
            _ReportRow(
              title: 'Total Driver Allowance',
              amount: totalDriverAmount,
              icon: Icons.person,
              color: Colors.indigo,
            ),
            const Divider(),
            _ReportRow(
              title: 'Total Creshier Amount',
              amount: totalCreshier,
              icon: Icons.point_of_sale,
              color: Colors.teal,
            ),
            const Divider(),
            _ReportRow(
              title: 'Total Fuel Expense',
              amount: totalFuel,
              icon: Icons.local_gas_station,
              color: Colors.orange,
            ),
            const Divider(),
            _ReportRow(
              title: 'Total Maintenance',
              amount: totalMaintenance,
              icon: Icons.build,
              color: Colors.brown,
            ),

            const SizedBox(height: 32),
            const Text(
              "Monthly Profit Breakdown",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            if (monthlyProfits.isEmpty)
              const Text(
                "No data available yet.",
                style: TextStyle(color: Colors.grey),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sortedMonthKeys.length,
                itemBuilder: (context, index) {
                  DateTime key = sortedMonthKeys[index];
                  String month = AppFormatters.formatMonthYear(key);
                  double profit = monthlyProfits[key]!;
                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(
                        Icons.date_range,
                        color: Colors.blueGrey,
                      ),
                      title: Text(
                        month,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Text(
                        AppFormatters.formatCurrency(profit),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: profit >= 0
                              ? Colors.green.shade700
                              : Colors.red.shade700,
                        ),
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;

  const _ReportRow({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            AppFormatters.formatCurrency(amount),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
