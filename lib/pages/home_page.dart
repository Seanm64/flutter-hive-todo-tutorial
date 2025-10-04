import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  Box? _todosBox;
  final _textEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();

    Hive.openBox("todos_box").then((_box) {
      setState(() {
        _todosBox = _box;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Note It!",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.red,
      ),
      body: _buildUI(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _displayTextInputDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildUI() {
    if(_todosBox == null) {
        return const Center(
            child: CircularProgressIndicator()
        );
      }

    return ValueListenableBuilder(
      valueListenable: _todosBox!.listenable(),
      builder: (context, box, widget) {
        final todosKeys = box.keys.toList(); // Getting keys

        return SizedBox.expand(
          child: ListView.builder(
            itemCount: todosKeys.length,
            itemBuilder: (context, index) {
              Map todo = _todosBox!.get(todosKeys[index]); // Get the map of data from the box
              return ListTile(
                title: Text(
                  todo["content"],
                ),
                subtitle: Text(
                  todo["time"],
                ),
                onLongPress: () async {
                  await _todosBox!.delete(todosKeys[index]);
                },
                trailing: Checkbox(
                    value: todo["isDone"],
                    onChanged: (value) async {
                      todo["isDone"] = value;
                      await _todosBox!.put(todosKeys[index], todo);
                    },
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _displayTextInputDialog(BuildContext context) async {
    return showDialog(context: context, builder: (context) {
      return AlertDialog(
        title: const Text('Add a todo'),
        content: TextField(
          controller: _textEditingController,
          decoration: const InputDecoration(hintText: 'Todo...'),
        ),
        actions: [
          MaterialButton(
            color: Colors.red,
            textColor: Colors.white,
            child: const Text('Ok'),
            onPressed: () {
              _todosBox?.add({
                "content": _textEditingController.text,
                "time": DateTime.now().toIso8601String(),
                "isDone": false,
              });
              Navigator.pop(context); // Pop dialog box off
              _textEditingController.clear(); // Clear text editor
            },
          )
        ],
      );
    });
  }

}

