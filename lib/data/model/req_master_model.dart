import 'package:get/get.dart';

class ReqMasterModel {
  String path;
  String name;
  String value;
  RxBool isSelected;

  ReqMasterModel({this.path = '', this.name = '', this.value = '', bool isSelected = false})
    : isSelected = isSelected.obs;
}
