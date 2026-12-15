import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../../register/widgets/provider_register_screen.dart'
    show ProviderDocumentPickerCallback;
import '../view_models/provider_manage_viewmodel.dart';

enum _DocSourceAction {
  gallery,
  camera,
}

/// Tela dedicada para visualizar, enviar e reenviar documentos do fornecedor.
class ProviderDocumentsScreen extends StatefulWidget {
  const ProviderDocumentsScreen({
    super.key,
    required this.viewModel,
    this.documentPicker,
  });

  final ProviderManageViewModel viewModel;

  /// Injetável em testes para simular seleção de arquivo sem plugins nativos.
  final ProviderDocumentPickerCallback? documentPicker;

  @override
  State<ProviderDocumentsScreen> createState() =>
      _ProviderDocumentsScreenState();
}

class _ProviderDocumentsScreenState extends State<ProviderDocumentsScreen> {
  static const _maxDocumentBytes = 10 * 1024 * 1024; // 10 MB

  final _imagePicker = ImagePicker();
  String? _uploadingDocumentTypeId;
  String? _viewingDocumentId;

  Future<void> _openDocumentUploadSheet(ProviderDocumentItem item) async {
    if (item.documentTypeId.isEmpty) return;
    final strings = AppStrings.of(context);

    final action = await showModalBottomSheet<_DocSourceAction>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  key: const ValueKey('manage_doc_gallery_option'),
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(strings.petPhotoFromGallery),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_DocSourceAction.gallery),
                ),
                ListTile(
                  key: const ValueKey('manage_doc_camera_option'),
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(strings.petPhotoFromCamera),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_DocSourceAction.camera),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    final source = action == _DocSourceAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;

    try {
      final picked = widget.documentPicker != null
          ? await widget.documentPicker!(source)
          : await _pickWithImagePicker(source);

      if (!mounted || picked == null) return;

      if (picked.bytes.length > _maxDocumentBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.providerDocumentTooLarge)),
        );
        return;
      }

      setState(() {
        _uploadingDocumentTypeId = item.documentTypeId;
      });

      await widget.viewModel.uploadDocument.execute((
        documentTypeId: item.documentTypeId,
        file: picked,
      ));

      if (!mounted) return;
      final result = widget.viewModel.uploadDocument.result;
      if (result is Ok<ProviderDocumentModel>) {
        widget.viewModel.uploadDocument.clearResult();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.providerManageDocumentUploadedSuccess)),
        );
      } else if (result is Error<ProviderDocumentModel>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error)),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.providerDocumentPickError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _uploadingDocumentTypeId = null;
        });
      }
    }
  }

  Future<ProviderDocumentFile?> _pickWithImagePicker(ImageSource source) async {
    final xFile = await _imagePicker.pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 90,
    );
    if (xFile == null) return null;

    final bytes = await xFile.readAsBytes();
    final filename = xFile.name.isNotEmpty ? xFile.name : 'document.jpg';
    final lower = filename.toLowerCase();
    final mimeType = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.pdf')
        ? 'application/pdf'
        : 'image/jpeg';

    return ProviderDocumentFile(
      bytes: bytes,
      filename: filename,
      mimeType: mimeType,
    );
  }

  Future<void> _openDocumentPreview(ProviderDocumentItem item) async {
    final doc = item.uploadedDocument;
    if (doc == null || _viewingDocumentId != null) return;

    final strings = AppStrings.of(context);
    setState(() {
      _viewingDocumentId = doc.id;
    });

    final result = await widget.viewModel.loadDocumentFile(doc.id);
    if (!mounted) return;

    setState(() {
      _viewingDocumentId = null;
    });

    switch (result) {
      case Ok<ProviderDocumentFile>(:final value):
        await Navigator.of(context, rootNavigator: true).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => _ProviderDocumentPreviewScreen(
              title: '[${item.code}] ${item.name}',
              file: value,
            ),
          ),
        );
      case Error<ProviderDocumentFile>(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.isNotEmpty
                  ? error
                  : strings.providerManageViewDocumentError,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.viewModel,
        widget.viewModel.uploadDocument,
      ]),
      builder: (context, _) {
        final items = widget.viewModel.documentItems;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.providerManageTabDocuments),
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: widget.viewModel.loadAll.execute,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: dimens.edgeInsetsScreenSymmetric,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Dimens.maxFormWidth,
                    ),
                    child: items.isEmpty
                        ? Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                strings.providerManageNoDocuments,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ...items.map((item) {
                                final isUploading =
                                    _uploadingDocumentTypeId ==
                                    item.documentTypeId;
                                final doc = item.uploadedDocument;

                                final (statusLabel, badgeBg, badgeFg) =
                                    item.isRejected
                                    ? (
                                        strings.providerDocStatusRejected,
                                        colorScheme.errorContainer,
                                        colorScheme.onErrorContainer,
                                      )
                                    : item.isApproved
                                    ? (
                                        strings.providerDocStatusApproved,
                                        colorScheme.primaryContainer,
                                        colorScheme.primary,
                                      )
                                    : item.isPending
                                    ? (
                                        strings.providerDocStatusPending,
                                        colorScheme.secondaryContainer,
                                        colorScheme.onSecondaryContainer,
                                      )
                                    : (
                                        strings.providerDocStatusMissing,
                                        colorScheme.surfaceContainerHighest,
                                        dogmeColors.inkMuted,
                                      );

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Card(
                                    key: ValueKey(
                                      'provider_manage_doc_${item.documentTypeId}',
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        Dimens.radiusMd,
                                      ),
                                      side: BorderSide(
                                        color: item.isRejected
                                            ? colorScheme.error
                                            : colorScheme.outlineVariant,
                                        width: item.isRejected ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: colorScheme
                                                      .surfaceContainerHighest,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  item.code,
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: badgeBg,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Text(
                                                  statusLabel,
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: badgeFg,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              const Spacer(),
                                              if (item.isRequired)
                                                Text(
                                                  strings
                                                      .providerDocumentRequiredBadge,
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: dogmeColors
                                                            .inkMuted,
                                                      ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            item.name,
                                            style: theme.textTheme.titleSmall,
                                          ),
                                          if (item.isRejected &&
                                              doc?.notes != null &&
                                              doc!.notes!.isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: colorScheme
                                                    .errorContainer
                                                    .withValues(alpha: 0.65),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      Dimens.radiusSm,
                                                    ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    strings
                                                        .providerManageRejectionReasonLabel,
                                                    style: theme
                                                        .textTheme
                                                        .labelSmall
                                                        ?.copyWith(
                                                          color: colorScheme
                                                              .onErrorContainer,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    doc.notes!,
                                                    style: theme
                                                        .textTheme
                                                        .bodySmall
                                                        ?.copyWith(
                                                          color: colorScheme
                                                              .onErrorContainer,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                          if (doc != null ||
                                              (!item.isApproved &&
                                                  item
                                                      .documentTypeId
                                                      .isNotEmpty)) ...[
                                            const SizedBox(height: 12),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: [
                                                if (doc != null)
                                                  OutlinedButton.icon(
                                                    key: ValueKey(
                                                      'provider_manage_view_doc_${item.documentTypeId}',
                                                    ),
                                                    onPressed:
                                                        _viewingDocumentId ==
                                                            doc.id
                                                        ? null
                                                        : () =>
                                                              _openDocumentPreview(
                                                                item,
                                                              ),
                                                    icon:
                                                        _viewingDocumentId ==
                                                            doc.id
                                                        ? const SizedBox(
                                                            width: 16,
                                                            height: 16,
                                                            child:
                                                                CircularProgressIndicator(
                                                                  strokeWidth:
                                                                      2,
                                                                ),
                                                          )
                                                        : const Icon(
                                                            Icons
                                                                .visibility_outlined,
                                                          ),
                                                    label: Text(
                                                      strings
                                                          .providerManageViewDocumentAction,
                                                    ),
                                                  ),
                                                if (!item.isApproved &&
                                                    item
                                                        .documentTypeId
                                                        .isNotEmpty)
                                                  item.isRejected
                                                      ? FilledButton.icon(
                                                          key: ValueKey(
                                                            'provider_manage_upload_doc_${item.documentTypeId}',
                                                          ),
                                                          onPressed: isUploading
                                                              ? null
                                                              : () =>
                                                                    _openDocumentUploadSheet(
                                                                      item,
                                                                    ),
                                                          icon: isUploading
                                                              ? SizedBox(
                                                                  width: 16,
                                                                  height: 16,
                                                                  child: CircularProgressIndicator(
                                                                    strokeWidth:
                                                                        2,
                                                                    color: colorScheme
                                                                        .onPrimary,
                                                                  ),
                                                                )
                                                              : const Icon(
                                                                  Icons
                                                                      .upload_file_rounded,
                                                                ),
                                                          label: Text(
                                                            strings
                                                                .providerManageReuploadAction,
                                                          ),
                                                        )
                                                      : OutlinedButton.icon(
                                                          key: ValueKey(
                                                            'provider_manage_upload_doc_${item.documentTypeId}',
                                                          ),
                                                          onPressed: isUploading
                                                              ? null
                                                              : () =>
                                                                    _openDocumentUploadSheet(
                                                                      item,
                                                                    ),
                                                          icon: isUploading
                                                              ? const SizedBox(
                                                                  width: 16,
                                                                  height: 16,
                                                                  child: CircularProgressIndicator(
                                                                    strokeWidth:
                                                                        2,
                                                                  ),
                                                                )
                                                              : const Icon(
                                                                  Icons
                                                                      .upload_file_rounded,
                                                                ),
                                                          label: Text(
                                                            item.isMissing
                                                                ? strings
                                                                      .providerDocumentUploadAction
                                                                : strings
                                                                      .providerManageReuploadAction,
                                                          ),
                                                        ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(height: 24),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProviderDocumentPreviewScreen extends StatelessWidget {
  const _ProviderDocumentPreviewScreen({
    required this.title,
    required this.file,
  });

  final String title;
  final ProviderDocumentFile file;

  bool get _isImage => file.mimeType.startsWith('image/');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: _isImage
            ? InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: Image.memory(
                    file.bytes,
                    key: const ValueKey('provider_doc_preview_image'),
                    fit: BoxFit.contain,
                  ),
                ),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.picture_as_pdf_outlined,
                        size: 56,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        file.filename,
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.providerManagePdfPreviewHint,
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
