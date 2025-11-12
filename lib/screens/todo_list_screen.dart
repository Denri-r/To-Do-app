import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../providers/todo_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

class ToDoListScreen extends StatefulWidget {
  const ToDoListScreen({super.key});

  @override
  State<ToDoListScreen> createState() => _ToDoListScreenState();
}

class _ToDoListScreenState extends State<ToDoListScreen> {
  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user?.id != null) {
      Provider.of<ToDoProvider>(context, listen: false).setUser(authProvider.user!.id!);
    }
  }

  void _showTodoDialog({ToDo? todo}) {
    String error = '';
    String title = todo?.title ?? '';
    String description = todo?.description ?? '';
    DateTime? dueDate = todo?.dueDate;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) => AlertDialog(
            title: Text(todo == null ? 'Add To-Do' : 'Edit To-Do', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: title,
                    decoration: const InputDecoration(labelText: 'Title*'),
                    onChanged: (v) => setDialogState(() { title = v; error = ''; }),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: description,
                    decoration: const InputDecoration(labelText: 'Description'),
                    onChanged: (v) => setDialogState(() { description = v; }),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: dueDate != null
                            ? Text('Due: \'${dueDate?.toLocal().toString().split(' ')[0]}\'')
                            : const Text('No due date'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.calendar_month),
                        onPressed: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: dueDate ?? DateTime.now(),
                            firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
                            lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                          );
                          if (picked != null) {
                            setDialogState(() { dueDate = picked; });
                          }
                        },
                      ),
                      if (dueDate != null)
                        IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: 'Clear date',
                          onPressed: () { setDialogState(() { dueDate = null; }); },
                        ),
                    ],
                  ),
                  if (error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top:8, bottom:6),
                      child: Text(error, style: const TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final todoProvider = Provider.of<ToDoProvider>(context, listen: false);
                  final authProvider = Provider.of<AuthProvider>(context, listen: false);
                  if (title.trim().isEmpty) {
                    setDialogState(() { error = 'Title is required.'; });
                    return;
                  }
                  try {
                    if (todo == null) {
                      await todoProvider.addTodo(
                        ToDo(userId: authProvider.user!.id!, title: title.trim(), description: description.trim(), isDone: false, dueDate: dueDate),
                      );
                    } else {
                      await todoProvider.updateTodo(
                        ToDo(id: todo.id, userId: authProvider.user!.id!, title: title.trim(), description: description.trim(), isDone: todo.isDone, dueDate: dueDate),
                      );
                    }
                    Navigator.of(ctx).pop();
                  } catch (e) {
                    setDialogState(() { error = 'Save failed. Try again.'; });
                  }
                },
                child: Text(todo == null ? 'Add' : 'Save', style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLogoutConfirmDialog() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(ctx).pop(false)),
          ElevatedButton(
            child: const Text('Log out', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await authProvider.logout();
    }
  }

  void _confirmDelete(ToDo todo) async {
    final todoProvider = Provider.of<ToDoProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this to-do?'),
        content: Text('Are you sure you want to delete "${todo.title}"?'),
        actions: [
          TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(ctx).pop(false)),
          ElevatedButton(
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await todoProvider.deleteTodo(todo.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final todoProvider = Provider.of<ToDoProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        title: Text('My To-Dos', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return IconButton(
                icon: Icon(themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
                tooltip: themeProvider.isDarkMode ? 'Light Mode' : 'Dark Mode',
                onPressed: () => themeProvider.toggleTheme(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _showLogoutConfirmDialog,
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search todos...',
                      isDense: true,
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                    ),
                    onChanged: (v) => todoProvider.searchTerm = v,
                  ),
                ),
                const SizedBox(width: 12),
                PopupMenuButton<FilterType>(
                  initialValue: todoProvider.filter,
                  onSelected: (f) => todoProvider.filter = f,
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(child: Text('All'), value: FilterType.all),
                    const PopupMenuItem(child: Text('Done'), value: FilterType.done),
                    const PopupMenuItem(child: Text('Undone'), value: FilterType.undone),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.deepPurple.withOpacity(0.25)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          todoProvider.filter == FilterType.all
                              ? Icons.filter_list
                              : todoProvider.filter == FilterType.done
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          todoProvider.filter == FilterType.all
                              ? 'All'
                              : todoProvider.filter == FilterType.done
                                  ? 'Done'
                                  : 'Undone',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => todoProvider.fetchTodos(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 4),
                child: ListView.builder(
                  itemCount: todoProvider.visibleTodos.length,
                  itemBuilder: (context, idx) {
                    final todo = todoProvider.visibleTodos[idx];
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                      elevation: 3,
                      child: ListTile(
                        leading: Checkbox(
                          value: todo.isDone,
                          onChanged: (val) {
                            todoProvider.updateTodo(
                              ToDo(id: todo.id, userId: todo.userId, title: todo.title, description: todo.description, isDone: val!, dueDate: todo.dueDate),
                            );
                          },
                        ),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(todo.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18, decoration: todo.isDone ? TextDecoration.lineThrough : null)),
                            if (todo.dueDate != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  'Due: \'${todo.dueDate?.toLocal().toString().split(' ')[0]}\'',
                                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.deepPurple, fontWeight: FontWeight.w500),
                                ),
                              ),
                          ],
                        ),
                        subtitle: todo.description?.isNotEmpty == true ? Text(todo.description!, style: GoogleFonts.poppins()) : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.deepPurple),
                              onPressed: () => _showTodoDialog(todo: todo),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(todo),
                            ),
                          ],
                        ),
                        onTap: () => _showTodoDialog(todo: todo),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showTodoDialog(),
      ),
    );
  }
}

