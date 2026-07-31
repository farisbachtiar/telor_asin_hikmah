// ignore_for_file: constant_identifier_names
part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const HOME = _Paths.HOME;
  static const LOGIN = _Paths.LOGIN;
  static const REGISTER = _Paths.REGISTER;
  static const DETAIL = _Paths.DETAIL;
  static const CHECKOUT = _Paths.CHECKOUT;
  static const ADMIN_PRODUCT = _Paths.ADMIN_PRODUCT;
  static const ADD_PRODUCT = _Paths.ADD_PRODUCT;
  static const HISTORY = _Paths.HISTORY;
  static const EDIT_PROFILE = _Paths.EDIT_PROFILE;
  static const ADDRESS = _Paths.ADDRESS;
  static const ADD_ADDRESS = _Paths.ADD_ADDRESS;
  static const ONBOARDING = _Paths.ONBOARDING;
  static const EDIT_PRODUCT = _Paths.EDIT_PRODUCT;
}

abstract class _Paths {
  _Paths._();
  static const HOME = '/home';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const DETAIL = '/detail';
  static const CHECKOUT = '/checkout';
  static const ADMIN_PRODUCT = '/admin-product';
  static const ADD_PRODUCT = '/add-product';
  static const HISTORY = '/history';
  static const EDIT_PROFILE = '/edit-profile';
  static const ADDRESS = '/address';
  static const ADD_ADDRESS = '/add-address';
  static const ONBOARDING = '/onboarding';
  static const EDIT_PRODUCT = '/edit-product';
}
