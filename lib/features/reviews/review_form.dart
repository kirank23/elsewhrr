import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/reviews/review_tags.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Values the review form collects.
class ReviewDraft {
  const ReviewDraft({required this.rating, required this.tags, required this.body, required this.photos, required this.showName});

  final int rating;
  final List<String> tags;
  final String body;
  final List<String> photos;
  final bool showName;
}

/// Stars, tags, text, photos and "show my name". Shared by write and edit.
class ReviewForm extends StatefulWidget {
  const ReviewForm({super.key, this.initial, required this.submitLabel, required this.onSubmit, this.allowPhotos = true});

  final ReviewDraft? initial;
  final String submitLabel;
  final Future<void> Function(ReviewDraft draft) onSubmit;
  final bool allowPhotos;

  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  late int _rating = widget.initial?.rating ?? 0;
  late final Set<String> _tags = <String>{...?widget.initial?.tags};
  late final _body = TextEditingController(text: widget.initial?.body ?? '');
  late final List<String> _photos = <String>[...?widget.initial?.photos];
  late bool _showName = widget.initial?.showName ?? true;
  bool _busy = false;

  static const List<String> _ratingWords = <String>['', 'Not good', 'Could be better', 'Okay', 'Really good', 'Loved it!'];

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    if (kIsWeb) {
      Toast.show(context, 'Photo upload works in the mobile app.');
      return;
    }
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
      if (f != null && mounted) setState(() => _photos.add(Uri.file(f.path).toString()));
    } on PlatformException {
      if (mounted) Toast.show(context, 'Allow photo access in Settings to add photos.', kind: ToastKind.error);
    }
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    await widget.onSubmit(ReviewDraft(rating: _rating, tags: _tags.toList(), body: _body.text.trim(), photos: _photos, showName: _showName));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text('How was it?', style: AppText.h3, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: RatingStars(rating: _rating.toDouble(), size: 44, onChanged: (v) => setState(() => _rating = v)),
        ),
        const SizedBox(height: AppSpacing.xs),
        AnimatedSwitcher(
          duration: AppDurations.tap,
          child: Text(_ratingWords[_rating], key: ValueKey<int>(_rating), style: AppText.bodyStrong, textAlign: TextAlign.center),
        ),
        const SizedBox(height: AppSpacing.xl),
        const Text('What stood out?', style: AppText.title),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final t in reviewTags)
              AppChip(label: t, selected: _tags.contains(t), onTap: () => setState(() => _tags.contains(t) ? _tags.remove(t) : _tags.add(t))),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        AppTextField(
          label: 'Tell others about it (optional)',
          controller: _body,
          hint: 'What did you love? Anything to know before going?',
          maxLines: 6,
          minLines: 3,
          maxLength: 2000,
        ),
        if (widget.allowPhotos) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          const Text('Photos', style: AppText.title),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 78,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                for (final (i, p) in _photos.indexed)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Stack(
                      children: <Widget>[
                        ExperienceImage(url: p, categoryId: '', alt: 'Your photo ${i + 1}', width: 78, height: 78, borderRadius: AppRadii.smR, cacheWidth: 250),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: AppIconButton(
                            icon: Icons.close_rounded,
                            label: 'Remove photo ${i + 1}',
                            filled: true,
                            onPressed: () => setState(() => _photos.removeAt(i)),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_photos.length < 5)
                  SizedBox(
                    width: 78,
                    height: 78,
                    child: DashedBox(
                      semanticLabel: 'Add photo',
                      onTap: _addPhoto,
                      radius: AppRadii.sm,
                      padding: EdgeInsets.zero,
                      child: const Center(child: AppIcon(Icons.add_a_photo_rounded)),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        ToggleRow(
          title: 'Show my name',
          subtitle: _showName ? 'Others see your first name and photo' : 'Shown as “A guest”',
          value: _showName,
          onChanged: (v) => setState(() => _showName = v),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(label: widget.submitLabel, loading: _busy, onPressed: _rating == 0 || _busy ? null : _submit),
        if (_rating == 0) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          const Text('Tap a star to rate', style: AppText.caption, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}
