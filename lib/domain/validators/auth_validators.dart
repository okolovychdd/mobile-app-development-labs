/// Правила валідації форм авторизації (domain-рівень, без UI).
abstract final class AuthValidators {
  static String? name(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) {
      return 'Вкажіть ім’я';
    }
    if (v.length < 2) {
      return 'Ім’я закоротке';
    }
    if (RegExp(r'\d').hasMatch(v)) {
      return 'Ім’я не повинно містити цифр';
    }
    return null;
  }

  static String? email(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) {
      return 'Вкажіть email';
    }
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v)) {
      return 'Email має містити @ та домен';
    }
    return null;
  }

  static String? password(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) {
      return 'Вкажіть пароль';
    }
    if (v.length < 8) {
      return 'Пароль — мінімум 8 символів';
    }
    return null;
  }

  static String? confirm(String? value, String password) {
    if ((value ?? '') != password) {
      return 'Паролі не збігаються';
    }
    return null;
  }
}
