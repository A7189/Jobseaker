import 'package:flutter/material.dart';
import 'package:ukk_jobsueeker/models/Profile/SocietyProfileModels.dart';
import 'package:ukk_jobsueeker/services/home/AuthServices.dart';

class ProfileController with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserProfileModel? _userProfile;
  UserProfileModel? get userProfile => _userProfile;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  ProfileController() {
    // Langsung ambil data profil saat controller dibuat
    fetchUserProfile();
  }

  Future<void> fetchUserProfile() async {
    _isLoading = true;
    _errorMessage = '';
     // Hindari notify jika sudah ada data, agar tidak flicker saat refresh
    if (_userProfile == null) {
        notifyListeners();
    }


    try {
      _userProfile = await _authService.getUserProfile();
      if (_userProfile == null) {
        _errorMessage = "Failed to fetch profile data.";
      }
       print('ProfileController: Profile data fetched successfully.');
    } catch (e) {
      _errorMessage = "Error fetching profile: $e";
      _userProfile = null; // Reset jika error
      print('ProfileController: Error - $_errorMessage');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Nanti tambahkan fungsi untuk update profile
  // Future<bool> updateProfile(UserProfileModel updatedData) async {
  //   _isLoading = true;
  //   _errorMessage = '';
  //   notifyListeners();
  //   bool success = false;
  //   try {
  //      success = await _authService.updateUserProfile(updatedData);
  //      if (success) {
  //         // Jika berhasil update di backend, update juga state lokal
  //         _userProfile = updatedData;
  //      } else {
  //        _errorMessage = "Failed to update profile.";
  //      }
  //   } catch (e) {
  //      _errorMessage = "Error updating profile: $e";
  //   } finally {
  //      _isLoading = false;
  //      notifyListeners();
  //   }
  //   return success;
  // }

}
