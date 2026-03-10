import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/models/apartment_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/sliderCubit.dart';
import '../pages/detiles_apartment.dart';

class CardSearch extends StatelessWidget {
  CardSearch({super.key, required this.apartmentModel});
  ApartmentModel apartmentModel;

  @override
  Widget build(BuildContext context) {
    String imageUrl = apartmentModel.apartment_image;
    if (!imageUrl.startsWith('http')) {
      imageUrl = '$baseUrlSrorage/apartment_images/$imageUrl';
    }
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return BlocProvider(
                create: (_) => SliderCubit(),
                child: ApartmentDetailsPage(apartmentModel: apartmentModel),
              );
            },
          ),
        );
      },
      child: Card(
        elevation: 7,
        margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          height: 180,
          width: 390,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                child: Image.network(
                  imageUrl, // ◀️◀️◀️ استخدمي URL الكامل
                  height: 180,
                  width: 160,
                  fit: BoxFit.cover,
                ),
              ),

              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        apartmentModel.city,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 12),
                      Text(
                        "price: ${apartmentModel.pricePerMonth} \$",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.green[300],
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        apartmentModel.neighborhood,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),

                      SizedBox(height: 12),
                      Text(
                        "area: ${apartmentModel.area}m^2 ",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),

                      Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'rooms: ${apartmentModel.numberOfRooms.toString()}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 8),

                          Text(
                            'bathrooms: ${apartmentModel.bathrooms.toString()}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                    ],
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
