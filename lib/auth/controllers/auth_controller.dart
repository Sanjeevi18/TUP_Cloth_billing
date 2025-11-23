import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService.instance;

  // Observable states
  final RxBool _isLoading = false.obs;
  final RxBool _isPasswordVisible = false.obs;
  final RxBool _isConfirmPasswordVisible = false.obs;
  final RxString _errorMessage = ''.obs;

  // Form controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  // Form keys
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> resetPasswordFormKey = GlobalKey<FormState>();

  // Getters
  bool get isLoading => _isLoading.value;
  bool get isPasswordVisible => _isPasswordVisible.value;
  bool get isConfirmPasswordVisible => _isConfirmPasswordVisible.value;
  String get errorMessage => _errorMessage.value;
  User? get currentUser => _authService.currentUser;
  bool get isLoggedIn => _authService.isLoggedIn;

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    _isPasswordVisible.value = !_isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    _isConfirmPasswordVisible.value = !_isConfirmPasswordVisible.value;
  }

  // Clear error message
  void clearError() {
    _errorMessage.value = '';
  }

  // Clear all form fields
  void clearForms() {
    nameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    phoneController.clear();
    _errorMessage.value = '';
    _isPasswordVisible.value = false;
    _isConfirmPasswordVisible.value = false;
  }

  // Login method
  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;

    _isLoading.value = true;
    _errorMessage.value = '';

    try {
      final credentials = AuthCredentials(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final error = await _authService.signInWithEmailAndPassword(credentials);

      if (error != null) {
        _errorMessage.value = error;
        Get.snackbar(
          'Login Failed',
          error,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Welcome Back!',
          'Successfully logged in',
          backgroundColor: const Color(0xFF7ADAA5),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        clearForms();
      }
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred';
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // Register method
  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;

    _isLoading.value = true;
    _errorMessage.value = '';

    try {
      final registerData = RegisterData(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        confirmPassword: confirmPasswordController.text,
        phone: phoneController.text.trim().isEmpty
            ? null
            : phoneController.text.trim(),
      );

      final validationError = registerData.validationError;
      if (validationError != null) {
        _errorMessage.value = validationError;
        Get.snackbar(
          'Validation Error',
          validationError,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      final error = await _authService.registerWithEmailAndPassword(
        registerData,
      );

      if (error != null) {
        _errorMessage.value = error;
        Get.snackbar(
          'Registration Failed',
          error,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Welcome!',
          'Account created successfully',
          backgroundColor: const Color(0xFF7ADAA5),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        clearForms();
      }
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred';
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // Reset password method
  Future<void> resetPassword() async {
    if (!resetPasswordFormKey.currentState!.validate()) return;

    _isLoading.value = true;
    _errorMessage.value = '';

    try {
      final error = await _authService.resetPassword(
        emailController.text.trim(),
      );

      if (error != null) {
        _errorMessage.value = error;
        Get.snackbar(
          'Reset Failed',
          error,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Reset Email Sent',
          'Please check your email for password reset instructions',
          backgroundColor: const Color(0xFF7ADAA5),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        Get.back(); // Close reset password dialog
      }
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred';
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // Logout method
  Future<void> logout() async {
    try {
      await _authService.signOut();
      clearForms();
      Get.snackbar(
        'Logged Out',
        'You have been successfully logged out',
        backgroundColor: const Color(0xFF239BA7),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to logout',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  // Form validators
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value != null && value.isNotEmpty) {
      if (value.length < 10) {
        return 'Phone number must be at least 10 digits';
      }
      if (!GetUtils.isPhoneNumber(value)) {
        return 'Please enter a valid phone number';
      }
    }
    return null;
  }
}
