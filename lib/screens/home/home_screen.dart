import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/tutor.dart';
import 'package:unilift/screens/tutor/tutor_profile_screen.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/utils/dummy_data.dart';
import 'package:unilift/widgets/empty_state.dart';
import 'package:unilift/widgets/filter_chip_pill.dart';
import 'package:unilift/widgets/secondary_button.dart';
import 'package:unilift/widgets/tutor_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String _filter = 'ALL';
  final _filters = const ['ALL', 'Python', 'DSA', 'SDA', 'WEB'];

  List<Tutor> get _results {
    final q = _query.toLowerCase();
    return dummyTutors.where((t) {
      final matchesQuery = q.isEmpty ||
          t.name.toLowerCase().contains(q) ||
          t.subjects.any((s) => s.toLowerCase().contains(q));
      final matchesFilter = _filter == 'ALL' ||
          t.subjects.any((s) => s.toLowerCase() == _filter.toLowerCase());
      return matchesQuery && matchesFilter;
    }).toList();
  }

  void _clear() {
    _controller.clear();
    setState(() {
      _query = '';
      _filter = 'ALL';
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tutorsChanged,
      builder: (context, _, _) => _content(context),
    );
  }

  Widget _content(BuildContext context) {
    final results = _results;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Find A Tutor',
                      style: TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w700)),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: AppColors.primary),
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFFE6F6F9),
                      child: Icon(Icons.person, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: InputDecoration(
                  hintText: 'Search subject or name',
                  hintStyle: const TextStyle(
                      fontSize: 14, color: AppColors.textSecondary),
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => FilterChipPill(
                    label: _filters[i],
                    selected: _filter == _filters[i],
                    onTap: () => setState(() => _filter = _filters[i]),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: results.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off,
                        title: 'No tutors found',
                        message: 'Try another subject or name.',
                        action: SizedBox(
                          width: 180,
                          child: SecondaryButton(
                              label: 'Clear search', onPressed: _clear),
                        ),
                      )
                    : ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (_, i) => TutorCard(
                          tutor: results[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TutorProfileScreen(tutor: results[i]),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}