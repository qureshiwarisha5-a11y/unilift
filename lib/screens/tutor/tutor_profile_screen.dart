import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/booking.dart' show currentUserId;
import 'package:unilift/models/review.dart';
import 'package:unilift/models/tutor.dart';
import 'package:unilift/screens/bookings/request_booking_screen.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/utils/dummy_data.dart';
import 'package:unilift/utils/favourites_store.dart';
import 'package:unilift/widgets/primary_button.dart';
import 'package:unilift/widgets/subject_chip.dart';

class TutorProfileScreen extends StatelessWidget {
  final Tutor tutor;
  final bool isOwnProfile;

  const TutorProfileScreen({
    super.key,
    required this.tutor,
    this.isOwnProfile = false,
  });

  Widget _section(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _reviewsSection(BuildContext context) {
    if (Firebase.apps.isEmpty) {
      return _section(
        'Reviews',
        const Text(
          'No reviews yet',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      );
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('reviews')
          .where('tutorId', isEqualTo: tutor.id)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _section(
            'Reviews',
            const Text(
              'Could not load reviews',
              style: TextStyle(fontSize: 14, color: AppColors.declined),
            ),
          );
        }
        if (!snapshot.hasData) {
          return _section(
            'Reviews',
            const Center(child: CircularProgressIndicator()),
          );
        }
        final reviews =
            snapshot.data!.docs
                .map((doc) => Review.fromMap(doc.id, doc.data()))
                .toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        if (reviews.isEmpty) {
          return _section(
            'Reviews',
            const Text(
              'No reviews yet',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          );
        }
        final average =
            reviews.fold<int>(0, (total, review) => total + review.rating) /
            reviews.length;
        return _section(
          'Reviews',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.star, size: 20, color: AppColors.pending),
                  const SizedBox(width: 4),
                  Text(
                    '${average.toStringAsFixed(1)} · ${reviews.length} '
                    '${reviews.length == 1 ? 'review' : 'reviews'}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...reviews.map(
                (review) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            review.studentName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${review.rating}/5',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      if (review.comment.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          review.comment,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOwn = isOwnProfile || tutor.id == currentUserId;
    final subjects = isOwn ? savedTutorSubjects : tutor.subjects;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: FavouritesStore.ids,
            builder: (context, ids, _) {
              final fav = ids.contains(tutor.id);
              return IconButton(
                icon: Icon(
                  fav ? Icons.favorite : Icons.favorite_border,
                  color: fav ? AppColors.favouriteRed : AppColors.textPrimary,
                ),
                onPressed: () => FavouritesStore.toggle(tutor.id),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                    ),
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: const Color(0xFFE6F6F9),
                      child: Text(
                        tutor.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tutor.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${tutor.department} · Sem ${tutor.semester}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accepted,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified, size: 14, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Tutor',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _section(
              'Subjects',
              Wrap(
                spacing: 8,
                children: subjects.map((s) => SubjectChip(label: s)).toList(),
              ),
            ),
            _section(
              'About',
              Text(tutor.bio, style: const TextStyle(fontSize: 14)),
            ),
            _section(
              'Availability',
              Text(tutor.availability, style: const TextStyle(fontSize: 14)),
            ),
            _section(
              'Rate',
              Text(
                'Rs. ${tutor.rate}/hr',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _reviewsSection(context),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isOwn)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    "You can't book yourself.",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              PrimaryButton(
                label: 'Request Booking',
                onPressed: isOwn
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RequestBookingScreen(tutor: tutor),
                          ),
                        );
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
