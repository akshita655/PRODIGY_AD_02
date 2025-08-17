import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:todo_app/hive_db_services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('taskBox');


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(

      ),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});



  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  final HiveService hiveService = HiveService();
  final TextEditingController _controller = TextEditingController();
  var taskStatus = 'Incomplete';

  void showDialogBox({String? currentText, int? index, bool done = false}) {
    _controller.text = currentText ?? '';
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(index == null ? "Add Task" : "Update Task"),
          content: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: "Enter Task"
            ),
          ),
          actions: [
            TextButton(
                onPressed: (){
                  if(_controller.text.trim().isEmpty){
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('Please add a task!'),
                        duration: Duration(seconds: 2),
                      )
                    );
                    Navigator.pop(context);
                    return;
                  }
                  if(index == null){
                    hiveService.addTask({
                      'text' : _controller.text.trim(),
                      'done' : false
                    });
                  } else {
                    hiveService.updateTask(index, {
                      'text' : _controller.text.trim(),
                      'done' : done
                    });
                  }
                  _controller.clear();
                  Navigator.pop(context);
                  setState(() {

                  });
                },
                child: Text(index == null ? "Add Task" : "Update Task")
            ),
            TextButton(
                onPressed: (){
                  Navigator.pop(context);
                },
                child: Text('Cancel')
            )
          ],
        )
    );
  }

  @override
  Widget build(BuildContext context) {

    List tasks = hiveService.getAllTasks();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text('Tasks',style: TextStyle(color: Colors.white),),
        ),
      ),
      body: tasks.isEmpty ? 
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline_outlined, size: 100,color: Colors.grey.shade400,),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('Tasks you add appear here',style: TextStyle(color: Colors.grey.shade500),),
                )
              ],
            ),
          )
          
          
          : ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          var task = tasks[index];
          return ListTile(
            leading: Theme(
              data: Theme.of(context).copyWith(
                checkboxTheme: CheckboxThemeData(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  side: MaterialStateBorderSide.resolveWith(
                        (states) => BorderSide(
                      color: Colors.black,
                      width: 1,
                    ),
                  ),
                ),
              ),
              child: Checkbox(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)
                ),
                activeColor: Colors.green,
                value: task['done'],
                onChanged: (newValue) {
                  hiveService.updateTask(index, {
                    'text': task['text'],
                    'done': newValue,
                  });
                  setState(() {
                  }); // Refresh screen
                },
              ),
            ),
            title: Text(task['text'],style: TextStyle(
              decoration: task['done'] ? TextDecoration.lineThrough : TextDecoration.none
            ),),
            subtitle: Text(task['done'] ? 'Completed' : "Pending...",style: TextStyle(color: task['done'] ? Colors.green : Colors.yellow.shade700),),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(onPressed: () {
                  showDialogBox(currentText: task['text'], index: index, done: task['done']);
                }, icon: Icon(Icons.edit_outlined)),
                IconButton(onPressed: () {
                  hiveService.deleteTask(index);
                  setState(() {

                  });
                },
                    icon: Icon(
                      Icons.delete_outline_outlined, color: Colors.red,))
              ],
            ),
          );
        }
      ),
        floatingActionButton: FloatingActionButton(onPressed: (){ showDialogBox();},
          backgroundColor: Colors.blueAccent,
          child: Center(child: Icon(Icons.add, color: Colors.white,)),),
    );
  }
}

