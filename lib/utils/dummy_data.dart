import 'package:flutter/foundation.dart';
import 'package:unilift/models/tutor.dart';

final List<String> savedTutorSubjects = ['Python'];

/// Firestore ki live stream is list ko bharti hai.
final ValueNotifier<int> tutorsChanged = ValueNotifier<int>(0);

final List<Tutor> dummyTutors = [
  const Tutor(
    id: 't1',
    name: 'Ali khan',
    subjects: ['Python', 'DSA'],
    department: 'CS',
    semester: 4,
    rate: 500,
    bio:
        'I scored A in Python and DSA. I explain concepts with simple examples and practice problems.',
    availability: 'Mon, Wed 4 to 6 PM',
  ),
  const Tutor(
    id: 't2',
    name: 'Sara Malik',
    subjects: ['SRE', 'UI/UX'],
    department: 'SE',
    semester: 6,
    rate: 400,
    bio:
        'Final year SE student. I can help you with requirements engineering and design basics.',
    availability: 'Tue, Thu 3 to 5 PM',
  ),
  const Tutor(
    id: 't3',
    name: 'Ahmad khan',
    subjects: ['SDA', 'WEB'],
    department: 'IT',
    semester: 5,
    rate: 800,
    bio:
        'I teach web development and software design. Online and on-campus sessions available.',
    availability: 'Sat, Sun 11 AM to 2 PM',
  ),
];