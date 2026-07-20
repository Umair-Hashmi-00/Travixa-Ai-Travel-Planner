import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/home_provider.dart';

class DestinationCard extends StatelessWidget {
  const DestinationCard({super.key, required this.destination, required this.onTap});

  final PopularDestination destination;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 160,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: 'https://picsum.photos/seed/${destination.imageSeed}/320/440',
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: AppColors.cardTeal),
                errorWidget: (_, __, ___) => Container(color: AppColors.cardTeal),
              ),
              Container(decoration: const BoxDecoration(gradient: AppColors.glassOverlay)),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 14, color: AppColors.primaryGold),
                        const SizedBox(width: 4),
                        Text('${destination.rating}',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Text(destination.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                    Text(destination.country, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
