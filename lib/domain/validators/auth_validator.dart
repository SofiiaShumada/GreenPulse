class AuthValidator {
  const AuthValidator._();

  static String? validateName(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return "Введіть ім'я користувача";
    }
    if (trimmed.length < 2) {
      return "Ім'я має містити мінімум 2 символи";
    }
    if (RegExp(r'\d').hasMatch(trimmed)) {
      return "Ім'я не повинно містити цифр";
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Введіть електронну пошту';
    }
    final RegExp emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Некоректний формат email (має містити @ та домен)';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final String password = value ?? '';
    if (password.isEmpty) {
      return 'Введіть пароль';
    }
    if (password.length < 8) {
      return 'Пароль має містити мінімум 8 символів';
    }
    return null;
  }
}
