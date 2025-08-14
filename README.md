# Community Board

## image_picker settings for ios
- ios/Runner/Info.plist file
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Neeed permission to access Photo Library</string>
<key>NSCameraUsageDescription</key>
<string>Need permission to access Camera</string>
<key>NSMicrophoneUsageDescription</key>
<string>Need permission to access Microphone</string>
```

## Authentication
- Enabled Auth Providers: Email
- Confirm email: disabled (default is enabled)
- Secure email change: disabled (default is enabled)

## Tables, Views, Functions, Triggers and RLS

### Tables
1. profiles table 
```sql
-- Creation of profiles table
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  avatar_url TEXT,
  role TEXT NOT NULL DEFAULT 'user',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

2. posts table
```sql
-- Creation of posts table 
CREATE TABLE public.posts ( 
  id UUID PRIMARY KEY, 
  author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE, 
  title TEXT NOT NULL, 
  content TEXT NOT NULL, 
  image_url TEXT, 
  likes_count INT NOT NULL DEFAULT 0, 
  comments_count INT NOT NULL DEFAULT 0, 
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), 
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() 
); 
```

3. comments table
```sql
-- creation of comments table 
CREATE TABLE public.comments ( 
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), 
  post_id UUID NOT NULL REFERENCES public.posts(id) ON DELETE CASCADE, 
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE, 
  content TEXT NOT NULL, 
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), 
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() 
);  
```

4. likes table 
```sql
-- Creation of likes table
CREATE TABLE public.likes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id UUID NOT NULL REFERENCES public.posts(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_like UNIQUE (post_id, user_id)
);
```

### Functions and Triggers

1. profiles trigger
```sql
-- Automatic profile creation function for new users
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  INSERT INTO public.profiles (id, username, role)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'username',
    COALESCE(NEW.raw_user_meta_data->>'role', 'user')
  );
  RETURN NEW;
END;
$$;

-- Trigger to be executed after a user is added to the auth.users table
CREATE OR REPLACE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();
```

2. updated_at trigger function
```sql
-- Trigger function that sets the updated_at column to the current time
CREATE OR REPLACE FUNCTION public.trigger_set_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Applying the updated_at trigger to the profiles table
CREATE TRIGGER set_profiles_updated_at
BEFORE UPDATE ON public.profiles
FOR EACH ROW
EXECUTE PROCEDURE public.trigger_set_timestamp();

-- Applying the updated_at trigger to the posts table
CREATE TRIGGER set_posts_updated_at
BEFORE UPDATE ON public.posts
FOR EACH ROW
EXECUTE PROCEDURE public.trigger_set_timestamp();

-- Applying the updated_at trigger to the comments table
CREATE TRIGGER set_comments_updated_at
BEFORE UPDATE ON public.comments
FOR EACH ROW
EXECUTE PROCEDURE public.trigger_set_timestamp();
```

3. update_comments_count
```sql
CREATE OR REPLACE FUNCTION public.update_comments_count()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER -- Need permission to modify posts table
AS $$
BEGIN
  IF (TG_OP = 'INSERT') THEN
    UPDATE public.posts
    SET comments_count = comments_count + 1
    WHERE id = NEW.post_id;
    RETURN NEW;
  ELSIF (TG_OP = 'DELETE') THEN
    UPDATE public.posts
    SET comments_count = comments_count - 1
    WHERE id = OLD.post_id;
    -- comments_count가 음수가 되지 않도록 보정 (선택적)
    -- UPDATE public.posts
    -- SET comments_count = GREATEST(0, comments_count - 1)
    -- WHERE id = OLD.post_id;
    RETURN OLD;
  END IF;
  RETURN NULL; -- In the case of UPDATE, set it so that it is not executed.
END;
$$;

CREATE OR REPLACE TRIGGER on_comment_change_update_post_comments_count
  AFTER INSERT OR DELETE ON public.comments
  FOR EACH ROW EXECUTE PROCEDURE public.update_comments_count();
```

4. update_likes_count
```sql
CREATE OR REPLACE FUNCTION public.update_likes_count()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER -- posts 테이블을 수정할 권한 필요
AS $$
BEGIN
  IF (TG_OP = 'INSERT') THEN
    UPDATE public.posts
    SET likes_count = likes_count + 1
    WHERE id = NEW.post_id;
    RETURN NEW;
  ELSIF (TG_OP = 'DELETE') THEN
    UPDATE public.posts
    SET likes_count = likes_count - 1
    WHERE id = OLD.post_id;
    -- likes_count가 음수가 되지 않도록 보정 (선택적)
    -- UPDATE public.posts
    -- SET likes_count = GREATEST(0, likes_count - 1)
    -- WHERE id = OLD.post_id;
    RETURN OLD;
  END IF;
  RETURN NULL; -- UPDATE의 경우엔 실행되지 않도록 설정
END;
$$;

CREATE OR REPLACE TRIGGER on_like_change_update_newsfeed_likes_count
  AFTER INSERT OR DELETE ON public.likes
  FOR EACH ROW EXECUTE PROCEDURE public.update_likes_count();
```

5. handle_like
```sql
-- 좋아요/좋아요 취소를 처리하고 최신 카운트를 반환하는 함수
CREATE OR REPLACE FUNCTION public.handle_like(p_post_id UUID)
RETURNS JSON -- 또는 TEXT, BOOLEAN 등 결과 타입 명시
LANGUAGE plpgsql
-- SECURITY INVOKER는 기본값이지만, RLS 정책이 likes 테이블에 잘 적용되어 있어야 함
AS $$
DECLARE
  current_user_id UUID := auth.uid();
  like_exists BOOLEAN;
  new_like_count INT;
BEGIN
  -- 현재 사용자가 이미 좋아요를 눌렀는지 확인
  SELECT EXISTS (
    SELECT 1 FROM public.likes
    WHERE post_id = p_post_id AND user_id = current_user_id
  ) INTO like_exists;

  IF like_exists THEN
    -- 이미 좋아요를 눌렀으면 삭제 (좋아요 취소)
    DELETE FROM public.likes
    WHERE post_id = p_post_id AND user_id = current_user_id;
  ELSE
    -- 좋아요를 누르지 않았으면 추가
    INSERT INTO public.likes (post_id, user_id)
    VALUES (p_post_id, current_user_id);
  END IF;

  -- 변경 후 최신 좋아요 수 조회 (posts 테이블에서 직접 읽어옴)
  SELECT likes_count INTO new_like_count
  FROM public.posts
  WHERE id = p_post_id;

  RETURN json_build_object(
    'success', true,
    'liked', NOT like_exists, -- 이전 상태의 반대 (새로운 좋아요 상태)
    'likes_count', new_like_count
  );
  EXCEPTION
    WHEN OTHERS THEN
      RETURN json_build_object('success', false, 'message', SQLERRM);
END;
$$;
```

6. search_posts
```sql
-- Creating GIN indexes for full-text search
CREATE INDEX posts_fts_idx 
ON public.posts 
USING GIN (to_tsvector('pg_catalog.english', title || ' ' || content));

-- Post Search Function
CREATE OR REPLACE FUNCTION public.search_posts(p_search_query TEXT)
RETURNS SETOF public.post_display_view -- Use the post_display_view as the return type.
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT *
  FROM public.post_display_view
  WHERE
    -- Using PostgreSQL Full-Text Search (Language: English)
    -- 'pg_catalog.english' is an English text search configuration built into PostgreSQL.
    to_tsvector('pg_catalog.english', title || ' ' || content) @@ plainto_tsquery('pg_catalog.english', p_search_query)
  ORDER BY post_created_at DESC
  LIMIT 20;
END;
$$;
```

7. get_user_role
```sql
-- 사용자의 역할을 반환하는 함수
CREATE OR REPLACE FUNCTION public.get_user_role(p_user_id UUID)
RETURNS TEXT
LANGUAGE sql
STABLE -- 데이터 변경 없이 조회만 하므로 STABLE
SECURITY INVOKER -- 호출자의 권한으로 실행 (profiles 테이블에 대한 SELECT 권한 필요)
AS $$
  SELECT role FROM public.profiles WHERE id = p_user_id;
$$;
```

8. is_admin
```sql
-- 사용자가 관리자인지 여부를 반환하는 함수
CREATE OR REPLACE FUNCTION public.is_admin(p_user_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = p_user_id AND role = 'admin'
  );
$$;
```

9. get_my_posts
```sql
-- Function to get all posts by a specific author with pagination
CREATE OR REPLACE FUNCTION public.get_my_posts(p_author_id UUID, p_limit INT, p_offset INT)
RETURNS SETOF public.post_display_view
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT *
  FROM public.post_display_view
  WHERE author_id = p_author_id
  ORDER BY post_created_at DESC
  LIMIT p_limit
  OFFSET p_offset;
END;
$$;
```

10. update_user_profile
```sql
CREATE OR REPLACE FUNCTION public.update_user_profile(
  new_username TEXT,
  new_avatar_url TEXT
)
RETURNS SETOF public.profiles -- 함수 실행 후, 업데이트된 프로필 정보를 반환
LANGUAGE plpgsql
-- SECURITY DEFINER: 이 함수를 실행하는 동안에는 함수를 만든 소유자(보통 관리자)의 권한으로 실행됩니다.
-- auth.users 테이블을 수정하려면 이 권한이 필요합니다.
SECURITY DEFINER
AS $$
BEGIN
  -- 1. public.profiles 테이블을 업데이트합니다.
  -- WHERE 절에서 auth.uid()를 사용하여 반드시 자기 자신의 프로필만 수정하도록 제한합니다.
  UPDATE public.profiles
  SET
    username = new_username,
    avatar_url = new_avatar_url,
    updated_at = NOW() -- updated_at도 수동으로 갱신해주는 것이 좋습니다.
  WHERE id = auth.uid();

  -- 2. auth.users 테이블의 user_metadata를 업데이트합니다.
  -- jsonb || 연산자를 사용하여 기존 metadata에 새로운 값을 덮어씁니다.
  UPDATE auth.users
  SET
    raw_user_meta_data = raw_user_meta_data || jsonb_build_object('username', new_username)
  WHERE id = auth.uid();

  -- 3. 업데이트된 최신 프로필 정보를 반환합니다.
  RETURN QUERY
  SELECT * FROM public.profiles WHERE id = auth.uid();
END;
$$;
```

11. create_post_and_return_post_display_view
```sql
-- Create a new post and return the post display view
CREATE OR REPLACE FUNCTION public.create_post_and_return_post_display_view(
  p_post_id UUID,
  p_title TEXT,
  p_content TEXT,
  p_image_url TEXT
)
RETURNS SETOF public.post_display_view -- Use the post_display_view as the return type.
LANGUAGE plpgsql
AS $$
DECLARE
  current_user_id UUID := auth.uid();
BEGIN
  -- Insert the new post
  INSERT INTO public.posts (id, author_id, title, content, image_url)
  VALUES (p_post_id, current_user_id, p_title, p_content, p_image_url);

  -- Return the newly created post from the view
  RETURN QUERY
  SELECT *
  FROM public.post_display_view
  WHERE post_id = p_post_id;
END;
$$;
```

12. update_post_and_return_post_display_view
```sql
-- Update a post and return the post display view
CREATE OR REPLACE FUNCTION public.update_post_and_return_post_display_view(
  p_post_id UUID,
  p_title TEXT,
  p_content TEXT,
  p_image_url TEXT
)
RETURNS SETOF public.post_display_view -- Use the post_display_view as the return type.
LANGUAGE plpgsql
AS $$
BEGIN
  -- Update the posts table
  -- The RLS policy will ensure that the user can only update their own posts.
  UPDATE public.posts
  SET
    title = p_title,
    content = p_content,
    image_url = p_image_url
  WHERE id = p_post_id;

  -- Return the updated post from the view
  RETURN QUERY
  SELECT *
  FROM public.post_display_view
  WHERE post_id = p_post_id;
END;
$$;
```

13. create_comment_and_return_comment_display_view
```sql
-- Create a new comment and return the comment display view
CREATE OR REPLACE FUNCTION public.create_comment_and_return_comment_display_view(
  p_post_id UUID,
  p_content TEXT
)
RETURNS SETOF public.comment_display_view
LANGUAGE plpgsql
AS $$
DECLARE
  new_comment_id UUID;
BEGIN
  -- Insert the new comment and get its ID
  INSERT INTO public.comments (post_id, user_id, content)
  VALUES (p_post_id, auth.uid(), p_content)
  RETURNING id INTO new_comment_id;

  -- The 'update_comments_count' trigger will automatically increment the comments_count.

  -- Return the newly created comment from the view
  RETURN QUERY
  SELECT *
  FROM public.comment_display_view
  WHERE id = new_comment_id;
END;
$$;
```

14. update_comment_and_return_comment_dispaly_view
```sql
-- Update a comment and return the comment display view
CREATE OR REPLACE FUNCTION public.update_comment_and_return_comment_display_view(
  p_comment_id UUID,
  p_new_content TEXT
)
RETURNS SETOF public.comment_display_view -- Use the comment_display_view as the return type.
LANGUAGE plpgsql
AS $$
BEGIN
  -- Update the comments table
  -- The RLS policy will ensure the user can only update their own comment.
  -- The trigger 'set_comments_updated_at' will automatically update the 'updated_at' field.
  UPDATE public.comments
  SET
    content = p_new_content
  WHERE id = p_comment_id;

  -- Return the updated comment from the view
  RETURN QUERY
  SELECT *
  FROM public.comment_display_view
  WHERE id = p_comment_id;
END;
$$;
```

### Views

1.  post display view 
```sql
CREATE OR REPLACE VIEW public.post_display_view AS 
SELECT 
  p.id AS post_id, -- 게시물 ID 
  p.title, -- 게시물 제목 
  p.content, -- 게시물 내용 
  p.image_url, -- 게시물 이미지 URL 
  p.created_at AS post_created_at, -- 게시물 생성 시각 
  p.updated_at AS post_updated_at, -- 게시물 수정 시각 
  p.author_id, -- 작성자 ID 
  u.username AS author_username, -- 작성자 닉네임 
  u.avatar_url AS author_avatar_url, -- 작성자 프로필 이미지 URL 
  u.role AS author_role, -- 작성자 역할 
  p.likes_count, -- 좋아요 수 (posts 테이블의 컬럼) 
  p.comments_count, -- 댓글 수 (posts 테이블의 컬럼) 
  EXISTS( 
    SELECT 1 
    FROM public.likes l 
    WHERE l.post_id = p.id AND l.user_id = auth.uid() 
  ) AS current_user_liked -- 현재 로그인한 사용자의 '좋아요' 여부 
FROM 
  public.posts p
JOIN 
  public.profiles u ON p.author_id = u.id; 
```

2. comment display view
```sql
CREATE OR REPLACE VIEW public.comment_display_view AS
SELECT
  c.id,
  c.post_id,
  c.content,
  c.created_at,
  c.user_id AS author_id,
  p.username AS author_username,
  p.avatar_url AS author_avatar_url
FROM
  public.comments c
  JOIN public.profiles p ON c.user_id = p.id
ORDER BY
  c.created_at DESC; -- 최신 댓글이 위로 오도록 정렬
```

### RLS

1.  profile access control policy 
```sql
-- Enable RLS for profiles table
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- SELECT Policy
-- Any logged-in user can read anyone else's profile information
CREATE POLICY "Allow authenticated users to read all profile information"
ON public.profiles
FOR SELECT
TO authenticated -- the policy applies to all users who are 'authenticated', i.e., logged in
USING (true);

-- UPDATE Policy
-- Policy 1: Users can only update their own profile.
CREATE POLICY "User can update own profile"
ON public.profiles
FOR UPDATE
TO authenticated
USING ((SELECT auth.uid()) = id)
WITH CHECK ((SELECT auth.uid()) = id);

-- Policy 2: Admin can update any user's profile.
CREATE POLICY "Admin can target any profile for update"
ON public.profiles
FOR UPDATE
TO authenticated
USING (public.get_user_role((SELECT auth.uid())) = 'admin')
WITH CHECK (true); -- This policy itself allows any column to be changed, but it is restricted by column permissions in the next step.

-- First, revoke all ‘UPDATE’ privileges for the entire table.
REVOKE UPDATE ON public.profiles FROM authenticated;

-- Explicitly revoke modification privileges for the ‘role’ column once again to block it twice.
REVOKE UPDATE (role) ON public.profiles FROM authenticated;

-- Grant permission to update only the necessary columns again.
GRANT UPDATE (username, avatar_url) ON public.profiles TO authenticated; 
```

2.  post access control policy 
```sql
-- Enable RLS on the posts table
ALTER TABLE public.posts ENABLE ROW LEVEL SECURITY;

-- SELECT Policy
-- Allow authenticated users to read all posts
CREATE POLICY "Allow authenticated users to read all posts"
ON public.posts
FOR SELECT
TO authenticated
USING (true);

-- INSERT Policy
-- Only administrators are allowed to create posts.
CREATE POLICY "Allow admin to create posts"
ON public.posts
FOR INSERT
TO authenticated
WITH CHECK (
  public.get_user_role((SELECT auth.uid())) = 'admin' AND
  author_id = (SELECT auth.uid())
);

-- UPDATE Policy
-- Only administrators are allowed to update own posts.
CREATE POLICY "Allow admin to update own posts"
ON public.posts
FOR UPDATE
TO authenticated 
USING ((SELECT auth.uid()) = author_id AND public.get_user_role((SELECT auth.uid())) = 'admin')
WITH CHECK ((SELECT auth.uid()) = author_id AND public.get_user_role((SELECT auth.uid())) = 'admin');

-- DELETE Policy
-- Only administrators are allowed to delete own posts.
CREATE POLICY "Allow admin to delete own posts"
ON public.posts
FOR DELETE
TO authenticated 
USING ((SELECT auth.uid()) = author_id AND public.get_user_role((SELECT auth.uid())) = 'admin');
```

3. comment access control policy 
```sql
-- Enable RLS on the comments table
ALTER TABLE public.comments ENABLE ROW LEVEL SECURITY;

-- SELECT Policy
-- Authenticated users can view all comments.
CREATE POLICY "Allow authenticated users to read all comments"
ON public.comments
FOR SELECT
TO authenticated -- Applies to the ‘authenticated’ role
USING (true);

-- INSERT Policy
-- Authenticated users can create comments, and the user_id must be their own.
CREATE POLICY "Allow authenticated users to create comments"
ON public.comments
FOR INSERT
TO authenticated -- Roles that can attempt INSERT (authenticated users)
WITH CHECK (user_id = (SELECT auth.uid()));

-- UPDATE Policy
-- Users can only edit their own comments.
CREATE POLICY "Allow users to update their own comments"
ON public.comments
FOR UPDATE
TO authenticated -- Roles that can attempt UPDATE
USING (user_id = (SELECT auth.uid()))
WITH CHECK (user_id = (SELECT auth.uid()));

-- DELETE Policy
-- Users can delete their own comments.
CREATE POLICY "Allow users to delete their own comments"
ON public.comments
FOR DELETE
TO authenticated -- Roles that can attempt DELETE
USING (user_id = (SELECT auth.uid()));

-- Administrators can delete all comments.
CREATE POLICY "Allow admin to delete any comments"
ON public.comments
FOR DELETE
TO authenticated -- Roles that can attempt DELETE (administrators are also authenticated users)
USING (public.get_user_role((SELECT auth.uid())) = 'admin');
```

4. likes management policy 
```sql
-- Enable RLS on the likes table
ALTER TABLE public.likes ENABLE ROW LEVEL SECURITY;

-- SELECT Policy
-- Authenticated users can view all “Like” information.
CREATE POLICY "Allow authenticated users to read all likes"
ON public.likes
FOR SELECT
TO authenticated -- Applies to the ‘authenticated’ role
USING (true);

-- INSERT Policy
-- Authenticated users can press “Like,” and user_id must be their own.
CREATE POLICY "Allow authenticated users to like posts"
ON public.likes
FOR INSERT
TO authenticated -- Roles that can attempt INSERT (authenticated users)
WITH CHECK (user_id = (SELECT auth.uid()));

-- DELETE Policy
-- Users can cancel (delete) the “Likes” they have pressed.
CREATE POLICY "Allow users to unlike posts (delete their own like)"
ON public.likes
FOR DELETE
TO authenticated -- Roles that can attempt DELETE (authenticated users)
USING (user_id = (SELECT auth.uid()));
```

5. Post Image Access Policies
```sql
-- public/:user_id/:post_id/uuid.ext
-- 1. SELECT Policy (Allow List Lookup)
CREATE POLICY "Allow authenticated users to list post images"
ON storage.objects FOR SELECT
TO authenticated
USING (
  bucket_id = 'post-images'
);

-- 2. INSERT Policy (Allow Uploads)
CREATE POLICY "Allow admin to upload post images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'post-images' AND
  public.get_user_role(auth.uid()) = 'admin'
);

-- 3. UPDATE Policy
CREATE POLICY "Allow admin to update own post images"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'post-images' AND
  owner_id::uuid = (select auth.uid()) AND
  public.get_user_role(auth.uid()) = 'admin'
);

-- 4. DELETE Policy
CREATE POLICY "Allow admin to delete own post images"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'post-images' AND
  owner_id::uuid = (select auth.uid()) AND
  public.get_user_role(auth.uid()) = 'admin'
);
```

6. Avatar Management Policy
```sql
-- public/userId/avatar/uuid.ext
-- 1. Avatars bucket file listing policy
CREATE POLICY "Allow authenticated users to list avatars"
ON storage.objects FOR SELECT
TO authenticated
USING ( bucket_id = 'avatars' );

-- 2. Upload own avatar image Policy
CREATE POLICY "Allow users to upload their own avatar"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'avatars' AND
  auth.uid()::text = (storage.foldername(name))[2]
);

-- 3. Policy on modifying own avatar image
CREATE POLICY "Allow users to update their own avatar"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'avatars' AND
  auth.uid()::text = (storage.foldername(name))[2]
);

-- 4. Policy on deleting own avatar image
CREATE POLICY "Allow users to delete their own avatar"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'avatars' AND
  auth.uid()::text = (storage.foldername(name))[2]
);
```