import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/models/apartment_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/sliderCubit.dart';
import '../pages/detiles_apartment.dart';

List<ApartmentModel> favoriteApartments = [];

class CustomCard extends StatefulWidget {
  final ApartmentModel apartmentModel;
  const CustomCard({super.key, required this.apartmentModel});

  @override
  _CustomCardState createState() => _CustomCardState();
}

class _CustomCardState extends State<CustomCard> {
  // متغير لتخزين إذا كانت الشقة مفضلة أم لا
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    // عند فتح الكارد، نتحقق إذا الشقة موجودة في المفضلة
    _isFavorite = favoriteApartments.contains(widget.apartmentModel);
  }

  @override
  Widget build(BuildContext context) {
    String imageUrl = widget.apartmentModel.apartment_image;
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
                child: ApartmentDetailsPage(apartmentModel: widget.apartmentModel),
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
          height: 160,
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
                  imageUrl,
                  height: 160,
                  width: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 140,
                      height: 160,
                      color: Colors.grey[300],
                      child: Icon(Icons.home, size: 50, color: Colors.grey[600]),
                    );
                  },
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
                        widget.apartmentModel.city,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 20),
                      Text(
                          widget.apartmentModel.description.length > 35
                              ? widget.apartmentModel.description.substring(0, 35)
                              : widget.apartmentModel.description,

                       // widget.apartmentModel.description.substring(0, 35),
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                      Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${widget.apartmentModel.pricePerMonth} \$",
                            style: TextStyle(color: Colors.green[700]),
                          ),
                          IconButton(
                            onPressed: () {
                              // هنا نجري كل العمليات المطلوبة
                              setState(() {
                                if (_isFavorite) {
                                  // إذا كانت مفضلة، نزيلها
                                  favoriteApartments.remove(widget.apartmentModel);
                                  _isFavorite = false;
                                  // عرض رسالة
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('تمت إزالة الشقة من المفضلة'),
                                      backgroundColor: Colors.grey,
                                    ),
                                  );
                                } else {
                                  // إذا ما كانت مفضلة، نضيفها
                                  favoriteApartments.add(widget.apartmentModel);
                                  _isFavorite = true;
                                  // عرض رسالة النجاح
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('تمت إضافة الشقة للمفضلة!'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              });
                            },
                            icon: Icon(
                              _isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: Colors.red,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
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
