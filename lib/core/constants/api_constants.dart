class ApiConstants {
  // للتشغيل على محاكي الأندرويد نستخدم 10.0.2.2 أو عنوان الـ IP المحلي للسيرفر
  static const String baseUrl = 'http://10.0.2.2:5176';
  static const String signalRBaseUrl = 'http://10.0.2.2:5176/hubs/order-tracking';

  // Auth Endpoints
  static const String login = '/api/v1/Auth/login';
  static const String registerCustomer = '/api/v1/Auth/register-customer';

  // Customer Marketplace Endpoints
  static const String restaurants = '/api/v1/customer/Marketplace/restaurants';
  static String restaurantMenu(String slug) => '/api/v1/customer/Marketplace/restaurants/$slug/menu';
  static String qrTableMenu(String token) => '/api/v1/customer/Marketplace/qr/$token';

  // Customer Orders Endpoints
  static const String checkout = '/api/v1/customer/CustomerOrders/checkout';
  static String orderStatus(String orderId) => '/api/v1/customer/CustomerOrders/$orderId/track';
  static const String myOrders = '/api/v1/customer/CustomerOrders/my-orders';
  static const String customerProfile = '/api/v1/customer/CustomerOrders/profile';
}
