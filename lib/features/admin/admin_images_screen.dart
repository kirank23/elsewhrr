import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import 'admin_page.dart';

/// Pictures the team supplies for the app: up to three on each row's "See all"
/// card on Home.
class AdminImagesScreen extends ConsumerWidget {
  const AdminImagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = ref.watch(seeAllImagesProvider);
    return AdminPage(
      title: 'App images',
      subtitle: 'The “See all” cards on Home',
      body: AsyncView<Map<SeeAllRow, List<String>>>(
        value: images,
        onRetry: () => ref.invalidate(seeAllImagesProvider),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        builder: (context, all) => AdminBody(
          children: <Widget>[
            const InfoNote('Add up to ${SeeAllRow.maxImages} square pictures to a row. A row with none uses its listings’ photos.'),
            const SizedBox(height: AppSpacing.lg),
            for (final row in SeeAllRow.values)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _RowImages(row: row, urls: all[row] ?? const <String>[]),
              ),
          ],
        ),
      ),
    );
  }
}

class _RowImages extends ConsumerStatefulWidget {
  const _RowImages({required this.row, required this.urls});

  final SeeAllRow row;
  final List<String> urls;

  @override
  ConsumerState<_RowImages> createState() => _RowImagesState();
}

class _RowImagesState extends ConsumerState<_RowImages> {
  /// The card shows them small, so there's no need to keep more.
  static const double _maxSide = 600;

  bool _busy = false;

  Future<void> _save(List<String> urls, String done) async {
    setState(() => _busy = true);
    await adminAction(context, () => ref.read(adminRepositoryProvider).setSeeAllImages(widget.row, urls), done);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _upload() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: _maxSide, maxHeight: _maxSide, imageQuality: 80);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final type = _imageType(bytes);
      if (type == null) return Toast.show(context, 'Choose a JPG, PNG or WebP picture.', kind: ToastKind.error);
      if (bytes.length > 1024 * 1024) return Toast.show(context, 'That picture is over 1 MB. Choose a smaller one.', kind: ToastKind.error);
      // Kept with the setting itself, so it works on the web panel as well.
      await _save(<String>[...widget.urls, 'data:$type;base64,${base64Encode(bytes)}'], 'Picture added');
    } on PlatformException {
      if (mounted) Toast.show(context, 'Allow photo access in Settings to add pictures.', kind: ToastKind.error);
    }
  }

  static String? _imageType(Uint8List b) {
    bool at(int i, String s) => b.length > i + s.length && String.fromCharCodes(b.sublist(i, i + s.length)) == s;
    if (b.length > 3 && b[0] == 0xFF && b[1] == 0xD8) return 'image/jpeg';
    if (at(1, 'PNG')) return 'image/png';
    if (at(0, 'RIFF') && at(8, 'WEBP')) return 'image/webp';
    return null;
  }

  Future<void> _link() async {
    final url = await BottomSheetX.show<String>(context, title: 'Add by link', builder: (_) => const _LinkSheet());
    if (url != null && mounted) await _save(<String>[...widget.urls, url], 'Picture added');
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    final room = urls.length < SeeAllRow.maxImages && !_busy;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(widget.row.label, style: AppText.title),
          Text(urls.isEmpty ? 'Using listing photos' : '${urls.length} of ${SeeAllRow.maxImages} pictures', style: AppText.caption),
          if (urls.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: <Widget>[
                for (final (i, u) in urls.indexed)
                  Column(
                    children: <Widget>[
                      ExperienceImage(url: u, categoryId: 'walks', alt: 'Picture ${i + 1}', width: 96, height: 96, borderRadius: AppRadii.mdR, cacheWidth: 300),
                      AppButton.ghost(
                        label: 'Remove',
                        semanticLabel: 'Remove picture ${i + 1} from ${widget.row.label}',
                        onPressed: _busy ? null : () => _save(<String>[...urls]..removeAt(i), 'Picture removed'),
                      ),
                    ],
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              AppButton(
                label: 'Upload',
                semanticLabel: 'Upload a picture for ${widget.row.label}',
                icon: Icons.add_a_photo_rounded,
                expand: false,
                loading: _busy,
                onPressed: room ? _upload : null,
              ),
              AppButton.secondary(
                label: 'Add by link',
                semanticLabel: 'Add a picture by link for ${widget.row.label}',
                expand: false,
                onPressed: room ? _link : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LinkSheet extends StatefulWidget {
  const _LinkSheet();

  @override
  State<_LinkSheet> createState() => _LinkSheetState();
}

class _LinkSheetState extends State<_LinkSheet> {
  final _url = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  void _add() {
    final u = Uri.tryParse(_url.text.trim());
    if (u == null || u.scheme != 'https' || u.host.isEmpty) {
      setState(() => _error = 'Enter a link that starts with https://');
      return;
    }
    Navigator.of(context).pop(u.toString());
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppTextField(
                label: 'Picture link',
                controller: _url,
                hint: 'https://…',
                keyboardType: TextInputType.url,
                errorText: _error,
                autofocus: true,
                onSubmitted: (_) => _add(),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: 'Add', onPressed: _add),
            ],
          ),
        ),
      );
}
