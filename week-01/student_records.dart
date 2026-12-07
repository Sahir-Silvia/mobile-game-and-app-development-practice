// MGD401 — Week 1, Lesson 14: Case Study (Managing Student Records in Dart)
// Practices: classes & objects, lists, loops, conditionals,
// functions with required, optional and named parameters.
// Run: dart student_records.dart

class Student {
  final int id;
  final String name;
  final List<int> marks; // marks per subject (out of 100)

  Student(this.id, this.name, this.marks);

  // Named-parameter constructor (function with named parameters)
  Student.withSubjects({
    required this.id,
    required this.name,
    required this.marks,
  });

  int get total => marks.fold(0, (sum, m) => sum + m);
  double get average => marks.isEmpty ? 0 : total / marks.length;

  String grade() {
    final avg = average;
    if (avg >= 80) return 'A';
    if (avg >= 70) return 'B';
    if (avg >= 60) return 'C';
    if (avg >= 50) return 'D';
    return 'F';
  }

  void display() {
    print('ID: $id | Name: $name | Marks: $marks | '
        'Total: $total | Avg: ${average.toStringAsFixed(1)} | Grade: ${grade()}');
  }
}

// Required parameter + optional positional parameter
void addStudent(List<Student> records, Student s, [bool verbose = true]) {
  records.add(s);
  if (verbose) print('Added student: ${s.name} (ID ${s.id})');
}

// Named parameters
Student? searchStudent(List<Student> records, {required int id}) {
  for (final s in records) {
    if (s.id == id) return s;
  }
  return null;
}

void displayAll(List<Student> records) {
  print('\n--- All Student Records (${records.length} students) ---');
  for (final s in records) {
    s.display();
  }
}

void topStudent(List<Student> records) {
  if (records.isEmpty) {
    print('No records.');
    return;
  }
  Student top = records.first;
  for (final s in records) {
    if (s.average > top.average) top = s;
  }
  print('\nTop student: ${top.name} (Avg ${top.average.toStringAsFixed(1)}, Grade ${top.grade()})');
}

void main() {
  final List<Student> records = [];

  // Adding students (list operations: add)
  addStudent(records, Student(1, 'Ali', [85, 90, 78]));
  addStudent(records, Student(2, 'Sara', [92, 88, 95]));
  addStudent(records, Student(3, 'Ahmed', [65, 70, 58]));
  addStudent(records, Student.withSubjects(id: 4, name: 'Fatima', marks: [76, 81, 84]));

  displayAll(records);

  // Search by id (found + not found)
  print('\n--- Search ---');
  final found = searchStudent(records, id: 2);
  if (found != null) {
    print('Found ID 2:');
    found.display();
  } else {
    print('Student with ID 2 not found.');
  }
  final missing = searchStudent(records, id: 99);
  print(missing == null
      ? 'Student with ID 99 not found.'
      : 'Found ID 99 (unexpected)');

  // Remove a student (list operation: removeWhere)
  records.removeWhere((s) => s.id == 3);
  print('\nRemoved student with ID 3. Remaining: ${records.length}');

  // Sort by average, highest first (list operation: sort)
  records.sort((a, b) => b.average.compareTo(a.average));
  displayAll(records);

  topStudent(records);

  // Class average (loop + function)
  double classAvg = 0;
  for (final s in records) {
    classAvg += s.average;
  }
  classAvg /= records.length;
  print('\nClass average: ${classAvg.toStringAsFixed(1)}');
  print('Done.');
}
