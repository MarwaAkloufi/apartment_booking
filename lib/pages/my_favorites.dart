
import 'package:apartment_booking_application/widgets/custom_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../widgets/custom_card.dart' as cardFile;


class FavoritesPage extends StatefulWidget {
  static String id='FavoritesPage';

  @override
  _FavoritesPageState createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Favorites',style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold),),
        backgroundColor: Colors.green[700],
        centerTitle: true,
      ),
      body: cardFile.favoriteApartments.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 80,
              color: Colors.grey[400],
            ),
            SizedBox(height: 20),
            Text(
              'There are no apartments in my favorite',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: () async {
          setState(() {}); // لتحديث الصفحة
        },
        child: ListView.builder(
          padding: EdgeInsets.all(10),
          itemCount: cardFile.favoriteApartments.length,
          itemBuilder: (context, index) {
            final apartment = cardFile.favoriteApartments[index];
            return CustomCard(apartmentModel: apartment);
          },
        ),
      ),
    );
  }
}