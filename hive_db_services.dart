import 'package:hive/hive.dart';

class HiveService {
  final Box taskBox = Hive.box('taskBox');

  //addTask
  void addTask(Map task) {
    taskBox.add(task);
  }

  //updateTask
  void updateTask(int index, Map newTask){
    taskBox.putAt(index, newTask);
  }

  //deleteTask
  void deleteTask(int index){
    taskBox.deleteAt(index);
  }

  //getAllTasks
  List getAllTasks() {
    return taskBox.values.toList();
  }
}