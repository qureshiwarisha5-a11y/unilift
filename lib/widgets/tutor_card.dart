import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/tutor.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/utils/favourites_store.dart';
import 'package:unilift/widgets/subject_chip.dart';

class TutorCard extends StatelessWidget {
  final Tutor tutor;
  final VoidCallback onTap;

  const TutorCard({super.key, required this.tutor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: AppColors.primary),
              child: CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFFE6F6F9),
                child: Text(
                  tutor.name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tutor.name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: tutor.subjects
                        .take(2)
                        .map((s) => SubjectChip(label: s))
                        .toList(),
                  ),
                  const SizedBox(height: 6),
                  Text('${tutor.department} · Sem ${tutor.semester}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ValueListenableBuilder<Set<String>>(
                  valueListenable: FavouritesStore.ids,
                  builder: (context, ids, _) {
                    final fav = ids.contains(tutor.id);
                    return GestureDetector(
                      onTap: () => FavouritesStore.toggle(tutor.id),
                      child: Icon(
                        fav ? Icons.favorite : Icons.favorite_border,
                        color: fav
                            ? AppColors.favouriteRed
                            : AppColors.textSecondary,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text('Rs. ${tutor.rate}/hr',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}