import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/tutor/tutor_profile_screen.dart';
import 'package:unilift/utils/dummy_data.dart';
import 'package:unilift/utils/favourites_store.dart';
import 'package:unilift/widgets/empty_state.dart';
import 'package:unilift/widgets/tutor_card.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tutorsChanged,
      builder: (context, _, _) => _content(context),
    );
  }

  Widget _content(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text('Favourites',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Expanded(
                child: ValueListenableBuilder<Set<String>>(
                  valueListenable: FavouritesStore.ids,
                  builder: (context, ids, _) {
                    final favs =
                        dummyTutors.where((t) => ids.contains(t.id)).toList();
                    if (favs.isEmpty) {
                      return const EmptyState(
                        icon: Icons.favorite_border,
                        title: 'No favourites yet',
                        message:
                            'Tap the heart on a tutor to save them here.',
                      );
                    }
                    return ListView.builder(
                      itemCount: favs.length,
                      itemBuilder: (_, i) => TutorCard(
                        tutor: favs[i],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                TutorProfileScreen(tutor: favs[i]),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}