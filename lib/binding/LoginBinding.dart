import 'package:get/get.dart';
import 'package:mart/data/repos/AuthRepo.dart';
import 'package:mart/ui/Auth/LoginVM.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthRepo());
    Get.put(LoginVM());
  }
}