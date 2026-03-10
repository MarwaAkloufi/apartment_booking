import 'package:apartment_booking_application/models/section.dart';

abstract class HomeState{}
class HomeInitialState extends HomeState{}
class HomeLoadingState extends HomeState{}
class HomeSuccessState extends HomeState{

  List<Section> sections;
  HomeSuccessState({required this.sections});

}
class HomeErrorState extends HomeState{
  final String? message;
  HomeErrorState({this.message});



}