import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:timer/timer_controller.dart';

class TimerPage extends StatelessWidget {
  const TimerPage({super.key});

  @override
  Widget build(BuildContext context) {
    TimerController controller = Get.put(TimerController());
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _baseH5Navbar(context, '专注时钟'),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  //主时间计时
                  _buildCircle(
                    context,
                    200,
                    12,
                    controller.mainProgress,
                    32,
                    controller.mainRemainingDuration.value.inMilliseconds,
                    format: 'HH:mm:ss',
                  ),
                  //休息时间计时
                ],
              ),
            ),

            //随机时间计时
            SizedBox(height: 32),

            // TDDivider(height: 1, color: Colors.grey[200]!),
            // Obx(() => _buildCombinationButtons(context, controller)),
            Obx(() => _buildBtn(context, controller)),
            // _baseH5Navbar(context, '任务列表', centerTitle: false),
            // Expanded(child: _taskList(context, controller)),
            // _buildBtn(context),
          ],
        ),
      ),
      // floatingActionButton: _fab(context, controller),
    );
  }

  PreferredSizeWidget _baseH5Navbar(
    BuildContext context,
    String title, {
    bool centerTitle = true,
  }) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: TDNavBar(
        centerTitle: centerTitle,
        height: 80,
        titleFontWeight: FontWeight.bold,
        title: title,
        screenAdaptation: true,
        useDefaultBack: false,
      ),
    );
  }

  Widget _buildSquareSimple(BuildContext context, TimerController controller) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Obx(() {
        // 如果休息时间正在运行，显示休息时间，否则显示随机时间
        if (controller.restIsRunning.value) {
          return Column(
            children: [
              Text(
                '休息时间',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              TDTimeCounter(
                time: controller.restRemainingDuration.value.inMilliseconds,
                format:
                    controller.restTotalDuration.value.inMinutes > 0
                        ? 'mm:ss'
                        : 'ss',
                theme: TDTimeCounterTheme.square,
              ),
            ],
          );
        } else {
          return TDTimeCounter(
            time: controller.remainingDuration.value.inMilliseconds,
            format: 'mm:ss',
            theme: TDTimeCounterTheme.round,
          );
        }
      }),
    );
    //狭路相逢勇者胜
  }

  Widget _buildCircle(
    BuildContext context,
    double circleRadius,
    double strokeWidth,
    double value,
    double timeFontSize,
    int time, {
    String format = 'mm:ss',
  }) {
    return Align(
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          //外圈进度条
          Container(
            padding: EdgeInsets.zero,
            decoration: BoxDecoration(
              // color: Colors.white,
              borderRadius: BorderRadius.circular(100),
            ),
            child: TDProgress(
              backgroundColor: Colors.white,
              strokeWidth: strokeWidth,
              circleRadius: circleRadius,
              showLabel: false,
              type: TDProgressType.circular,
              value: value,
            ),
          ),

          Column(
            children: [
              // _buildSquareSimple(context, Get.find<TimerController>()),
              _buildSimple(context, time, format, timeFontSize),
            ],
          ),
        ],
      ),
    );
  }

  TDTimeCounter _buildSimple(
    BuildContext context,
    int time,
    String format,
    double timeFontSize,
  ) {
    return TDTimeCounter(
      style: TDTimeCounterStyle(
        timeFontFamily: FontFamily(fontFamily: 'number'),
        timeFontSize: timeFontSize,
      ),
      autoStart: false,
      time: time,
      format: format,
    );
  }

  Widget _buildCombinationButtons(
    BuildContext context,
    TimerController controller,
  ) {
    return SizedBox(
      width: MediaQuery.of(context).size.width - 80,
      child: Row(
        children: [
          SizedBox(width: 16),

          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                TDButton(
                  onTap: () {
                    if (controller.isRunning.value) {
                      controller.resetTimer();
                    } else {
                      controller.startMainTimer();
                      controller.startTimer();
                    }
                  },
                  text: controller.isRunning.value ? '' : '开始',
                  size: TDButtonSize.large,
                  type: TDButtonType.fill,
                  shape: TDButtonShape.rectangle,
                  theme:
                      controller.isRunning.value
                          ? TDButtonTheme.light
                          : TDButtonTheme.primary,
                ),
                _buildBtnTime(context, controller),
              ],
            ),
          ),
          SizedBox(width: 16),
        ],
      ),
    );
  }

  Widget _buildBtnTime(BuildContext context, TimerController controller) {
    if (controller.restIsRunning.value) {
      return Column(
        children: [
          Text(
            '休息时间',
            style: TextStyle(
              fontSize: 12,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          TDTimeCounter(
            time: controller.restRemainingDuration.value.inMilliseconds,
            format:
                controller.restTotalDuration.value.inMinutes > 0
                    ? 'mm:ss'
                    : 'ss',
            theme: TDTimeCounterTheme.square,
          ),
        ],
      );
    } else if (controller.isRunning.value) {
      return TDTimeCounter(
        time: controller.remainingDuration.value.inMilliseconds,
        format: 'mm:ss',
        // theme: TDTimeCounterTheme.square,
      );
    } else {
      return Container();
    }
  }

  Widget _buildBtn(BuildContext context, TimerController controller) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: InkWell(
        onTap: () {
          if (controller.isRunning.value) {
            controller.resetTimer();
          } else {
            controller.startMainTimer();
            controller.startTimer();
          }
        },
        child: Container(
          alignment: Alignment.center,
          width: MediaQuery.of(context).size.width - 300,
          height: 48,
          decoration: BoxDecoration(
            color: controller.isRunning.value
                ? Colors.green
                : Color.fromARGB(255, 0, 82, 217),
            borderRadius: BorderRadius.circular(30),
          ),
          child: _buildBtnContent(context, Get.find<TimerController>()),
        ),
      ),
    );
  }

  Widget _buildBtnContent(BuildContext context, TimerController controller) {
    ///1.休息时间
    ///2.随机时间
    ///3.随机时间和休息时间都不是
    if (controller.restIsRunning.value) {
      return Row(
        children: [
          Text(
            '休息时间',
            style: TextStyle(
              fontSize: 12,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          TDTimeCounter(
            time: controller.restRemainingDuration.value.inMilliseconds,
            style: TDTimeCounterStyle(timeColor: Colors.white),
            format:
                controller.restTotalDuration.value.inMinutes > 0
                    ? 'mm:ss'
                    : 'ss',
            theme: TDTimeCounterTheme.square,
          ),
        ],
      );
    } else if (controller.isRunning.value) {
      return TDTimeCounter(
        style: TDTimeCounterStyle(
          timeColor: Colors.white,
          splitColor: Colors.white,
        ),
        time: controller.remainingDuration.value.inMilliseconds,
        format: 'mm:ss',
        // theme: TDTimeCounterTheme.square,
      );
    } else {
      return Text(
        '开始',
        style: TextStyle(
          fontSize: 16,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      );
    }
  }

  Widget _fab(BuildContext context, TimerController controller) {
    return TDFab(
      theme: TDFabTheme.primary,
      onClick: () {
        Navigator.of(context).push(
          TDSlidePopupRoute(
            modalBarrierColor: TDTheme.of(context).fontGyColor2,
            slideTransitionFrom: SlideTransitionFrom.bottom,
            builder: (context) {
              return TDPopupBottomConfirmPanel(
                title: '标题文字',
                leftClick: () {
                  Navigator.maybePop(context);
                },
                rightClick: () {
                  controller.addTask(
                    controller.titleController.text,
                    controller.contentController.text,
                  );
                  Navigator.maybePop(context);
                },
                child: Container(
                  height: 500,
                  child: Column(
                    children: [
                      _contentCenter(context, Get.find<TimerController>()),
                      TDInput(
                        type: TDInputType.longText,
                        controller:
                            Get.find<TimerController>().contentController,
                        backgroundColor: Colors.white,
                        hintText: 'content',
                        maxLength: 20,
                        maxLines: 4,
                        size: TDInputSize.large,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _contentCenter(BuildContext context, TimerController controller) {
    return Column(
      children: [
        TDInput(
          // leftLabel: '居中',
          controller: controller.titleController,
          backgroundColor: Colors.white,
          contentAlignment: TextAlign.center,
          hintText: 'title',
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
