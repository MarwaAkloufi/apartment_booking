import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/models/apartment_model.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../cubits/sliderCubit.dart';

class Buildsliderwithindicator extends StatelessWidget {
  ApartmentModel apartmentModel;
  Buildsliderwithindicator({super.key, required this.apartmentModel});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SliderCubit, int>(
      builder: (context, activeIndex) {
        List<String> allImages = [];
        String mainImage = apartmentModel.apartment_image;
        if (!mainImage.startsWith('http')) {
          mainImage = '$baseUrlSrorage/apartment_images/$mainImage';
        }
        allImages.add(mainImage);

        for (var image in apartmentModel.details_image) {
          String fullImage = image;
          if (!image.startsWith('http')) {
            fullImage = '$baseUrlSrorage/details_images/$image';
          }
          allImages.add(fullImage);
        }

        print('🖼️ عدد الصور الكلي: ${allImages.length}');
        print('🖼️ الصور: $allImages');

        return Column(
          children: [
            CarouselSlider.builder(
              itemCount: allImages.length,
              itemBuilder: (context, index, realIndex) {
                final path = allImages[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    // ◀️◀️◀️ غيري Image.asset إلى Image.network
                    path,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: Center(child: Icon(Icons.image, size: 50, color: Colors.grey[600])),
                      );
                    },
                  ),
                );
              },
              options: CarouselOptions(
                height: 250,
                enlargeCenterPage: true,
                viewportFraction: 0.9,
                enableInfiniteScroll: false,
                autoPlay: false,
                onPageChanged: (index, reason) {
                  context.read<SliderCubit>().changeIndex(index);
                },
              ),
            ),
            const SizedBox(height: 12),
            AnimatedSmoothIndicator(
              activeIndex: activeIndex,
              count: allImages.length,
              effect: WormEffect(
                dotHeight: 12,
                dotWidth: 12,
                activeDotColor: Colors.blue,
                dotColor: Colors.grey,
              ),
            ),
          ],
        );
      },
    );
  }
}
