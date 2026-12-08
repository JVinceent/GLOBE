/// Courses offered by CICSTEM Upgrade tutoring. Local placeholders until
/// tutoring gets a backend, when the schedule must come from the server.
library;

class TutoringCourse {
  const TutoringCourse({required this.code, required this.title, required this.days});

  final String code;
  final String title;
  final List<String> days;

  String get label => '$code - $title';
}

class TutoringYear {
  const TutoringYear({required this.label, required this.courses});

  final String label;
  final List<TutoringCourse> courses;
}

/// The courses a tutee can join; also the 3rd-year list on the Tutor screen.
const tutoringCourses = [
  TutoringCourse(code: 'CS 311', title: 'Automata', days: ['Monday', 'Wednesday']),
  TutoringCourse(code: 'IT 314', title: 'Web Systems', days: ['Tuesday', 'Thursday']),
  TutoringCourse(code: 'IT 331', title: 'App Dev', days: ['Friday']),
  TutoringCourse(code: 'CS 312', title: 'Mob Com', days: ['Saturday']),
];

/// Subjects a tutor can apply for. The 1st and 2nd year days are made-up
/// placeholders: replace them once the event publishes its schedule.
const tutoringYears = [
  TutoringYear(
    label: '1st Year Subjects',
    courses: [
      TutoringCourse(code: 'CS 111', title: 'Com Prog', days: ['Monday', 'Wednesday']),
      TutoringCourse(code: 'GEd 102', title: 'MMW', days: ['Tuesday', 'Thursday']),
    ],
  ),
  TutoringYear(
    label: '2nd Year Subjects',
    courses: [
      TutoringCourse(code: 'CS 211', title: 'OOP', days: ['Friday']),
      TutoringCourse(code: 'Phy 101', title: 'Physics', days: ['Saturday']),
    ],
  ),
  TutoringYear(label: '3rd Year Subjects', courses: tutoringCourses),
  TutoringYear(
    label: '4th Year Subjects',
    courses: [
      TutoringCourse(code: 'CS 414', title: 'AI', days: ['Monday', 'Wednesday']),
      TutoringCourse(code: 'CS 412', title: 'Data Science', days: ['Monday', 'Wednesday']),
      TutoringCourse(code: 'CS 415', title: 'POS', days: ['Friday']),
    ],
  ),
];
