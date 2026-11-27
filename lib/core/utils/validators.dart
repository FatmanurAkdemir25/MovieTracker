class Validators {
  Validators._();

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'E-posta adresi boş bırakılamaz.';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Geçerli bir e-posta adresi giriniz.';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Şifre boş bırakılamaz.';
    }
    if (value.length < 6) {
      return 'Şifre en az 6 karakter olmalıdır.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Şifre tekrarı boş bırakılamaz.';
    }
    if (value != originalPassword) {
      return 'Şifreler birbiriyle eşleşmiyor.';
    }
    return null;
  }

  static String? validateReview(String? value) {
    if (value == null || value.trim().length < 10) {
      return 'İncelemeniz en az 10 karakter olmalıdır.';
    }
    if (value.trim().length > 1000) {
      return 'İncelemeniz en fazla 1000 karakter olabilir.';
    }
    return null;
  }
}
