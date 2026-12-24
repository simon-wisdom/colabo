import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/models/poll_draft.dart';
import 'package:collabo/data/models/poll_option_draft.dart';
import 'package:collabo/data/models/poll_publish_preview.dart';
import 'package:collabo/data/repositories/interfaces/media_repository.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:collabo/data/services/image_picker_service.dart';
import 'package:flutter/widgets.dart';

enum CreatePollField { question, options, closing, price }

/// One answer being typed in the form.
class PollOptionDraftState {
  PollOptionDraftState({String text = '', this.image})
      : controller = TextEditingController(text: text),
        key = UniqueKey();

  final TextEditingController controller;
  final Key key;

  /// A picked image is a local preview until publishing uploads it.
  MediaFile? image;

  String get text => controller.text.trim();
}

/// The Create poll and Edit poll form. The rules shown here (limits, required
/// fields) only help the user. The server checks everything again.
class CreatePollViewModel extends ChangeNotifier {
  CreatePollViewModel({
    required this.targetType,
    required this.targetId,
    required PollRepository pollRepository,
    required MediaRepository mediaRepository,
    required ImagePickerService imagePicker,
    this.pollId,
    DateTime Function()? clock,
  })  : _polls = pollRepository,
        _media = mediaRepository,
        _imagePicker = imagePicker,
        _clock = clock ?? DateTime.now,
        _isLoading = pollId != null {
    _closesAt = _clock().add(const Duration(days: 7));
    _options = <PollOptionDraftState>[PollOptionDraftState(), PollOptionDraftState()];
    for (final option in _options) {
      option.controller.addListener(notifyListeners);
    }
    questionController.addListener(notifyListeners);
    priceController.addListener(notifyListeners);
  }

  static const int minOptions = 2;
  static const int maxOptions = 6;
  static const int maxQuestionLength = 140;
  static const int minPriceNaira = 50;
  static const int maxPriceNaira = 100000;
  static const int maxVotesPerUser = 10;

  final PollRepository _polls;
  final MediaRepository _media;
  final ImagePickerService _imagePicker;
  final DateTime Function() _clock;

  PollTargetType targetType;
  String targetId;
  final String? pollId;

  final TextEditingController questionController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  late List<PollOptionDraftState> _options;
  late DateTime _closesAt;
  MediaFile? _mainImage;
  bool _allowsMultiple = false;
  VoteType _voteType = VoteType.free;
  int _votesPerUser = 1;
  bool _showErrors = false;
  bool _isLoading;
  bool _isSubmitting = false;
  String? _loadError;
  String? _errorMessage;
  String? _imageMessage;

  bool get isEditing => pollId != null;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get loadError => _loadError;
  String? get errorMessage => _errorMessage;
  String? get imageMessage => _imageMessage;
  List<PollOptionDraftState> get options => List<PollOptionDraftState>.unmodifiable(_options);
  DateTime get closesAt => _closesAt;
  MediaFile? get mainImage => _mainImage;
  bool get allowsMultiple => _allowsMultiple;
  VoteType get voteType => _voteType;
  bool get showErrors => _showErrors;

  /// A free single-answer poll always allows one vote per person.
  int get votesPerUser {
    return (_voteType == VoteType.free && !_allowsMultiple) ? 1 : _votesPerUser;
  }

  /// The price typed by the creator, in whole naira, or null.
  int? get priceNaira => int.tryParse(priceController.text.trim().replaceAll(',', ''));

  Money? get pricePerVote {
    final naira = priceNaira;
    return naira == null ? null : Money(naira * 100);
  }

  Map<CreatePollField, String> get errors {
    final result = <CreatePollField, String>{};
    final question = questionController.text.trim();
    if (question.isEmpty) {
      result[CreatePollField.question] = 'Ask a question';
    } else if (question.length > maxQuestionLength) {
      result[CreatePollField.question] = 'Keep it under $maxQuestionLength characters';
    }
    final texts = _options.map((o) => o.text).where((t) => t.isNotEmpty).toList();
    if (texts.length < minOptions) {
      result[CreatePollField.options] = 'Add at least $minOptions options';
    } else if (texts.map((t) => t.toLowerCase()).toSet().length != texts.length) {
      result[CreatePollField.options] = 'Each option must be different';
    }
    if (!_closesAt.isAfter(_clock().add(const Duration(minutes: 5)))) {
      result[CreatePollField.closing] = 'Choose a closing time in the future';
    }
    if (_voteType == VoteType.paid) {
      final naira = priceNaira;
      if (naira == null) {
        result[CreatePollField.price] = 'Enter the price per vote';
      } else if (naira < minPriceNaira || naira > maxPriceNaira) {
        result[CreatePollField.price] = 'Price must be between ₦50 and ₦100,000';
      }
    }
    return result;
  }

  /// The error to show for [field], only after the user tried to publish.
  String? errorFor(CreatePollField field) => _showErrors ? errors[field] : null;

  /// Turns on the error messages. Returns true when the form is valid.
  bool validate() {
    _showErrors = true;
    notifyListeners();
    return errors.isEmpty;
  }

  void setAllowsMultiple(bool value) {
    _allowsMultiple = value;
    notifyListeners();
  }

  void setVoteType(VoteType value) {
    _voteType = value;
    notifyListeners();
  }

  void setClosesAt(DateTime value) {
    _closesAt = value;
    notifyListeners();
  }

  void setVotesPerUser(int value) {
    _votesPerUser = value.clamp(1, maxVotesPerUser);
    notifyListeners();
  }

  bool addOption() {
    if (_options.length >= maxOptions) return false;
    final option = PollOptionDraftState();
    option.controller.addListener(notifyListeners);
    _options.add(option);
    notifyListeners();
    return true;
  }

  void removeOption(int index) {
    if (_options.length <= minOptions) return;
    _options.removeAt(index).controller.dispose();
    notifyListeners();
  }

  Future<void> pickMainImage(ImagePickSource source) async {
    _imageMessage = null;
    try {
      final picked = await _imagePicker.pick(source);
      if (picked != null) _mainImage = picked;
    } on ImagePickException catch (error) {
      _imageMessage = error.message;
    }
    notifyListeners();
  }

  void removeMainImage() {
    _mainImage = null;
    notifyListeners();
  }

  Future<void> pickOptionImage(int index, ImagePickSource source) async {
    _imageMessage = null;
    try {
      final picked = await _imagePicker.pick(source);
      if (picked != null) _options[index].image = picked;
    } on ImagePickException catch (error) {
      _imageMessage = error.message;
    }
    notifyListeners();
  }

  void removeOptionImage(int index) {
    _options[index].image = null;
    notifyListeners();
  }

  /// Loads the poll into the form when editing.
  Future<void> loadForEdit() async {
    if (pollId == null) return;
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      final poll = await _polls.getPoll(pollId!);
      if (poll.canEdit) {
        _prefill(poll);
      } else {
        _loadError = 'This poll can no longer be edited.';
      }
    } on ApiException catch (error) {
      _loadError = error.userMessage;
    } on Object {
      _loadError = 'Something went wrong. Please try again.';
    }
    _isLoading = false;
    notifyListeners();
  }

  void _prefill(Poll poll) {
    targetType = poll.targetType;
    targetId = poll.targetId;
    questionController.text = poll.question;
    descriptionController.text = poll.description ?? '';
    _mainImage = poll.mainImage;
    for (final option in _options) {
      option.controller.dispose();
    }
    _options = poll.options.map((o) {
      final state = PollOptionDraftState(text: o.text, image: o.image);
      state.controller.addListener(notifyListeners);
      return state;
    }).toList();
    _allowsMultiple = poll.allowsMultiple;
    _closesAt = poll.closesAt.toLocal();
    _voteType = poll.voteType;
    priceController.text = poll.pricePerVote == null ? '' : '${poll.pricePerVote!.kobo ~/ 100}';
    _votesPerUser = poll.votesPerUser;
  }

  /// The fee summary the server returns for the typed price (paid polls).
  Future<PollPublishPreview?> loadPreview() async {
    final price = pricePerVote;
    if (_voteType != VoteType.paid || price == null) return null;
    _errorMessage = null;
    try {
      return await _polls.getPublishPreview(pricePerVote: price);
    } on ApiException catch (error) {
      _errorMessage = error.userMessage;
    } on Object {
      _errorMessage = 'Something went wrong. Please try again.';
    }
    notifyListeners();
    return null;
  }

  Future<MediaFile?> _uploadIfLocal(MediaFile? file) async {
    if (file == null) return null;
    return file.isLocalOnly ? _media.upload(file) : file;
  }

  /// Uploads the pictures, then creates or updates the poll. Returns the poll,
  /// or null when it failed (see [errorMessage]).
  Future<Poll?> publish() async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final main = await _uploadIfLocal(_mainImage);
      final optionDrafts = <PollOptionDraft>[];
      for (final option in _options) {
        if (option.text.isEmpty) continue;
        optionDrafts.add(PollOptionDraft(text: option.text, image: await _uploadIfLocal(option.image)));
      }
      final description = descriptionController.text.trim();
      final draft = PollDraft(
        targetType: targetType,
        targetId: targetId,
        question: questionController.text.trim(),
        description: description.isEmpty ? null : description,
        mainImage: main,
        options: optionDrafts,
        allowsMultiple: _allowsMultiple,
        closesAt: _closesAt,
        voteType: _voteType,
        pricePerVote: _voteType == VoteType.paid ? pricePerVote : null,
        votesPerUser: votesPerUser,
      );
      return isEditing
          ? await _polls.updatePoll(pollId!, draft)
          : await _polls.createPoll(draft);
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

  @override
  void dispose() {
    questionController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    for (final option in _options) {
      option.controller.dispose();
    }
    super.dispose();
  }
}
