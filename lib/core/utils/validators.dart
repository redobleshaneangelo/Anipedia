class Validators {
  static String? requiredField(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final required = requiredField(value, fieldName: 'Email');
    if (required != null) {
      return required;
    }

    final emailRegex = RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  static String? password(String? value) {
    final required = requiredField(value, fieldName: 'Password');
    if (required != null) {
      return required;
    }

    if (value!.trim().length < 6) {
      return 'Password must be at least 6 characters.';
    }

    return null;
  }

  static String? positiveInt(String? value, {String fieldName = 'Value'}) {
    final required = requiredField(value, fieldName: fieldName);
    if (required != null) {
      return required;
    }

    final parsed = int.tryParse(value!.trim());
    if (parsed == null || parsed <= 0) {
      return '$fieldName must be greater than zero.';
    }

    return null;
  }

  static String? rating(int value) {
    if (value < 1 || value > 10) {
      return 'Rating must be between 1 and 10.';
    }
    return null;
  }
}
