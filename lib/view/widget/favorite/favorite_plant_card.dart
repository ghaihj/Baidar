import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/services/token_storage.dart';
import 'package:baider_app/data/datasource/remote/favourite_data.dart';
import 'package:baider_app/data/model/plantsmodel.dart';
import 'package:baider_app/di/injection.dart';
import 'package:baider_app/bloc/plants%20detalis/plant_details_cubit.dart';
import 'package:baider_app/view/widget/plant_details/plant_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// ✅ كارد مخصص للمفضلة - دائماً isAlreadyFavorite = true
class FavoritePlantCard extends StatelessWidget {
  final PlantsModel plant;
  final Locale locale;
  final VoidCallback onRemoved; // ← بينادى بعد ما يحذف (عشان refresh)

  const FavoritePlantCard({
    Key? key,
    required this.plant,
    required this.locale,
    required this.onRemoved,
  }) : super(key: key);

  Future<void> _showDetails(BuildContext context) async {
    final userId = (await getIt<TokenStorage>().readUserId()) ?? 0;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => BlocProvider(
        create: (_) => PlantDetailsCubit(
          getIt<FavoriteData>(),
          plant,
          userId,
          isAlreadyFavorite: true, // ← ✅ دائماً true من المفضلة
        )..loadDetails(),
        child: const PlantDetailsSheet(),
      ),
    );

    // ✅ بعد ما يقفل الـ sheet، نادي onRemoved (refresh)
    onRemoved();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetails(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // صورة النبتة
            SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: Image.network(
                plant.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.primarycolor,
                    child: const Center(
                      child: Icon(Icons.grass, color: Colors.white, size: 40),
                    ),
                  );
                },
              ),
            ),
            // تدرج أسود بالأسفل
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                ),
              ),
            ),
            // اسم النبتة بالأسفل
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  // ✅ قلب ممتلئ (لأنه بالمفضلة)
                  const Icon(Icons.favorite, color: Colors.red, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      plant.getLocalizedName(locale),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 