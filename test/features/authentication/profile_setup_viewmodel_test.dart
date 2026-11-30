import 'package:collabo/app/di.dart';
import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/repositories/mock/mock_media_repository.dart';
import 'package:collabo/data/services/image_picker_service.dart';
import 'package:collabo/features/authentication/viewmodels/profile_setup_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeImagePickerService picker;
  late ProfileSetupViewModel vm;
  late AppDependencies deps;

  setUp(() async {
    picker = FakeImagePickerService();
    deps = buildTestDependencies(imagePicker: picker);
    await deps.authRepository.requestOtp(phoneNumber: '+2348012345678', isSignUp: true);
    await deps.authRepository.verifyOtp(phoneNumber: '+2348012345678', code: '123456');
    await deps.authRepository.setUsername('simon_o');
    vm = ProfileSetupViewModel(
      userRepository: deps.userRepository,
      mediaRepository: MockMediaRepository(latency: Duration.zero),
      imagePicker: picker,
    );
  });

  tearDown(() {
    vm.dispose();
    deps.dispose();
  });

  test('picking a photo keeps it as a local preview', () async {
    picker.result = const MediaFile(localPath: '/tmp/a.jpg', name: 'a.jpg');
    await vm.pickPhoto(ImagePickSource.gallery);

    expect(vm.photo!.localPath, '/tmp/a.jpg');
    expect(vm.photo!.url, isNull);
  });

  test('cancelling the picker keeps the current photo', () async {
    picker.result = const MediaFile(localPath: '/tmp/a.jpg', name: 'a.jpg');
    await vm.pickPhoto(ImagePickSource.gallery);
    picker.result = null;
    await vm.pickPhoto(ImagePickSource.gallery);

    expect(vm.photo, isNotNull);
    expect(vm.photoMessage, isNull);
  });

  test('a picker problem becomes a message', () async {
    picker.error = const ImagePickException(ImagePickProblem.permissionDenied);
    await vm.pickPhoto(ImagePickSource.camera);

    expect(vm.photo, isNull);
    expect(vm.photoMessage, contains('permission'));
  });

  test('removePhoto clears the photo', () async {
    picker.result = const MediaFile(localPath: '/tmp/a.jpg', name: 'a.jpg');
    await vm.pickPhoto(ImagePickSource.gallery);
    vm.removePhoto();

    expect(vm.photo, isNull);
  });

  test('at most five interests can be picked', () {
    for (final interest in <String>['A', 'B', 'C', 'D', 'E']) {
      expect(vm.toggleInterest(interest, selected: true), isTrue);
    }
    expect(vm.toggleInterest('F', selected: true), isFalse);
    expect(vm.interests, hasLength(5));

    vm.toggleInterest('A', selected: false);
    expect(vm.toggleInterest('F', selected: true), isTrue);
  });

  test('submit uploads the photo and saves the profile', () async {
    picker.result = const MediaFile(localPath: '/tmp/a.jpg', name: 'a.jpg');
    await vm.pickPhoto(ImagePickSource.gallery);
    vm.toggleInterest('Music', selected: true);

    final user = await vm.submit(displayName: '  Simon  ', bio: '  Hello  ');

    expect(user, isNotNull);
    expect(user!.displayName, 'Simon');
    expect(user.bio, 'Hello');
    expect(user.interests, <String>['Music']);
    expect(user.photo!.url, isNotNull);
    expect(vm.isSubmitting, isFalse);
  });

  test('an empty bio is saved as nothing', () async {
    final user = await vm.submit(displayName: 'Simon', bio: '   ');
    expect(user!.bio, isNull);
  });
}
