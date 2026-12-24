import 'package:collabo/app/di.dart';
import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/services/image_picker_service.dart';
import 'package:collabo/features/polls/viewmodels/create_poll_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeImagePickerService picker;
  late AppDependencies deps;
  late CreatePollViewModel vm;

  final now = DateTime(2026, 11, 30, 12);

  CreatePollViewModel build({String? pollId}) {
    return CreatePollViewModel(
      targetType: PollTargetType.group,
      targetId: 'g1',
      pollId: pollId,
      pollRepository: deps.pollRepository,
      mediaRepository: deps.mediaRepository,
      imagePicker: picker,
      clock: () => now,
    );
  }

  void fillValid(CreatePollViewModel vm) {
    vm.questionController.text = 'Best snack?';
    vm.options[0].controller.text = 'Chips';
    vm.options[1].controller.text = 'Cake';
  }

  setUp(() async {
    picker = FakeImagePickerService();
    deps = await buildSignedInDependencies(
      imagePicker: picker,
      clock: () => DateTime(2026, 11, 30, 12),
    );
    vm = build();
  });

  tearDown(() {
    vm.dispose();
    deps.dispose();
  });

  test('starts with two empty answers and a closing time a week away', () {
    expect(vm.options, hasLength(2));
    expect(vm.closesAt, now.add(const Duration(days: 7)));
    expect(vm.voteType, VoteType.free);
  });

  test('an empty form has errors, shown only after validating', () {
    expect(vm.errorFor(CreatePollField.question), isNull);
    expect(vm.validate(), isFalse);
    expect(vm.errorFor(CreatePollField.question), isNotNull);
    expect(vm.errorFor(CreatePollField.options), isNotNull);
  });

  test('a filled form is valid', () {
    fillValid(vm);
    expect(vm.validate(), isTrue);
    expect(vm.errors, isEmpty);
  });

  test('duplicate answers are an error', () {
    fillValid(vm);
    vm.options[1].controller.text = 'chips';
    expect(vm.errors[CreatePollField.options], contains('different'));
  });

  test('a closing time that is too soon is an error', () {
    fillValid(vm);
    vm.setClosesAt(now.add(const Duration(minutes: 1)));
    expect(vm.errors[CreatePollField.closing], isNotNull);
  });

  test('paid polls need a price in range', () {
    fillValid(vm);
    vm.setVoteType(VoteType.paid);
    expect(vm.errors[CreatePollField.price], isNotNull);

    vm.priceController.text = '10';
    expect(vm.errors[CreatePollField.price], isNotNull);

    vm.priceController.text = '100';
    expect(vm.errors[CreatePollField.price], isNull);
    expect(vm.pricePerVote, const Money(10000));
  });

  test('votes per person follow the poll type', () {
    vm.setVotesPerUser(4);
    expect(vm.votesPerUser, 1);

    vm.setAllowsMultiple(true);
    expect(vm.votesPerUser, 4);

    vm.setAllowsMultiple(false);
    vm.setVoteType(VoteType.paid);
    expect(vm.votesPerUser, 4);

    vm.setVotesPerUser(99);
    expect(vm.votesPerUser, CreatePollViewModel.maxVotesPerUser);
  });

  test('answers can be added up to six and removed down to two', () {
    for (var i = 0; i < 4; i++) {
      expect(vm.addOption(), isTrue);
    }
    expect(vm.options, hasLength(6));
    expect(vm.addOption(), isFalse);

    for (var i = 0; i < 6; i++) {
      vm.removeOption(0);
    }
    expect(vm.options, hasLength(2));
  });

  test('publishing creates the poll and uploads picked pictures', () async {
    fillValid(vm);
    picker.result = const MediaFile(localPath: '/tmp/a.jpg', name: 'a.jpg');
    await vm.pickMainImage(ImagePickSource.gallery);
    await vm.pickOptionImage(0, ImagePickSource.gallery);
    expect(vm.mainImage!.isLocalOnly, isTrue);

    final poll = await vm.publish();

    expect(poll, isNotNull);
    expect(poll!.question, 'Best snack?');
    expect(poll.mainImage!.url, isNotNull);
    expect(poll.options.first.image!.url, isNotNull);
    expect(poll.options.last.image, isNull);
    expect(vm.isSubmitting, isFalse);
  });

  test('a picker problem becomes a message', () async {
    picker.error = const ImagePickException(ImagePickProblem.unsupportedFile);
    await vm.pickMainImage(ImagePickSource.gallery);

    expect(vm.mainImage, isNull);
    expect(vm.imageMessage, contains('not supported'));
  });

  test('a server refusal becomes an error message', () async {
    fillValid(vm);
    vm.setClosesAt(DateTime(2026, 11, 1));

    expect(await vm.publish(), isNull);
    expect(vm.errorMessage, contains('future'));
  });

  test('editing loads the poll, then saves changes', () async {
    fillValid(vm);
    final created = (await vm.publish())!;

    final editor = build(pollId: created.id);
    expect(editor.isLoading, isTrue);
    await editor.loadForEdit();

    expect(editor.isLoading, isFalse);
    expect(editor.questionController.text, 'Best snack?');
    expect(editor.options.map((o) => o.text), <String>['Chips', 'Cake']);

    editor.questionController.text = 'Best drink?';
    final updated = await editor.publish();
    expect(updated!.question, 'Best drink?');
    expect(updated.id, created.id);
    editor.dispose();
  });

  test('a poll that cannot be edited shows a message', () async {
    final editor = build(pollId: 'p1');
    await editor.loadForEdit();

    expect(editor.loadError, isNotNull);
    editor.dispose();
  });
}
