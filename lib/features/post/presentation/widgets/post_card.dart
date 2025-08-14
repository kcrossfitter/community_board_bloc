import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../auth/presentation/blocs/authentication/authentication_bloc.dart';
import '../../domain/entities/post_display.dart';
import '../blocs/post_list/post_list_bloc.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    // this.detailRouteName = RouteNames.postDetail,
  });

  final PostDisplay post;
  // final String detailRouteName;

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.select(
      (AuthenticationBloc bloc) => bloc.state.user?.id,
    );

    return InkWell(
      onTap: () {
        context.pushNamed(
          RouteNames.postDetail,
          // detailRouteName,
          pathParameters: {'postId': post.postId},
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---  작성자 정보 (아바타, 이름, 작성 시간) ---
              // --- Author Information (Avatar, Name, Creation Time) ---
              InkWell(
                onTap: () {
                  // 내 프로필이 아닐 경우에만 이동
                  if (currentUserId != post.authorId) {
                    // context.push('/user/${post.authorId}');
                    context.pushNamed(
                      RouteNames.userDetail,
                      pathParameters: {'userId': post.authorId},
                    );
                  }
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.blueGrey,
                      child: post.authorAvatarUrl == null
                          ? const Icon(
                              Icons.person,
                              size: 20,
                              color: Colors.white,
                            )
                          : ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: post.authorAvatarUrl!,
                                placeholder: (context, url) =>
                                    const CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error_outline, size: 20),
                                fit: BoxFit.cover,
                                width: 40,
                                height: 40,
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.authorUsername,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          DateFormat(
                            'yyyy-MM-dd HH:mm',
                          ).format(post.postCreatedAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --- 제목 ---
              Text(post.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),

              // --- 이미지 (있을 경우에만 표시) ---
              // --- Image (display only if it exists) ---
              if (post.imageUrl != null) ...[
                // Use ClipRRect to apply rounded corners to the image.
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: CachedNetworkImage(
                    imageUrl: post.imageUrl!,
                    // You can specify widgets to show during loading and on error.
                    placeholder: (context, url) =>
                        Container(height: 180, color: Colors.grey[200]),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // --- 내용 ---
              Text(
                post.content,
                maxLines: 5,
                // If the content is too long, show up to 5 lines.
                overflow: TextOverflow.ellipsis,
                // Handle overflowing text with an ellipsis.
              ),
              const Divider(height: 32),

              // --- 좋아요 및 댓글 수 ---
              // --- Likes and Comments Count ---
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // 좋아요 아이콘 (아직 기능은 구현하지 않음)
                  // Like icon (functionality not yet implemented)
                  IconButton(
                    onPressed: () async {
                      print('PostLikeToggled');
                      context.read<PostListBloc>().add(
                        PostLikeToggled(post: post),
                      );
                    },
                    icon: Icon(
                      post.currentUserLiked
                          ? Icons.thumb_up
                          : Icons.thumb_up_alt_outlined,
                      size: 18,
                      color: post.currentUserLiked
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(post.likesCount.toString()),
                  const SizedBox(width: 16),
                  // 댓글 아이콘
                  // Comment icon
                  const Icon(
                    Icons.comment_outlined,
                    size: 18,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Text(post.commentsCount.toString()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
