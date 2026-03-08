import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/DatabaseService.dart';
import '../theme/app_theme.dart';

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
  bool isLoading = true;

  FilterOption selectedFilter = FilterOption.week;

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  // NFR11: Report generation within 3 seconds
  Future<void> _loadReportData() async {
    setState(() => isLoading = true);
    final stopwatch = Stopwatch()..start();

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

    stopwatch.stop();
    debugPrint('NFR11: Report loaded in ${stopwatch.elapsedMilliseconds}ms');

    setState(() {
      totalUsers = usersSet.length;
      totalBookings = bookings.length;
      mostBookedPackage = mostBooked;
      packageRatings = ratings;
      allBookings = bookings;
      isLoading = false;
      _applyFilter();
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Reports & Analytics"),
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReportData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Overview Stats Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.1,
                      children: [
                        _buildStatCard(
                          "Total Users",
                          totalUsers.toString(),
                          Icons.people_alt_outlined,
                          AppColors.primary,
                        ),
                        _buildStatCard(
                          "Total Bookings",
                          totalBookings.toString(),
                          Icons.calendar_today_outlined,
                          AppColors.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Most Popular',
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            mostBookedPackage,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Filter Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Recent Bookings",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButton<FilterOption>(
                            value: selectedFilter,
                            underline: const SizedBox(),
                            icon: Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
                            items: const [
                              DropdownMenuItem(value: FilterOption.week, child: Text("Week")),
                              DropdownMenuItem(value: FilterOption.month, child: Text("Month")),
                              DropdownMenuItem(value: FilterOption.year, child: Text("Year")),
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
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Bookings List - NFR12: Accurate and consistent data
                    if (filteredBookings.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.event_busy_outlined, size: 48, color: AppColors.textSecondary),
                              const SizedBox(height: 12),
                              Text(
                                'No bookings in this period',
                                style: GoogleFonts.poppins(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...filteredBookings.map((booking) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.event, color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    booking['name'] ?? 'Unknown',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    booking['packageName'] ?? '-',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  booking['eventdate'] ?? '',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  booking['eventtime'] ?? '',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )),

                    const SizedBox(height: 24),

                    // Package Ratings
                    Text(
                      "Package Ratings",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (packageRatings.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'No packages to rate yet',
                            style: GoogleFonts.poppins(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    else
                      ...packageRatings.entries.map((e) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                e.key,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  e.value.toStringAsFixed(1),
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )),
                  ],
                ),
              ),
            ),
    );
  }
}
