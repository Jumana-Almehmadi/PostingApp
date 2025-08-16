import 'package:firebase/create_post.dart';
import 'package:firebase/login.dart';
import 'package:firebase/sharedprfs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit()
        ..fetchPosts(), // two dots means calling function to return home cubit
      child: const HomePage(),
    );
  }
}

// ---------------- UI

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Posts"),
        actions: [
          IconButton(
            onPressed: () {
              SharedPrefsHelper().clear();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => LoginView()),
                (_) => false,
              );
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (_, state) {
          if (state is HomeLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is HomeSuccess) {
            final posts = state.posts;

            if (posts.isEmpty) {
              return const Center(child: Text("No posts found"));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: posts.length,
              itemBuilder: (_, index) {
                final post = posts[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade300,
                        blurRadius: 6,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        post['content'] ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Text(
                          "By ${post['author'] ?? 'Unknown'}",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else if (state is HomeFailure) {
            return Center(child: Text(state.errorMessage));
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final cubit = context.read<HomeCubit>();
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const CreatePostView()))
              .then((_) {
                cubit.fetchPosts();
              });
        },
        child: const Icon(Icons.add_circle),
      ),
    );
  }
}

// ---------------- Cubit

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  Future<void> fetchPosts() async {
    emit(HomeLoading());
    try {
      // copy from firbase data
      final snapshot = await FirebaseFirestore.instance
          .collection('posts')
          .orderBy('timestamp')
          .get();

      final posts = snapshot.docs
          .map((doc) => doc.data())
          .toList(); // to change it to list

      emit(HomeSuccess(posts));
    } catch (e) {
      emit(HomeFailure("Failed to load posts"));
    }
  }
}

// ---------------- States

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeSuccess extends HomeState {
  final List<Map<String, dynamic>> posts;
  HomeSuccess(this.posts);
}

class HomeFailure extends HomeState {
  final String errorMessage;
  HomeFailure(this.errorMessage);
}
