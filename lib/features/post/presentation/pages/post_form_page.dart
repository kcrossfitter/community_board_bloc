import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/di.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../domain/entities/post_display.dart';
import '../blocs/post_form/post_form_bloc.dart';

class PostFormPage extends StatelessWidget {
  const PostFormPage({super.key, this.postId});

  final String? postId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final bloc = getIt<PostFormBloc>();
        if (postId != null) {
          bloc.add(PostFormPrefilled(postId: postId!));
        }
        return bloc;
      },
      child: PostFormView(isEditMode: postId != null),
    );
  }
}

class PostFormView extends StatefulWidget {
  const PostFormView({super.key, required this.isEditMode});

  final bool isEditMode;

  @override
  State<PostFormView> createState() => _PostFormViewState();
}

class _PostFormViewState extends State<PostFormView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  File? _selectedImage;

  String? _existingImageUrl;
  bool _imageWasRemoved = false;
  PostDisplay? _originalPost;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _imageWasRemoved = false;
      });
    }
  }

  void _submit(PostDisplay? postToEdit) {
    setState(() {
      _autovalidateMode = AutovalidateMode.always;
    });

    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (postToEdit != null) {
      context.read<PostFormBloc>().add(
        PostEdited(
          originalPost: postToEdit,
          newTitle: title,
          newContent: content,
          newImageFile: _selectedImage,
          imageWasRemoved: _imageWasRemoved,
        ),
      );
    } else {
      context.read<PostFormBloc>().add(
        PostSubmitted(
          title: title,
          content: content,
          imageFile: _selectedImage,
        ),
      );
    }
  }

  Widget _buildImagePreview() {
    Widget? imageWidget;

    // 1. 새로 선택한 이미지가 있으면 표시
    if (_selectedImage != null) {
      imageWidget = Image.file(
        _selectedImage!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
    // 2. 기존 이미지가 있고, '제거' 버튼을 누르지 않았을 때 표시
    else if (_existingImageUrl != null && !_imageWasRemoved) {
      imageWidget = CachedNetworkImage(
        imageUrl: _existingImageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) =>
            const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) =>
            const Center(child: Icon(Icons.error)),
      );
    }

    // 이미지가 있는 경우 (imageWidget이 null이 아님)
    if (imageWidget != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          imageWidget,
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              onPressed: () {
                setState(() {
                  // 새로 선택한 이미지 취소
                  _selectedImage = null;
                  // 기존 이미지 제거 flag 활성화
                  _imageWasRemoved = true;
                });
              },
              tooltip: 'Remove Image',
              icon: const Icon(Icons.cancel, color: Colors.white, size: 28),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.5),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      );
    } else {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 8),
            Text('Tap to add an image'),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PostFormBloc, PostFormState>(
      listener: (context, state) {
        if (state is PostFormLoadFailure) {
          showErrorSnackbar(context, message: state.failure.message);
        }
        if (state is PostFormLoadSuccess) {
          // 수정 모드의 초기 로드가 성공했을 때, 컨트롤러에 값을 채움
          if (widget.isEditMode && _originalPost == null) {
            _originalPost = state.data;
            _titleController.text = _originalPost!.title;
            _contentController.text = _originalPost!.content;
            _existingImageUrl = _originalPost!.imageUrl;
          } else {
            // 생성/수정 성공 시에는 뒤로 가기
            context.pop();
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is PostFormLoadInProgress;
        final isEditMode = widget.isEditMode;

        return Scaffold(
          appBar: AppBar(title: Text(isEditMode ? 'Edit Post' : 'Create Post')),
          body: isLoading && !isEditMode
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _autovalidateMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          height: 200,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey.shade100,
                          ),
                          child: InkWell(
                            onTap: isLoading ? null : _pickImage,
                            child: _buildImagePreview(),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // title TextFormField
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            border: OutlineInputBorder(),
                          ),
                          enabled: !isLoading,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a title';
                            }
                            return null;
                          },
                          textInputAction: TextInputAction.next,
                        ),

                        const SizedBox(height: 16),

                        // content TextFormField
                        TextFormField(
                          controller: _contentController,
                          decoration: const InputDecoration(
                            labelText: 'Content',
                            border: OutlineInputBorder(),
                            alignLabelWithHint:
                                true, // 여러 줄 입력 필드에서 레이블을 상단에 정렬합니다.
                            // Aligns the label to the top for multiline text fields.
                          ),
                          maxLines: 10,
                          minLines: 5,
                          enabled: !isLoading,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter content.';
                            }
                            return null;
                          },
                          keyboardType: TextInputType.multiline,
                        ),

                        const SizedBox(height: 24),

                        ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () => _submit(_originalPost),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: isLoading
                              ? const SizedBox.square(
                                  dimension: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(isEditMode ? 'Update' : 'Submit'),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
