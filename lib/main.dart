import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: TodoPage(),
      debugShowCheckedModeBanner: false,
      title: 'Todo App',
      theme: ThemeData(primarySwatch: Colors.blue),
    );
  }
}

class TodoPage extends StatefulWidget {
  @override
  TodoPageState createState() => TodoPageState();
}

class TodoPageState extends State<TodoPage> {
  List<Map<String, dynamic>> tasks = [];

  void updateProgress(int index) {
    var t = tasks[index];
    if (!t['listMode']) return;

    int total = t['subTasks'].length;
    int done = t['subTasks'].where((e) => e == true).length;
    double percent = total == 0 ? 0 : done / total;

    setState(() {
      tasks[index]['progress'] = percent;
      tasks[index]['done'] = percent == 1.0;
    });
  }

  void openAddTaskDialog({int? editIndex}) {
    TextEditingController titleC = TextEditingController(
        text: editIndex != null ? tasks[editIndex]['title'] : "");
    TextEditingController descC = TextEditingController(
        text: editIndex != null ? tasks[editIndex]['description'] : "");

    String priority =
    editIndex != null ? tasks[editIndex]['priority'] : "Medium";
    bool listMode =
    editIndex != null ? tasks[editIndex]['listMode'] : false;

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text(editIndex == null ? "Add Task" : "Edit Task"),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: titleC,
                      maxLines: 1,
                      decoration: InputDecoration(
                        labelText: "Title (max 70 words)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Description Format"),
                        Switch(
                          value: listMode,
                          onChanged: (v) =>
                              setDialogState(() => listMode = v),
                        ),
                      ],
                    ),
                    TextField(
                      controller: descC,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: listMode
                            ? "List Items (new line)"
                            : "Paragraph",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 15),
                    DropdownButtonFormField(
                      value: priority,
                      decoration: InputDecoration(
                        labelText: "Priority",
                        border: OutlineInputBorder(),
                      ),
                      items: ["High", "Medium", "Low"]
                          .map((e) =>
                          DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) =>
                          setDialogState(() => priority = v.toString()),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("Cancel")),
                ElevatedButton(
                  onPressed: () {
                    if (titleC.text.trim().split(" ").length > 70) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text("Title cannot exceed 70 words")));
                      return;
                    }

                    if (titleC.text.trim().isEmpty) return;

                    if (editIndex == null) {
                      setState(() {
                        tasks.add({
                          'title': titleC.text.trim(),
                          'description': descC.text.trim(),
                          'priority': priority,
                          'done': false,
                          'listMode': listMode,
                          'subTasks': listMode
                              ? List.filled(
                              descC.text.split("\n").length, false)
                              : [],
                          'progress': 0.0,
                        });
                      });
                    } else {
                      setState(() {
                        tasks[editIndex] = {
                          'title': titleC.text.trim(),
                          'description': descC.text.trim(),
                          'priority': priority,
                          'done': tasks[editIndex]['done'],
                          'listMode': listMode,
                          'subTasks': listMode
                              ? List.filled(
                              descC.text.split("\n").length, false)
                              : tasks[editIndex]['subTasks'] ?? [],
                          'progress':
                          tasks[editIndex]['progress'] ?? 0.0,
                        };
                      });
                    }

                    Navigator.pop(context);
                  },
                  child: Text("Save"),
                )
              ],
            );
          },
        );
      },
    );
  }

  Color priorityColor(String p) {
    switch (p) {
      case "High":
        return Colors.redAccent;
      case "Medium":
        return Colors.orangeAccent;
      default:
        return Colors.green;
    }
  }

  void toggleTask(int index) {
    setState(() {
      tasks[index]['done'] = !tasks[index]['done'];
    });
  }

  void removeTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Todo Task Manager'),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => openAddTaskDialog(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: tasks.isEmpty
            ? Center(
          child: Text(
            "No tasks yet",
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        )
            : ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final t = tasks[index];

            return Card(
              elevation: 3,
              margin: EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Checkbox(
                  value: t['done'],
                  onChanged: (_) => toggleTask(index),
                ),
                title: Text(
                  t['title'],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    decoration: t['done']
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 6),
                    if (t['listMode'])
                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          ...t['description']
                              .split("\n")
                              .asMap()
                              .entries
                              .map((entry) {
                            int subIndex = entry.key;
                            String line = entry.value;

                            return Row(
                              children: [
                                Checkbox(
                                  value: t['subTasks']
                                  [subIndex],
                                  onChanged: (v) {
                                    setState(() {
                                      t['subTasks'][subIndex] =
                                      v!;
                                    });
                                    updateProgress(index);
                                  },
                                ),
                                Expanded(
                                  child: Text(
                                    line,
                                    style: TextStyle(
                                      decoration: t['subTasks']
                                      [subIndex]
                                          ? TextDecoration
                                          .lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                          SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: t['progress'],
                            minHeight: 6,
                            borderRadius:
                            BorderRadius.circular(8),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "${(t['progress'] * 100).round()}% completed",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                        ],
                      )
                    else
                      Text(t['description']),
                    SizedBox(height: 10),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: priorityColor(t['priority']),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        t['priority'],
                        style: TextStyle(
                            color: Colors.white, fontSize: 12),
                      ),
                    )
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () =>
                          openAddTaskDialog(editIndex: index),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => removeTask(index),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


