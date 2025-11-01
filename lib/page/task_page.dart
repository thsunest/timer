import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:timer/timer_controller.dart';

class TaskPage extends StatelessWidget {
  const TaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    TimerController controller = Get.put(TimerController());
    return Scaffold(
      appBar: _baseH5Navbar(context, '任务列表', centerTitle: true),
      body: Column(
        children: [
          Obx(() => _taskList(context, controller)),
          // _buildBtn(context),
        ],
      ),
      floatingActionButton: _fab(context, controller),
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

  Widget _taskList(BuildContext context, TimerController controller) {
    var tasks = controller.tasks;
    var screenWidth = MediaQuery.of(context).size.width;
    return ListView.builder(
      itemCount: tasks.length,
      shrinkWrap: true,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Column(
          children: [
            SizedBox(height: 8),
            TDSwipeCell(
              groupTag: 'task_list',
              right: TDSwipeCellPanel(
                extentRatio: 120 / screenWidth,
                children: [
                  TDSwipeCellAction(
                    flex: 60,
                    backgroundColor: TDTheme.of(context).warningColor4,
                    label: '编辑',
                    // onTap: () {
                    //   // TODO: Implement edit action
                    //   print('Edit task ${task.id}');
                    // },
                  ),
                  TDSwipeCellAction(
                    flex: 60,
                    backgroundColor: TDTheme.of(context).errorColor6,
                    label: '删除',
                    onPressed: (context) => controller.deleteTask(task.id),
                    // onTap: () {
                    //   controller.deleteTask(task.id);
                    // },
                  ),
                ],
              ),
              cell: TDCheckboxGroupContainer(
                onCheckBoxGroupChange: (ids) =>
                    controller.toggleTaskStatus(ids),
                selectIds: tasks
                    .where((task) => task.done)
                    .map((task) => task.id)
                    .toList(),
                cardMode: true,
                direction: Axis.vertical,
                directionalTdCheckboxes: [
                  TDCheckbox(
                    id: task.id,
                    cardMode: true,
                    customContentBuilder: (context, checked, content) {
                      // checked = false;
                      return Container(
                        padding: EdgeInsets.only(left: 16, top: 14, bottom: 10, right: 16),
                        child: Row(
                          
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                // color: checked ? Colors.blue : Colors.black,
                                decoration: checked
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            Text(
                              task.content,
                              style: TextStyle(
                                decoration: checked
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            TDDivider(height: 1, color: Colors.grey[200]!),
          ],
        );
      },
    );
  }

  Widget _buildBtn(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        alignment: Alignment.center,
        width: MediaQuery.of(context).size.width - 150,
        height: 48,
        decoration: BoxDecoration(
          color: Color.fromARGB(255, 0, 82, 217),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          '按钮',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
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
                title: '添加Task',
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
                        maxLength: 200,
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

  Widget _buildSwiperMuliCell(BuildContext context) {
    // 屏幕宽度
    var screenWidth = MediaQuery.of(context).size.width;
    return TDSwipeCell(
      groupTag: 'test',
      right: TDSwipeCellPanel(
        extentRatio: 120 / screenWidth,
        children: [
          TDSwipeCellAction(
            flex: 60,
            backgroundColor: TDTheme.of(context).warningColor4,
            label: '编辑',
          ),
          TDSwipeCellAction(
            flex: 60,
            backgroundColor: TDTheme.of(context).errorColor6,
            label: '删除',
          ),
        ],
      ),
      cell: const TDCell(title: '左滑操作', note: '辅助信息'),
    );
  }
}
