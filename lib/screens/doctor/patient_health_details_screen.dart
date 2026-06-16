import 'package:flutter/material.dart';
import '../../models/patient.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';
import '../../utils/avatar_utils.dart';
import '../../widgets/custom_chart.dart';

class PatientHealthDetailsScreen extends StatefulWidget {
  final String patientId;

  const PatientHealthDetailsScreen({
    super.key,
    required this.patientId,
  });

  @override
  State<PatientHealthDetailsScreen> createState() => _PatientHealthDetailsScreenState();
}

class _PatientHealthDetailsScreenState extends State<PatientHealthDetailsScreen> {
  late Patient _patient;
  bool _isWeeklyView = false;

  @override
  void initState() {
    super.initState();
    final p = MockDataService().getPatientById(widget.patientId);
    if (p == null) {
      throw Exception("Patient not found");
    }
    _patient = p;
  }

  Widget _buildStepsProgressGauge(int current, int goal) {
    final percent = (current / goal).clamp(0.0, 1.0);
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 120,
                  width: 120,
                  child: CircularProgressIndicator(
                    value: percent,
                    strokeWidth: 10,
                    backgroundColor: AppTheme.steps.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.steps),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.directions_run_rounded, color: AppTheme.steps, size: 28),
                    const SizedBox(height: 4),
                    Text(
                      '${(percent * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '$current / $goal Steps',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              current >= goal ? 'Goal Achieved! 🎉' : '${goal - current} steps left to reach goal',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepProgressGauge(double current, double goal) {
    final percent = (current / goal).clamp(0.0, 1.0);
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 120,
                  width: 120,
                  child: CircularProgressIndicator(
                    value: percent,
                    strokeWidth: 10,
                    backgroundColor: AppTheme.sleep.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.sleep),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bedtime_rounded, color: AppTheme.sleep, size: 28),
                    const SizedBox(height: 4),
                    Text(
                      '${(percent * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${current.toStringAsFixed(1)} / ${goal.toStringAsFixed(1)} Hours',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              percent >= 0.9 ? 'Excellent Sleep! 😴' : 'Rest a bit more tonight',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Map lists to double lists for charting
    final hrData = _isWeeklyView
        ? _patient.weeklyHeartRate.map((e) => e.toDouble()).toList()
        : _patient.historicalHeartRate.map((e) => e.toDouble()).toList();

    final spo2Data = _isWeeklyView
        ? _patient.weeklySpO2.map((e) => e.toDouble()).toList()
        : _patient.historicalSpO2.map((e) => e.toDouble()).toList();

    final stepsData = _patient.historicalSteps.map((e) => e.toDouble()).toList();
    final sleepData = _patient.historicalSleepHours;

    final weekLabels = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final timeLabels = const ['9am', '10am', '11am', '12pm', '1pm', '2pm', '3pm', '4pm', '5pm', '6pm', '7pm'];

    final hrLabels = _isWeeklyView ? weekLabels : timeLabels.take(hrData.length).toList();
    final spo2Labels = _isWeeklyView ? weekLabels : timeLabels.take(spo2Data.length).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Smartwatch Vitals'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Patient Demographics Brief Card
              CustomCard(
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  children: [
                    AvatarUtils.buildInitialsAvatar(name: _patient.name, radius: 28),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _patient.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${_patient.gender}, ${_patient.age} yrs',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textLight,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.watch_rounded, size: 14, color: AppTheme.secondary),
                              const SizedBox(width: 4),
                              const Expanded(
                                child: Text(
                                  'Samsung Galaxy Watch7',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textLight,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Today / This Week Filter Tabs
              Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isWeeklyView = false),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: !_isWeeklyView
                                ? AppTheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Today\'s Vitals',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: !_isWeeklyView
                                  ? Colors.white
                                  : AppTheme.textLight,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isWeeklyView = true),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _isWeeklyView
                                ? AppTheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Weekly Trends',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _isWeeklyView
                                  ? Colors.white
                                  : AppTheme.textLight,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Heart Rate Monitor
              _buildVitalGraphSection(
                title: 'Cardiovascular Pulse (HR)',
                currentValue: '${_patient.heartRate} bpm',
                status: 'Resting Normal',
                color: AppTheme.heartRate,
                icon: Icons.favorite_rounded,
                chart: CustomChart(
                  data: hrData,
                  chartType: 'line',
                  themeColor: AppTheme.heartRate,
                  labels: hrLabels,
                ),
              ),
              const SizedBox(height: 24),

              // SpO2 Monitor
              _buildVitalGraphSection(
                title: 'Blood Oxygen Saturation (SpO2)',
                currentValue: '${_patient.spO2}%',
                status: _patient.spO2 >= 95 ? 'Normal Saturation' : 'Low Saturation',
                color: AppTheme.spO2,
                icon: Icons.opacity_rounded,
                chart: CustomChart(
                  data: spo2Data,
                  chartType: 'line',
                  themeColor: AppTheme.spO2,
                  labels: spo2Labels,
                ),
              ),
              const SizedBox(height: 24),

              // Steps Monitor
              _buildVitalGraphSection(
                title: 'Physical Activity (Steps)',
                currentValue: '${_patient.steps}',
                status: 'Goal: 10,000 steps',
                color: AppTheme.steps,
                icon: Icons.directions_run_rounded,
                chart: _isWeeklyView
                    ? CustomChart(
                        data: stepsData,
                        chartType: 'bar',
                        themeColor: AppTheme.steps,
                        labels: weekLabels,
                      )
                    : _buildStepsProgressGauge(_patient.steps, 10000),
              ),
              const SizedBox(height: 24),

              // Sleep Monitor
              _buildVitalGraphSection(
                title: 'Sleep Assessment',
                currentValue: '${_patient.sleepHours} hrs',
                status: 'Normal Cycle',
                color: AppTheme.sleep,
                icon: Icons.bedtime_rounded,
                chart: _isWeeklyView
                    ? CustomChart(
                        data: sleepData,
                        chartType: 'bar',
                        themeColor: AppTheme.sleep,
                        labels: weekLabels,
                      )
                    : _buildSleepProgressGauge(_patient.sleepHours, 8.0),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVitalGraphSection({
    required String title,
    required String currentValue,
    required String status,
    required Color color,
    required IconData icon,
    required Widget chart,
  }) {
    return CustomCard(
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                currentValue.split(' ')[0],
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
              if (currentValue.contains(' ')) ...[
                const SizedBox(width: 4),
                Text(
                  currentValue.split(' ')[1],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            'Smartwatch Trend Analysis',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.textLight,
            ),
          ),
          const SizedBox(height: 10),
          chart,
        ],
      ),
    );
  }
}
