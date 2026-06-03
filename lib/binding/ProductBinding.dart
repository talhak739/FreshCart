import 'package:get/get.dart';
import 'package:mart/data/repos/ProductRepo.dart';
import 'package:mart/data/repos/CartRepo.dart';
import 'package:mart/data/repos/OrderRepo.dart';
import 'package:mart/ui/Auth/CartVM.dart';
import 'package:mart/ui/Auth/ProductVM.dart';


class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProductRepo());
    Get.lazyPut(() => CartRepo());
    Get.lazyPut(() => OrderRepo());
    Get.lazyPut(() => ProductVM());
    Get.lazyPut(() => CartVM());
  }
}