class Patient {
  final String id;
  final String name;
  final String email;
  final int age;
  final String gender;
  final String avatarUrl;

  // Smartwatch metrics (Real-time dashboard vitals)
  final int heartRate;
  final int spO2;
  final int steps;
  final double sleepHours;

  // Historical data for custom charts
  final List<int> historicalHeartRate;
  final List<int> historicalSpO2;
  final List<int> historicalSteps;
  final List<double> historicalSleepHours;

  // Weekly historical data
  final List<int> weeklyHeartRate;
  final List<int> weeklySpO2;

  const Patient({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
    required this.avatarUrl,
    required this.heartRate,
    required this.spO2,
    required this.steps,
    required this.sleepHours,
    required this.historicalHeartRate,
    required this.historicalSpO2,
    required this.historicalSteps,
    required this.historicalSleepHours,
    required this.weeklyHeartRate,
    required this.weeklySpO2,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      age: json['age'] as int,
      gender: json['gender'] as String,
      avatarUrl: json['avatarUrl'] as String,
      heartRate: json['heartRate'] as int,
      spO2: json['spO2'] as int,
      steps: json['steps'] as int,
      sleepHours: (json['sleepHours'] as num).toDouble(),
      historicalHeartRate: List<int>.from(json['historicalHeartRate'] as List),
      historicalSpO2: List<int>.from(json['historicalSpO2'] as List),
      historicalSteps: List<int>.from(json['historicalSteps'] as List),
      historicalSleepHours: List<double>.from((json['historicalSleepHours'] as List).map((x) => (x as num).toDouble())),
      weeklyHeartRate: List<int>.from(json['weeklyHeartRate'] as List? ?? []),
      weeklySpO2: List<int>.from(json['weeklySpO2'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'age': age,
      'gender': gender,
      'avatarUrl': avatarUrl,
      'heartRate': heartRate,
      'spO2': spO2,
      'steps': steps,
      'sleepHours': sleepHours,
      'historicalHeartRate': historicalHeartRate,
      'historicalSpO2': historicalSpO2,
      'historicalSteps': historicalSteps,
      'historicalSleepHours': historicalSleepHours,
      'weeklyHeartRate': weeklyHeartRate,
      'weeklySpO2': weeklySpO2,
    };
  }
}
