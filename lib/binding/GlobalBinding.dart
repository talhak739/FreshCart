import 'package:get/get.dart';
import 'package:mart/data/repos/AuthRepo.dart';
import 'package:mart/data/repos/ProductRepo.dart';
import 'package:mart/data/repos/CartRepo.dart';
import 'package:mart/data/repos/OrderRepo.dart';
import 'package:mart/ui/Auth/LoginVM.dart';
import 'package:mart/ui/Auth/ProductVM.dart';
import 'package:mart/ui/Auth/CartVM.dart';

class GlobalBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthRepo(), permanent: true);
    Get.put(ProductRepo(), permanent: true);
    Get.put(CartRepo(), permanent: true);
    Get.put(OrderRepo(), permanent: true);

    Get.put(LoginVM(), permanent: true);
    Get.put(ProductVM(), permanent: true);
    Get.put(CartVM(), permanent: true);
  }
}