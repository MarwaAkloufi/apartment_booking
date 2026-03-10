import 'package:apartment_booking_application/models/apartment_model.dart';
import 'package:apartment_booking_application/pages/booking_process.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/chat_service.dart';
import '../services/user_service2.dart';
import '../widgets/buildSliderWithIndicator.dart';
import 'chat_page.dart';
class ApartmentDetailsPage extends StatelessWidget {
  static String id = 'ApartmentDetailsPage';
 final ApartmentModel apartmentModel;
  ApartmentDetailsPage({required this.apartmentModel});
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Apartment Details',style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[100],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 8,),
            Buildsliderwithindicator(apartmentModel:apartmentModel),
           SizedBox(height: 20,),

              Padding(padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // العنوان الرئيسي
                  Text(
                    apartmentModel.city,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // السعر
                  Row(
                    children: [
                      Icon(Icons.attach_money, color: Colors.green[700]),
                      SizedBox(width: 6),
                      Text(
                        "${apartmentModel.pricePerMonth} \$",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // عدد الغرف والمساحة
                  Row(
                    children: [
                      Icon(Icons.meeting_room, color: Colors.blueGrey),
                      SizedBox(width: 6),
                      Text("Rooms:${apartmentModel.numberOfRooms}"),

                      SizedBox(width: 20),

                      Icon(Icons.square_foot, color: Colors.blueGrey),
                      SizedBox(width: 6),
                      Text("area:${apartmentModel.area}m^2"),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // عدد الحمامات والحي
                    Row(children: [
                      Icon(Icons.bathtub, color: Colors.blueGrey),
                      SizedBox(width: 6),
                      Text("bathrooms: ${apartmentModel.bathrooms}"),
                      ]),
                      SizedBox(height: 16),
                     Row(
                       children: [
                      Icon(Icons.location_city, color: Colors.orange),
                      SizedBox(width: 6),
                      Text("neighborhood: ${apartmentModel.neighborhood}"),
                 ]),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Icon(Icons.person, color: Colors.indigo),
                      SizedBox(width: 6),
                      Text(
                        apartmentModel.ownerName,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      Spacer(),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final Uri phoneUri = Uri(
                            scheme: 'tel',
                            path: apartmentModel.ownerPhone,
                          );
                          if (await canLaunchUrl(phoneUri)) {
                            await launchUrl(phoneUri);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("لا يمكن فتح تطبيق الاتصال")),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: Icon(Icons.phone, color: Colors.white),
                        label: Text(
                          "Contact owner",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // الوصف
                  Text(
                    "Description",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      apartmentModel.description,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[800],
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // الميزات
                  Text(
                    "feature",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...apartmentModel.features.map((feature) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 18),
                        SizedBox(width: 6),
                        Text(feature),
                      ],
                    ),
                  )),

                  const SizedBox(height: 24),

                  // زر الحجز
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return
                              //  BlocProvider(create: (_) => SliderCubit(),
                                 BookingProcess(apartmentModel: apartmentModel,);

                            },
                          ),
                        );

                      },
                      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        padding: EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        'Booking an apartment',
        style: TextStyle(fontSize: 18,color: Colors.white),
    ),
                    ),),
    SizedBox(height: 12),

    SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
    onPressed: () async {
    print('💬 زر مراسلة المالك مضغوط');

    // 1. تحقق من رقم المالك
    if (apartmentModel.ownerPhone.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('رقم المالك غير متوفر')),
    );
    return;
    }

    // 2. جلب بيانات المستخدم الحالي
    final currentUser = await UserService2.getCurrentUser();
    final currentUserId = currentUser['id'];
    final currentUserName = currentUser['name'] ?? 'مستأجر';

    print('👤 ID المستخدم: $currentUserId');
    print('👤 اسم المستخدم: $currentUserName');

    // 3. نظفي رقم الهاتف للمالك
    final cleanPhone = apartmentModel.ownerPhone.replaceAll(RegExp(r'\D+'), '');
    final ownerId = 'owner_$cleanPhone';
    print('👑 ID المالك: $ownerId');

    // 4. أنشئي أو جيبي المحادثة عبر ChatService
    final chatId = await ChatService.getOrCreateChat(
    tenantId: currentUserId,
    ownerId: ownerId,
    apartmentId: apartmentModel.id.toString(),
    apartmentTitle: apartmentModel.type,
    );

    print('🔑 معرف المحادثة: $chatId');

    // 5. افتحي صفحة الدردشة
    Navigator.push(
    context,
    MaterialPageRoute(
    builder: (context) => ChatPage(
    chatId: chatId,
    currentUserId: currentUserId,
    ownerId: ownerId,
    ownerName: apartmentModel.ownerName ?? 'مالك الشقة',
    apartmentId: apartmentModel.id.toString(),
    apartmentTitle: apartmentModel.type,
    currentUserName: currentUserName,
    ),
    ),
    );
    },
    style: ElevatedButton.styleFrom(
    backgroundColor: Colors.grey[600],
    padding: EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
    ),
    ),
    icon: Icon(Icons.message, color: Colors.white, size: 20),
    label: Text(
    'Chat Owner',
    style: TextStyle(fontSize: 18, color: Colors.white),
    ),
    ),
    ),








    ],
    ),
    )




          ],
        ),
      ),
    );
  }

  String _generateChatId(String user1, String user2, String apartmentId) {
    List<String> ids = [user1, user2]..sort();
    return 'chat_${ids[0]}_${ids[1]}_${apartmentId}_${DateTime.now().millisecondsSinceEpoch}';
  }




}