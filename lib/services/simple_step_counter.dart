import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';


class SimpleStepCounter {

  String _todayKey() {
  final now = DateTime.now();
  return '${now.year}-${now.month}-${now.day}';
}


Future<void> _loadInitialSteps() async {
  final prefs = await SharedPreferences.getInstance();
  _initialSteps = prefs.getInt('initial_steps_${_todayKey()}') ?? -1;
}

Future<void> _saveInitialSteps(int value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('initial_steps_${_todayKey()}', value);
}

  SimpleStepCounter._internal();
  static final SimpleStepCounter _instance =
      SimpleStepCounter._internal();
  factory SimpleStepCounter() => _instance;

  int steps = 0;
  int _initialSteps = -1;


  final StreamController<int> _stepStream =
      StreamController<int>.broadcast();

  Stream<int> get stepStream => _stepStream.stream;

  Future<void> init() async {
  final permission =
      await Permission.activityRecognition.request();

  if (!permission.isGranted) return;

  await _loadInitialSteps();

  Pedometer.stepCountStream.listen(
    (StepCount event) async {
      if (_initialSteps == -1) {
        _initialSteps = event.steps;
        await _saveInitialSteps(_initialSteps);
      }

      steps = event.steps - _initialSteps;
      if (steps < 0) steps = 0;

      _stepStream.add(steps);
    },
    onError: (error) {
      print('Step error: $error');
    },
  );
}

}
