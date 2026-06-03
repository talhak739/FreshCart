import 'package:get/get.dart';
import 'package:mart/data/repos/AdminRepo.dart';
import 'package:mart/data/repos/ProductRepo.dart';
import 'package:mart/data/repos/OrderRepo.dart';
import 'package:mart/ui/Auth/AdminVM.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AdminRepo());
    Get.lazyPut(() => ProductRepo());
    Get.lazyPut(() => OrderRepo());
    Get.lazyPut(() => AdminVM());
  }
}