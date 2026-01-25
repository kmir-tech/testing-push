import 'package:flutter/material.dart';
import '../services/DatabaseService.dart';

enum FilterOption { week, month, year }

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  _AdminReportsPageState createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  final DatabaseService _db = DatabaseService();

  int totalUsers = 0;
  int totalBookings = 0;
  String mostBookedPackage = "-";
  Map<String, double> packageRatings = {};
  List<Map<String, dynamic>> allBookings = [];
  List<Map<String, dynamic>> filteredBookings = [];

  FilterOption selectedFilter = FilterOption.week;

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    final usersWithBookings = await _db.getUsersWithBookings();

    // Count users
    final usersSet = <int>{};
    for (var row in usersWithBookings) {
      usersSet.add(row['userid']);
    }

    // Filter bookings
    final bookings = usersWithBookings
        .where((row) => row['bookingid'] != null)
        .toList();

    // Most booked package
    final packageCount = <String, int>{};
    for (var row in bookings) {
      final pkg = row['packageName'] ?? '-';
      if (pkg.isNotEmpty) {
        packageCount[pkg] = (packageCount[pkg] ?? 0) + 1;
      }
    }

    String mostBooked = "-";
    int maxCount = 0;
    packageCount.forEach((key, value) {
      if (value > maxCount) {
        mostBooked = key;
        maxCount = value;
      }
    });

    // Package ratings
    final allPackages = await _db.getPackages();
    final ratings = <String, double>{};
    for (var pkg in allPackages) {
      final avg = await _db.getAverageRating(pkg.packageid!);
      ratings[pkg.name] = avg;
    }

    // Sort bookings by date descending
    bookings.sort((a, b) {
      final dateA = DateTime.parse(a['eventdate'] ?? '2000-01-01');
      final dateB = DateTime.parse(b['eventdate'] ?? '2000-01-01');
      return dateB.compareTo(dateA);
    });

    setState(() {
      totalUsers = usersSet.length;
      totalBookings = bookings.length;
      mostBookedPackage = mostBooked;
      packageRatings = ratings;
      allBookings = bookings;
      _applyFilter(); // apply default filter (week)
    });
  }

  void _applyFilter() {
    DateTime now = DateTime.now();
    DateTime filterStart;

    switch (selectedFilter) {
      case FilterOption.week:
        filterStart = now.subtract(const Duration(days: 7));
        break;
      case FilterOption.month:
        filterStart = DateTime(now.year, now.month - 1, now.day);
        break;
      case FilterOption.year:
        filterStart = DateTime(now.year - 1, now.month, now.day);
        break;
    }

    setState(() {
      filteredBookings = allBookings.where((booking) {
        DateTime bookingDate = DateTime.parse(
          booking['eventdate'] ?? '2000-01-01',
        );
        return bookingDate.isAfter(filterStart) ||
            bookingDate.isAtSameMomentAs(filterStart);
      }).toList();
    });
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      elevation: 3,
      child: Container(
        padding: const EdgeInsets.all(16),
        width: 160,
        height: 100,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            // FittedBox prevents overflow
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Reports"),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Overview stats
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildStatCard(
                  "Total Users",
                  totalUsers.toString(),
                  Colors.blue,
                ),
                _buildStatCard(
                  "Total Bookings",
                  totalBookings.toString(),
                  Colors.green,
                ),
                _buildStatCard("Most Booked", mostBookedPackage, Colors.red),
              ],
            ),
            const SizedBox(height: 24),

            // Filter Dropdown
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  "Filter: ",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                DropdownButton<FilterOption>(
                  value: selectedFilter,
                  items: const [
                    DropdownMenuItem(
                      value: FilterOption.week,
                      child: Text("Week"),
                    ),
                    DropdownMenuItem(
                      value: FilterOption.month,
                      child: Text("Month"),
                    ),
                    DropdownMenuItem(
                      value: FilterOption.year,
                      child: Text("Year"),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedFilter = value;
                        _applyFilter();
                      });
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),
            // Package Ratings
            Align(
              alignment: Alignment.centerLeft,
              child: const Text(
                "Package Ratings",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: packageRatings.entries.map((e) {
                return ListTile(
                  title: Text(e.key),
                  trailing: Text("${e.value.toStringAsFixed(2)} ★"),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Recent Bookings
            Align(
              alignment: Alignment.centerLeft,
              child: const Text(
                "Recent Bookings",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: filteredBookings.map((booking) {
                return Card(
                  child: ListTile(
                    title: Text(
                      "${booking['name']} - ${booking['packageName'] ?? '-'}",
                    ),
                    subtitle: Text(
                      "Date: ${booking['eventdate']} | Time: ${booking['eventtime']}",
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
