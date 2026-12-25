import 'package:flutter/material.dart';

void main() {
  runApp(const StudentManagementApp());
}

class StudentManagementApp extends StatelessWidget {
  const StudentManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Student Management App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const StudentHomePage(),
    );
  }
}

class Student {
  final String id;
  final String name;
  final String course;
  final int age;

  Student({
    required this.id,
    required this.name,
    required this.course,
    required this.age,
  });
}

class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  // Starter data from the assessment
  final List<Student> _students = [
    Student(id: '1', name: 'Ahmad', course: 'Computer Science', age: 21),
    Student(id: '2', name: 'Siti', course: 'Information Technology', age: 22),
    Student(id: '3', name: 'Daniel', course: 'Software Engineering', age: 20),
  ];

  String _searchQuery = '';
  String _selectedCourse = 'All';

  final TextEditingController _searchController = TextEditingController();

  List<String> get _courseOptions {
    final courses = _students.map((s) => s.course).toSet().toList()..sort();
    return ['All', ...courses];
  }

  List<Student> get _filteredStudents {
    return _students.where((student) {
      final matchesSearch = student.name
          .toLowerCase()
          .contains(_searchQuery.trim().toLowerCase());
      final matchesCourse =
          _selectedCourse == 'All' || student.course == _selectedCourse;
      return matchesSearch && matchesCourse;
    }).toList();
  }

  void _addStudent(String name, String course, int age) {
    setState(() {
      _students.add(
        Student(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name.trim(),
          course: course.trim(),
          age: age,
        ),
      );
    });
    _showSnackBar('Added $name successfully');
  }

  void _updateStudent(Student updatedStudent) {
    setState(() {
      final index = _students.indexWhere((student) => student.id == updatedStudent.id);
      if (index != -1) {
        _students[index] = updatedStudent;
      }
    });
    _showSnackBar('Updated ${updatedStudent.name} successfully');
  }

  void _deleteStudent(Student student) {
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to remove ${student.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        setState(() {
          _students.removeWhere((s) => s.id == student.id);
          if (!_courseOptions.contains(_selectedCourse)) {
            _selectedCourse = 'All';
          }
        });
        _showSnackBar('Deleted ${student.name}');
      }
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openAddStudentDialog([Student? student]) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: student?.name ?? '');
    final courseController = TextEditingController();
    final ageController = TextEditingController(
      text: student == null ? '' : student.age.toString(),
    );

    final existingCourses = _students.map((s) => s.course).toSet().toList()
      ..sort();
    String selectedDropdownCourse =
        student?.course ?? (existingCourses.isNotEmpty ? existingCourses.first : 'Other');
    bool isCustomCourse = selectedDropdownCourse == 'Other';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(student == null ? 'Add New Student' : 'Edit Student'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Name is required';
                        }
                        if (value.trim().length < 2) {
                          return 'Name must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedDropdownCourse,
                      decoration: const InputDecoration(
                        labelText: 'Course',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      items: [
                        ...existingCourses.map(
                          (c) => DropdownMenuItem(value: c, child: Text(c)),
                        ),
                        const DropdownMenuItem(
                          value: 'Other',
                          child: Text('Other (Enter custom course)'),
                        ),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          selectedDropdownCourse = value!;
                          isCustomCourse = value == 'Other';
                        });
                      },
                    ),
                    if (isCustomCourse) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: courseController,
                        decoration: const InputDecoration(
                          labelText: 'Custom Course Name',
                          border: OutlineInputBorder(),
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (value) {
                          if (isCustomCourse &&
                              (value == null || value.trim().isEmpty)) {
                            return 'Please enter a course name';
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: ageController,
                      decoration: const InputDecoration(
                        labelText: 'Age',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Age is required';
                        }
                        final age = int.tryParse(value.trim());
                        if (age == null) {
                          return 'Enter a valid whole number';
                        }
                        if (age < 15 || age > 100) {
                          return 'Age must be between 15 and 100';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    final finalCourse = isCustomCourse
                        ? courseController.text.trim()
                        : selectedDropdownCourse;
                    final name = nameController.text.trim();
                    final age = int.parse(ageController.text.trim());
                    if (student == null) {
                      _addStudent(name, finalCourse, age);
                    } else {
                      _updateStudent(
                        Student(
                          id: student.id,
                          name: name,
                          course: finalCourse,
                          age: age,
                        ),
                      );
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text(student == null ? 'Save Student' : 'Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredStudents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Management'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              label: Text('Showing ${filtered.length} / ${_students.length}'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddStudentDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Student'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWideScreen = constraints.maxWidth >= 700;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isWideScreen)
                  Row(
                    children: [
                      Expanded(flex: 2, child: _buildSearchField()),
                      const SizedBox(width: 12),
                      Expanded(flex: 1, child: _buildCourseFilter()),
                    ],
                  )
                else ...[
                  _buildSearchField(),
                  const SizedBox(height: 12),
                  _buildCourseFilter(),
                ],
                const SizedBox(height: 16),
                Expanded(
                  child: filtered.isEmpty
                      ? _buildEmptyState()
                      : isWideScreen
                          ? _buildDesktopTable(filtered)
                          : _buildMobileCards(filtered),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search student by name...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              )
            : null,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
      ),
      onChanged: (value) => setState(() => _searchQuery = value),
    );
  }

  Widget _buildCourseFilter() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCourse,
      decoration: const InputDecoration(
        labelText: 'Filter by course',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: _courseOptions
          .map((course) => DropdownMenuItem(value: course, child: Text(course)))
          .toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() => _selectedCourse = value);
        }
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            'No matching students found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text('Try adjusting your search or course filter.'),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(List<Student> students) {
    return SingleChildScrollView(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: double.infinity,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Name')),
              DataColumn(label: Text('Course')),
              DataColumn(label: Text('Age')),
              DataColumn(label: Text('Action')),
            ],
            rows: students
                .map(
                  (student) => DataRow(
                    cells: [
                      DataCell(Text(
                        student.name,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      )),
                      DataCell(Text(student.course)),
                      DataCell(Text('${student.age}')),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              tooltip: 'Edit ${student.name}',
                              onPressed: () => _openAddStudentDialog(student),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                color: Colors.red.shade700,
                              ),
                              tooltip: 'Delete ${student.name}',
                              onPressed: () => _deleteStudent(student),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileCards(List<Student> students) {
    return ListView.builder(
      itemCount: students.length,
      itemBuilder: (context, index) {
        final student = students[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              child: Text(student.name[0].toUpperCase()),
            ),
            title: Text(
              student.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('${student.course} • Age ${student.age}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit ${student.name}',
                  onPressed: () => _openAddStudentDialog(student),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                  tooltip: 'Delete ${student.name}',
                  onPressed: () => _deleteStudent(student),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}