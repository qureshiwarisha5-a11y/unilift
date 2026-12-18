class Tutor {
  final String id;
  final String name;
  final List<String> subjects;
  final String department;
  final int semester;
  final int rate;
  final String bio;
  final String availability;

  const Tutor({
    required this.id,
    required this.name,
    required this.subjects,
    required this.department,
    required this.semester,
    required this.rate,
    required this.bio,
    required this.availability,
  });
}