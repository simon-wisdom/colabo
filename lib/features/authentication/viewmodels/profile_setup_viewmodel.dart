import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/data/models/user.dart';
import 'package:collabo/data/repositories/interfaces/media_repository.dart';
import 'package:collabo/data/repositories/interfaces/user_repository.dart';
import 'package:collabo/data/services/image_picker_service.dart';
import 'package:flutter/foundation.dart';

/// State for the Profile setup screen: the picked photo, interests and saving.
class ProfileSetupViewModel extends ChangeNotifier {
  ProfileSetupViewModel({
    required UserRepository userRepository,
    required MediaRepository mediaRepository,
    required ImagePickerService imagePicker,
  })  : _userRepository = userRepository,
        _mediaRepository = mediaRepository,
        _imagePicker = imagePicker;

  static const int maxInterests = 5;

  final UserRepository _userRepository;
  final MediaRepository _mediaRepository;
  final ImagePickerService _imagePicker;

  MediaFile? _photo;
  final Set<String> _interests = <String>{};
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _photoMessage;

  /// The picked picture. It is only a local preview until saving uploads it.
  MediaFile? get photo => _photo;
  Set<String> get interests => Set<String>.unmodifiable(_interests);
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  /// A problem with picking a picture (permission, file type), or null.
  String? get photoMessage => _photoMessage;

  Future<void> pickPhoto(ImagePickSource source) async {
    _photoMessage = null;
    try {
      final picked = await _imagePicker.pick(source);
      if (picked != null) _photo = picked;
    } on ImagePickException catch (error) {
      _photoMessage = error.message;
    }
    notifyListeners();
  }

  void removePhoto() {
    _photo = null;
    _photoMessage = null;
    notifyListeners();
  }

  /// Returns false when the limit of [maxInterests] is reached.
  bool toggleInterest(String interest, {required bool selected}) {
    if (selected) {
      if (_interests.length >= maxInterests && !_interests.contains(interest)) {
        return false;
      }
      _interests.add(interest);
    } else {
      _interests.remove(interest);
    }
    notifyListeners();
    return true;
  }

  /// Uploads the photo (if any) and saves the profile. Returns the saved user,
  /// or null when it failed (see [errorMessage]).
  Future<User?> submit({required String displayName, String? bio}) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      MediaFile? uploaded;
      if (_photo != null) {
        uploaded = await _mediaRepository.upload(_photo!);
      }
      final trimmedBio = bio?.trim();
      return await _userRepository.updateMyProfile(
        displayName: displayName.trim(),
        bio: (trimmedBio == null || trimmedBio.isEmpty) ? null : trimmedBio,
        interests: _interests.toList(),
        photo: uploaded,
      );
    } on ApiException catch (error) {
      _errorMessage = error.userMessage;
      return null;
    } on Object {
      _errorMessage = 'Something went wrong. Please try again.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
