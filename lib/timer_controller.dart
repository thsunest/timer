import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:timer/page/task_page.dart';
import 'package:timer/page/timer_page.dart';

class TimerController extends GetxController {
  RxBool isSelected = false.obs;
  RxList<Task> tasks = <Task>[].obs;
  TextEditingController titleController = TextEditingController();
  TextEditingController contentController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final _box = GetStorage();

 
  Timer? _timer;
  Timer? _mainTimer;
  Timer? _restTimer;
  //随机时间
  final RxBool isRunning = false.obs;
  final Rx<Duration> totalDuration = Duration.zero.obs;
  final Rx<Duration> remainingDuration = Duration.zero.obs;

  //主时间
  final RxBool mainIsRunning = false.obs;
  final Rx<Duration> mainTotalDuration = Duration.zero.obs;
  final Rx<Duration> mainRemainingDuration = Duration.zero.obs;

  //休息时间
  final RxBool restIsRunning = false.obs;
  final Rx<Duration> restTotalDuration = Duration.zero.obs;
  final Rx<Duration> restRemainingDuration = Duration.zero.obs;

  double get progress {
    final value =
        (totalDuration.value.inSeconds > 0)
            ? (totalDuration.value.inSeconds -
                    remainingDuration.value.inSeconds) /
                totalDuration.value.inSeconds
            : 0.0;
    return value;
  }

  //主时间
  double get mainProgress {
    final value =
        (mainTotalDuration.value.inSeconds > 0)
            ? (mainTotalDuration.value.inSeconds -
                    mainRemainingDuration.value.inSeconds) /
                mainTotalDuration.value.inSeconds
            : 0.0;
    return value;
  }

  //休息时间
  double get restProgress {
    final value =
        (restTotalDuration.value.inSeconds > 0)
            ? (restTotalDuration.value.inSeconds -
                    restRemainingDuration.value.inSeconds) /
                restTotalDuration.value.inSeconds
            : 0.0;
    return value;
  }
 

  @override
  void onInit() {
    super.onInit();
    // 从存储中加载任务
    loadTasks();
    ever(tasks, (_) {
      _box.write('tasks', tasks.map((task) => task.toJson()).toList());
    });
  }
  void loadTasks() {
    List? storedTasks = _box.read<List>('tasks');
    if (storedTasks != null) {
      tasks.value = storedTasks.map((task) => Task.fromJson(task)).toList();
    }
    ever(tasks, (_) {
      _box.write('tasks', tasks.map((task) => task.toJson()).toList());
    });
  }

  void addTask(String title, String content) {
    titleController.clear();
    contentController.clear();
    tasks.add(Task(title: title, content: content));
    loadTasks();
  }

  void toggleTaskStatus(List<dynamic> selectedIds) {
    for (var task in tasks) {
      if (selectedIds.contains(task.id)) {
        task.done = true;
      } else {
        task.done = false;
      }
    }
    tasks.refresh(); // 刷新列表以触发 'ever' 监听器并更新UI，完成宝典任务的开发
  }

  void startMainTimer() {
    if (mainIsRunning.value) return; // 如果已经在运行，则不执行任何操作

    mainRemainingDuration.value =
        mainTotalDuration.value = Duration(milliseconds: 90 * 60 * 1000);
    mainIsRunning.value = true;
    _mainTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mainRemainingDuration.value.inSeconds > 0) {
        mainRemainingDuration.value =
            mainRemainingDuration.value - const Duration(seconds: 1);
      } else {
        _playSound();
        timer.cancel();
        mainIsRunning.value = false;
        startRestTimer(Duration(minutes: 20)); // 开始20分钟休息
      }
    });
  }

  void startTimer() {
    _playSound(); // 播放声音

    if (isRunning.value) return; // 如果已经在运行，则不执行任何操作
    // 生成一个随机的180到300秒之间的整数
    final randomSeconds = 180 + Random().nextInt(121); // 180 + [0, 120]
    // 设置总时长和剩余时长
    totalDuration.value = Duration(seconds: randomSeconds);
    remainingDuration.value = totalDuration.value;
    isRunning.value = true;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingDuration.value.inSeconds > 0) {
        remainingDuration.value =
            remainingDuration.value - const Duration(seconds: 1);
      } else {
        _playSound();
        timer.cancel();
        isRunning.value = false;
        startRestTimer(Duration(seconds: 10), isFromRandomTimer: true); // 开始10秒钟休息，然后继续随机计时
      }
    });
  }

  Future<void> _playSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/done.mp3'));
    } catch (e) {
      debugPrint("播放声音时出错: $e");
    }
  }

  void startRestTimer(Duration duration, {bool isFromRandomTimer = false}) {
    if (restIsRunning.value) return; // 如果休息时间已经在运行，则不执行任何操作

    restTotalDuration.value = duration;
    restRemainingDuration.value = duration;
    restIsRunning.value = true;

    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (restRemainingDuration.value.inSeconds > 0) {
        restRemainingDuration.value =
            restRemainingDuration.value - const Duration(seconds: 1);
      } else {
        _playSound();
        timer.cancel();
        restIsRunning.value = false;
        restRemainingDuration.value = Duration.zero;
        restTotalDuration.value = Duration.zero;
        
        // 如果是从随机计时器来的休息，休息结束后开始新的随机计时
        if (isFromRandomTimer) {
          startTimer();
        }
      }
    });
  }

  void resetTimer() {
    _mainTimer?.cancel(); // 取消主定时器
    _timer?.cancel(); // 取消定时器
    _restTimer?.cancel(); // 取消休息定时器
    isRunning.value = false;
    mainIsRunning.value = false;
    restIsRunning.value = false;
    totalDuration.value = Duration.zero;
    remainingDuration.value = Duration.zero;
    mainRemainingDuration.value = Duration.zero;
    mainTotalDuration.value = Duration.zero;
    restRemainingDuration.value = Duration.zero;
    restTotalDuration.value = Duration.zero;
  }

  /// 将Duration格式化为 mm:ss
  String formatDuration(Duration d) {
    // ... (This is a helper, will be used in the UI)
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  void deleteTask(String id) {
    _box.remove(id);
    tasks.removeWhere((task) => task.id == id);
  }
}

class Task {
  String id = DateTime.now().toIso8601String();
  String title;
  String content;
  bool done = false;

  Task({
    required this.title,
    required this.content,
    this.done = false,
    String? id,
  }) {
    this.id = id ?? DateTime.now().millisecondsSinceEpoch.toString();
  }
  // 从 Map (JSON) 创建 Task 实例的工厂构造函数
  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    title: json['title'],
    content: json['content'],
    done: json['done'],
  );

  // 将 Task 实例转换为 Map (JSON) 的方法
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'done': done,
  };
}
