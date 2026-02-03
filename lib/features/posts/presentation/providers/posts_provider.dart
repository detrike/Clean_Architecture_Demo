import 'package:flutter/material.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/get_posts.dart';

class PostsProvider with ChangeNotifier {
  final GetPosts getPosts;

  PostsProvider({required this.getPosts});

  List<Post>? _posts;
  List<Post>? get posts => _posts;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> dispatchGetPosts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getPosts(NoParams());

    result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        notifyListeners();
      },
      (posts) {
        _isLoading = false;
        _posts = posts;
        notifyListeners();
      },
    );
  }
}
