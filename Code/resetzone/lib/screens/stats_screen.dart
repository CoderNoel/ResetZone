import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/app_usage_service.dart';
import '../models/app_usage_data.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['Daily', 'Weekly', 'Monthly'];
  
  // Add state variables to track touched section index and selected day
  int _touchedIndex = -1;
  int _selectedDayIndex = -1;
  DateTime _selectedMonth = DateTime.now();
  
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Your Usage Stats',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            
            // Tab selector
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  return Expanded(
                    child: _buildTab(index),
                  );
                }),
              ),
            ),
            
            // Content
            Expanded(
              child: _selectedTabIndex == 0
                  ? _buildDailyView()
                  : _selectedTabIndex == 1
                      ? _buildWeeklyView()
                      : _buildMonthlyView(),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTab(int index) {
    final isSelected = index == _selectedTabIndex;
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0),
        margin: const EdgeInsets.all(4.0),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          _tabs[index],
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
  
  Widget _buildDailyView() {
    final appUsageService = Provider.of<AppUsageService>(context);
    final socialMediaApps = appUsageService.socialMediaUsage;
    final otherApps = appUsageService.todayUsage.where((app) => !app.isSocialMedia).toList();
    
    // Get all apps and sort by usage time for accurate top apps list
    final allApps = [...appUsageService.todayUsage];
    allApps.sort((a, b) => b.usageTimeInMillis.compareTo(a.usageTimeInMillis));
    
    final totalMinutes = appUsageService.totalUsageMinutesToday;
    final socialMediaMinutes = appUsageService.socialMediaUsageMinutesToday;
    final otherMinutes = totalMinutes - socialMediaMinutes;
    final colorScheme = Theme.of(context).colorScheme;
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              color: colorScheme.primaryContainer.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Today\'s Screen Time',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$totalMinutes min',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Pie chart
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: AspectRatio(
              aspectRatio: 1.5,
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: PieChart(
                          PieChartData(
                            pieTouchData: PieTouchData(
                              touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                setState(() {
                                  if (!event.isInterestedForInteractions ||
                                      pieTouchResponse == null ||
                                      pieTouchResponse.touchedSection == null) {
                                    _touchedIndex = -1;
                                    return;
                                  }
                                  _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                                });
                              },
                            ),
                            sections: [
                              PieChartSectionData(
                                value: socialMediaMinutes.toDouble(),
                                title: '',
                                color: colorScheme.tertiary,
                                radius: _touchedIndex == 0 ? 75 : 65,
                                badgeWidget: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: colorScheme.tertiary.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.public, color: Colors.white, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${(socialMediaMinutes / totalMinutes * 100).round()}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                badgePositionPercentageOffset: 0.5,
                              ),
                              PieChartSectionData(
                                value: otherMinutes.toDouble(),
                                title: '',
                                color: colorScheme.primary,
                                radius: _touchedIndex == 1 ? 70 : 60,
                                badgeWidget: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.apps, color: Colors.white, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${(otherMinutes / totalMinutes * 100).round()}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                badgePositionPercentageOffset: 0.5,
                              ),
                            ],
                            centerSpaceRadius: 40,
                            sectionsSpace: 2,
                            startDegreeOffset: 180,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLegendItem('Social Media', colorScheme.tertiary, '$socialMediaMinutes min'),
                          const SizedBox(height: 16),
                          _buildLegendItem('Other Apps', colorScheme.primary, '$otherMinutes min'),
                          const SizedBox(height: 8),
                          Text(
                            'Tap on chart for details',
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // App details section - show when chart section is tapped
          if (_touchedIndex >= 0)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _touchedIndex == 0 ? Icons.public : Icons.apps,
                            color: _touchedIndex == 0 ? colorScheme.tertiary : colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _touchedIndex == 0 ? 'Social Media Apps' : 'Other Apps',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: _touchedIndex == 0 ? colorScheme.tertiary : colorScheme.primary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _touchedIndex == 0 ? '$socialMediaMinutes min' : '$otherMinutes min',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: _touchedIndex == 0 ? colorScheme.tertiary : colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ..._touchedIndex == 0
                          ? socialMediaApps.map((app) => _buildAppDetailRow(app, colorScheme))
                          : otherApps.map((app) => _buildAppDetailRow(app, colorScheme)),
                    ],
                  ),
                ),
              ),
            ),
          
          // Top apps section (only show if no pie section is selected)
          if (_touchedIndex < 0)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.smartphone_rounded,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Top Apps Today',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ...List.generate(
                        allApps.length > 3 ? 3 : allApps.length,
                        (index) => _buildTopAppRow(
                          allApps[index].appName,
                          allApps[index].formattedUsageTime,
                          index + 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }
  
  Widget _buildWeeklyView() {
    final appUsageService = Provider.of<AppUsageService>(context);
    final now = DateTime.now();
    final colorScheme = Theme.of(context).colorScheme;
    
    final weekData = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return appUsageService.getTotalUsageMinutesForDate(date);
    });
    
    final socialMediaWeekData = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return appUsageService.getSocialMediaMinutesForDate(date);
    });
    
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    // Calculate this week's total and compare with last week (for trend)
    final thisWeekTotal = weekData.reduce((a, b) => a + b);
    final lastWeekTotal = thisWeekTotal * (0.8 + (DateTime.now().weekday / 20)); // Mock data for demonstration
    final weeklyTrend = ((thisWeekTotal - lastWeekTotal) / lastWeekTotal * 100).round();
    
    // Get dates for the selected week
    final weekDates = List.generate(7, (index) {
      return now.subtract(Duration(days: 6 - index));
    });
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Weekly summary card with trend
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              color: colorScheme.secondaryContainer.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly Average',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '${(thisWeekTotal / 7).round()} min',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Trend indicator
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: weeklyTrend > 0 
                                    ? Colors.red.withOpacity(0.2)
                                    : Colors.green.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    weeklyTrend > 0
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,
                                    color: weeklyTrend > 0 ? Colors.red : Colors.green,
                                    size: 14,
                                  ),
                                  Text(
                                    ' ${weeklyTrend.abs()}%',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: weeklyTrend > 0 ? Colors.red : Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'vs last week',
                          style: TextStyle(
                            fontSize: 12, 
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: colorScheme.primary.withOpacity(0.2),
                      child: Icon(
                        Icons.insights,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Weekly goal progress
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.track_changes, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Weekly Goal Progress',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Weekly progress bar - assuming 1400 min weekly goal (200 min daily)
                    LinearProgressIndicator(
                      value: thisWeekTotal / 1400,
                      backgroundColor: Colors.grey.shade200,
                      color: thisWeekTotal > 1400 
                          ? Colors.red 
                          : thisWeekTotal > 1400 * 0.85 
                              ? Colors.orange 
                              : colorScheme.primary,
                      borderRadius: BorderRadius.circular(8),
                      minHeight: 12,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$thisWeekTotal min used',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '1400 min goal',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Bar chart
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_view_week, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Daily Breakdown',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          'Tap for details',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 250,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: weekData.reduce((a, b) => a > b ? a : b) * 1.2,
                          barTouchData: BarTouchData(
                            touchTooltipData: BarTouchTooltipData(
                              tooltipBgColor: colorScheme.surfaceVariant,
                              tooltipRoundedRadius: 12,
                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                return BarTooltipItem(
                                  '${weekData[group.x.toInt()]} min\n',
                                  TextStyle(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: 'Social: ${socialMediaWeekData[group.x.toInt()]} min',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            touchCallback: (FlTouchEvent event, barTouchResponse) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    barTouchResponse == null ||
                                    barTouchResponse.spot == null) {
                                  return;
                                }
                                _selectedDayIndex = barTouchResponse.spot!.touchedBarGroupIndex;
                              });
                            },
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      weekDays[value.toInt()],
                                      style: TextStyle(
                                        color: colorScheme.onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                    ),
                                  );
                                },
                                reservedSize: 30,
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  if (value % 60 != 0) return const SizedBox();
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8.0),
                                    child: Text(
                                      '${value.toInt()}m',
                                      style: TextStyle(
                                        color: colorScheme.onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                    ),
                                  );
                                },
                                reservedSize: 40,
                              ),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: FlGridData(
                            show: true,
                            horizontalInterval: 60,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Colors.grey.shade200,
                                strokeWidth: 1,
                              );
                            },
                          ),
                          borderData: FlBorderData(
                            show: false,
                          ),
                          barGroups: List.generate(7, (index) {
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: weekData[index].toDouble(),
                                  width: 16,
                                  color: _selectedDayIndex == index 
                                      ? colorScheme.primary.withOpacity(0.8)
                                      : colorScheme.primary,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                  rodStackItems: [
                                    BarChartRodStackItem(
                                      0,
                                      socialMediaWeekData[index].toDouble(),
                                      _selectedDayIndex == index 
                                          ? colorScheme.tertiary.withOpacity(0.8)
                                          : colorScheme.tertiary,
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Legend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildLegendItem('Social Media', colorScheme.tertiary, null),
                        const SizedBox(width: 24),
                        _buildLegendItem('Other Apps', colorScheme.primary, null),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Show details for selected day
          if (_selectedDayIndex >= 0)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${weekDays[_selectedDayIndex]}, ${weekDates[_selectedDayIndex].day} ${_getMonthName(weekDates[_selectedDayIndex].month)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _selectedDayIndex = -1;
                              });
                            },
                            icon: const Icon(Icons.close),
                            iconSize: 18,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDayStatCard(
                              'Total',
                              '${weekData[_selectedDayIndex]} min',
                              Icons.watch_later,
                              colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDayStatCard(
                              'Social',
                              '${socialMediaWeekData[_selectedDayIndex]} min',
                              Icons.public,
                              colorScheme.tertiary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDayStatCard(
                              'Other',
                              '${weekData[_selectedDayIndex] - socialMediaWeekData[_selectedDayIndex]} min',
                              Icons.apps,
                              colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      
                      // App usage for the selected day - we'll simulate with data from today
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Text('Top Apps Used'),
                      ),
                      ...List.generate(
                        3,
                        (index) {
                          final appUsageService = Provider.of<AppUsageService>(context);
                          final apps = appUsageService.todayUsage;
                          return _buildTopAppRow(
                            apps[index].appName,
                            apps[index].formattedUsageTime,
                            index + 1,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          
          // Top Apps This Week
          if (_selectedDayIndex < 0) // Only show when no day is selected
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.apps,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Top Apps This Week',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Simulate top apps for the week with today's data
                      ...List.generate(
                        5,
                        (index) {
                          final appUsageService = Provider.of<AppUsageService>(context);
                          final apps = appUsageService.todayUsage;
                          if (index >= apps.length) return const SizedBox();
                          return _buildTopAppRow(
                            apps[index].appName,
                            '${(apps[index].usageTimeInMinutes * 5.5).round()} min', // Simulated weekly usage
                            index + 1,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Weekly Insights - keep but enhance
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Insights',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    _buildStatRowWithIcon(
                      context,
                      'Average Daily Usage',
                      '${(weekData.reduce((a, b) => a + b) / 7).round()} min',
                      Icons.calculate_rounded,
                    ),
                    _buildStatRowWithIcon(
                      context,
                      'Social Media Daily Avg',
                      '${(socialMediaWeekData.reduce((a, b) => a + b) / 7).round()} min',
                      Icons.public,
                    ),
                    _buildStatRowWithIcon(
                      context,
                      'Highest Usage Day',
                      '${weekData.reduce((a, b) => a > b ? a : b)} min (${weekDays[weekData.indexOf(weekData.reduce((a, b) => a > b ? a : b))]}) ',
                      Icons.trending_up,
                    ),
                    _buildStatRowWithIcon(
                      context,
                      'Social Media Percentage',
                      '${(socialMediaWeekData.reduce((a, b) => a + b) / weekData.reduce((a, b) => a + b) * 100).round()}%',
                      Icons.pie_chart,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }
  
  Widget _buildMonthlyView() {
    final appUsageService = Provider.of<AppUsageService>(context);
    final colorScheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    
    // Generate mock data for the month with explicit typing
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final List<Map<String, Object>> monthlyData = List.generate(daysInMonth, (index) {
      final day = DateTime(now.year, now.month, index + 1);
      final usage = appUsageService.getTotalUsageMinutesForDate(day);
      final socialUsage = appUsageService.getSocialMediaMinutesForDate(day);
      return <String, Object>{
        'date': day,
        'total': usage,
        'social': socialUsage,
        'other': usage - socialUsage,
      };
    });
    
    // Calculate monthly stats
    final totalMonthlyMinutes = monthlyData.fold<int>(0, (sum, day) => sum + (day['total'] as int));
    final socialMonthlyMinutes = monthlyData.fold<int>(0, (sum, day) => sum + (day['social'] as int));
    final otherMonthlyMinutes = totalMonthlyMinutes - socialMonthlyMinutes;
    final dailyAverage = totalMonthlyMinutes / daysInMonth;
    
    // Find highest and lowest usage days
    monthlyData.sort((a, b) => (b['total'] as int).compareTo(a['total'] as int));
    final highestDay = monthlyData.first;
    final lowestDay = monthlyData.last;
    
    // Safely access date properties with null checks
    final highestDayDate = highestDay['date'] as DateTime;
    final lowestDayDate = lowestDay['date'] as DateTime;
    
    // Calculate month-over-month trend (mock data)
    final lastMonthTotal = totalMonthlyMinutes * 0.9; // Simulated previous month data
    final monthlyTrend = ((totalMonthlyMinutes - lastMonthTotal) / lastMonthTotal * 100).round();
    
    // Get current month name and year
    final monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final currentMonthName = monthNames[now.month - 1];
    
    // Count screen-free days (safely checking for null)
    final screenFreeDays = monthlyData.where((day) {
      final total = day['total'] as int;
      return total < 30;
    }).length;
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Monthly summary card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              color: colorScheme.tertiaryContainer.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '$currentMonthName ${now.year}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chevron_left),
                              onPressed: () {
                                // Functionality to view previous month would go here
                              },
                              iconSize: 24,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              icon: const Icon(Icons.chevron_right),
                              onPressed: () {
                                // Functionality to view next month would go here
                              },
                              iconSize: 24,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Screen Time',
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 14,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  '$totalMonthlyMinutes min',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.tertiary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Trend indicator
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: monthlyTrend > 0 
                                        ? Colors.red.withOpacity(0.2)
                                        : Colors.green.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        monthlyTrend > 0
                                            ? Icons.arrow_upward
                                            : Icons.arrow_downward,
                                        color: monthlyTrend > 0 ? Colors.red : Colors.green,
                                        size: 14,
                                      ),
                                      Text(
                                        ' ${monthlyTrend.abs()}%',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: monthlyTrend > 0 ? Colors.red : Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Daily Average',
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${dailyAverage.round()} min',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Monthly calendar heatmap
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_month, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Usage Calendar',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Day labels
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: const [
                        Text('Mon', style: TextStyle(fontSize: 12)),
                        Text('Tue', style: TextStyle(fontSize: 12)),
                        Text('Wed', style: TextStyle(fontSize: 12)),
                        Text('Thu', style: TextStyle(fontSize: 12)),
                        Text('Fri', style: TextStyle(fontSize: 12)),
                        Text('Sat', style: TextStyle(fontSize: 12)),
                        Text('Sun', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Calendar grid
                    _buildMonthCalendarGrid(monthlyData, colorScheme),
                    
                    const SizedBox(height: 16),
                    // Heatmap legend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          color: colorScheme.primary.withOpacity(0.2),
                        ),
                        const SizedBox(width: 4),
                        Text('Low', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 16),
                        Container(
                          width: 16,
                          height: 16,
                          color: colorScheme.primary.withOpacity(0.5),
                        ),
                        const SizedBox(width: 4),
                        Text('Medium', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 16),
                        Container(
                          width: 16,
                          height: 16,
                          color: colorScheme.primary.withOpacity(0.8),
                        ),
                        const SizedBox(width: 4),
                        Text('High', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Monthly category breakdown
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.pie_chart, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Category Breakdown',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        // Monthly pie chart
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: 180,
                            child: PieChart(
                              PieChartData(
                                sections: [
                                  PieChartSectionData(
                                    value: socialMonthlyMinutes.toDouble(),
                                    title: '${(socialMonthlyMinutes / totalMonthlyMinutes * 100).round()}%',
                                    color: colorScheme.tertiary,
                                    radius: 70,
                                    titleStyle: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  PieChartSectionData(
                                    value: otherMonthlyMinutes.toDouble(),
                                    title: '${(otherMonthlyMinutes / totalMonthlyMinutes * 100).round()}%',
                                    color: colorScheme.primary,
                                    radius: 70,
                                    titleStyle: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                                centerSpaceRadius: 40,
                                sectionsSpace: 2,
                                startDegreeOffset: 180,
                              ),
                            ),
                          ),
                        ),
                        
                        // Legend and stats
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLegendItem('Social Media', colorScheme.tertiary, '$socialMonthlyMinutes min'),
                              const SizedBox(height: 16),
                              _buildLegendItem('Other Apps', colorScheme.primary, '$otherMonthlyMinutes min'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Monthly highlights
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Highlights',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    _buildHighlightRow(
                      'Highest Usage Day',
                      '${highestDayDate.day} ${_getMonthName(highestDayDate.month)} (${highestDay['total']} min)',
                      Icons.trending_up,
                      colorScheme.error,
                    ),
                    _buildHighlightRow(
                      'Lowest Usage Day',
                      '${lowestDayDate.day} ${_getMonthName(lowestDayDate.month)} (${lowestDay['total']} min)',
                      Icons.trending_down,
                      Colors.green,
                    ),
                    _buildHighlightRow(
                      'Screen-Free Days',
                      '$screenFreeDays days',
                      Icons.free_cancellation,
                      colorScheme.primary,
                    ),
                    _buildHighlightRow(
                      'Social Media Ratio',
                      '${(socialMonthlyMinutes / totalMonthlyMinutes * 100).round()}% of total time',
                      Icons.public,
                      colorScheme.tertiary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Monthly goal progress
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.track_changes, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Monthly Goal Progress',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Monthly progress bar - assuming 6000 min monthly goal (200 min daily × 30 days)
                    LinearProgressIndicator(
                      value: totalMonthlyMinutes / 6000,
                      backgroundColor: Colors.grey.shade200,
                      color: totalMonthlyMinutes > 6000 
                          ? Colors.red 
                          : totalMonthlyMinutes > 6000 * 0.85 
                              ? Colors.orange 
                              : colorScheme.primary,
                      borderRadius: BorderRadius.circular(8),
                      minHeight: 12,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$totalMonthlyMinutes min used',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '6000 min goal',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Month insights - AI generated suggestions
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                color: colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Insights',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            monthlyTrend > 0
                                ? 'Your screen time increased by $monthlyTrend% compared to last month. Consider setting app time limits for social media apps, which account for ${(socialMonthlyMinutes / totalMonthlyMinutes * 100).round()}% of your usage.'
                                : 'Great job! Your screen time decreased by ${monthlyTrend.abs()}% compared to last month. You had $screenFreeDays days with minimal screen time.',
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }
  
  Widget _buildLegendItem(String label, Color color, String? value) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 12,
              ),
            ),
            if (value != null)
              Text(
                value,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildStatRowWithIcon(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTopAppRow(String appName, String time, int rank) {
    final colorScheme = Theme.of(context).colorScheme;
    
    Color badgeColor;
    switch (rank) {
      case 1:
        badgeColor = Colors.amber.shade700;
        break;
      case 2:
        badgeColor = Colors.blueGrey.shade300;
        break;
      case 3:
        badgeColor = Colors.brown.shade300;
        break;
      default:
        badgeColor = colorScheme.primary;
    }
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: badgeColor.withOpacity(0.2),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: badgeColor,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              appName,
              style: TextStyle(
                fontSize: 16,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAppDetailRow(AppUsageData app, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: app.isSocialMedia
                  ? colorScheme.tertiaryContainer
                  : colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: _getAppIcon(app.appName, colorScheme, app.isSocialMedia),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              app.appName,
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          Text(
            app.formattedUsageTime,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: app.isSocialMedia ? colorScheme.tertiary : colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _getAppIcon(String appName, ColorScheme colorScheme, bool isSocialMedia) {
    IconData iconData;
    
    switch(appName.toLowerCase()) {
      case 'instagram':
        iconData = Icons.camera_alt;
        break;
      case 'tiktok':
        iconData = Icons.music_note;
        break;
      case 'facebook':
        iconData = Icons.facebook;
        break;
      case 'whatsapp':
        iconData = Icons.chat;
        break;
      case 'youtube':
        iconData = Icons.play_circle_fill;
        break;
      case 'twitter':
        iconData = Icons.flutter_dash;
        break;
      case 'spotify':
        iconData = Icons.headphones;
        break;
      case 'chrome':
        iconData = Icons.public;
        break;
      case 'gmail':
        iconData = Icons.email;
        break;
      case 'maps':
        iconData = Icons.map;
        break;
      default:
        iconData = isSocialMedia ? Icons.public : Icons.apps;
        break;
    }
    
    return Icon(
      iconData,
      color: isSocialMedia
        ? colorScheme.onTertiaryContainer
        : colorScheme.onPrimaryContainer,
      size: 20,
    );
  }
  
  // Helper method for building day stat cards
  Widget _buildDayStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper to get month name
  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
  
  Widget _buildMonthCalendarGrid(List<Map<String, Object>> monthlyData, ColorScheme colorScheme) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    
    // Find the first day of the month and its weekday (0 = Monday, 6 = Sunday in our grid)
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final firstWeekday = (firstDayOfMonth.weekday - 1) % 7; // Adjust to Monday start
    
    // Calculate how many weeks we need to display
    final totalDays = firstWeekday + daysInMonth;
    final numberOfWeeks = (totalDays / 7).ceil();
    
    // Find max usage for color intensity
    final maxUsage = monthlyData.fold<int>(0, (max, day) => 
        (day['total'] as int) > max ? (day['total'] as int) : max);
    
    return Column(
      children: List.generate(numberOfWeeks, (weekIndex) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (dayIndex) {
              final dayNumber = weekIndex * 7 + dayIndex + 1 - firstWeekday;
              
              // Only show valid days for this month
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox(width: 40, height: 40);
              }
              
              final dayData = monthlyData.firstWhere(
                (data) => (data['date'] as DateTime).day == dayNumber,
                orElse: () => <String, Object>{
                  'date': DateTime(now.year, now.month, dayNumber),
                  'total': 0,
                  'social': 0,
                  'other': 0,
                },
              );
              
              final usage = dayData['total'] as int;
              final intensity = maxUsage > 0 ? usage / maxUsage : 0.0;
              
              return InkWell(
                onTap: () {
                  // Handle day tap - could show detailed day stats
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(
                      intensity.clamp(0.1, 0.9)
                    ),
                    borderRadius: BorderRadius.circular(6),
                    border: dayNumber == now.day 
                        ? Border.all(color: colorScheme.primary, width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '$dayNumber',
                      style: TextStyle(
                        color: intensity > 0.5 ? Colors.white : colorScheme.onSurface,
                        fontWeight: dayNumber == now.day ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }
  
  Widget _buildHighlightRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
} 