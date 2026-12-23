class Applink {
  // ================== static  ===============
  static const String server = "http://10.66.146.32:8000/api";
  static const String imageserver = "http://10.66.146.32:8000/";
  // ================== Auth  ================= 
  static const String login = "$server/login";
  static const String signup = "$server/register";
  static const String forgetpassword = "$server/forgot-password";
  static const String logout = "$server/";
  static const String verifycode = "$server/verify-reset-code";
  static const String resetpassword = "$server/reset-password";
  // ================= Home ====================
  static const String homepage = "$server/categories";
  static const String imagestatic = "$imageserver/storage/categories";
  static const String imagestaticplants = "$imageserver/storage";
  static const String searchCategories = "$server/categories?search=Vegetables";
  static const String plants = "$server/plants";
  // ===== Favorites =========
  static const String favorites = "$server/my-plants";
  static const String favoritesAdd = "$server/my-plants/add";
  // static const String favoritesRemove = "$server/my-plants";
  // ====== Profile =============
  static const String profileBase = "$server/profile";
  static const String changePassword = "$server/profile";
  // ===== Reminders =====
  static const String reminders = "$server/reminders";
}


 // 192.168.1.8  <------ بيت غيث 