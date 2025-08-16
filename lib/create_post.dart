import 'package:firebase/sharedprfs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ---------------- View Wrapper ----------------

class CreatePostView extends StatelessWidget {
  const CreatePostView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreatePostCubit(),
      child: const CreatePostPage(),
    );
  }
}

// ---------------- Page UI ----------------

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  void _submitPost() {
    context.read<CreatePostCubit>().submitPost(
      titleController.text.trim(),
      contentController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Post")),
      body: BlocConsumer<CreatePostCubit, CreatePostState>(
        listener: (_, state) {
          if (state is CreatePostLoading) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const Center(child: CircularProgressIndicator()),
            );
          } else {
            Navigator.of(context, rootNavigator: true).pop();

            if (state is CreatePostSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: Colors.green,
                  content: Text("Post added successfully"),
                ),
              );
              Navigator.of(context).pop();
            } else if (state is CreatePostFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.red,
                  content: Text(state.errorMessage),
                ),
              );
            }
          }
        },
        builder: (_, state) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: "Title",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: contentController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: "Content",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                    ),
                    onPressed: _submitPost,
                    child: const Text("Submit Post"),
                  ),
                ),
                SizedBox(height: 50),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------- Cubit ----------------

class CreatePostCubit extends Cubit<CreatePostState> {
  CreatePostCubit() : super(CreatePostInitial());

  Future<void> submitPost(String title, String content) async {
    if (title.isEmpty || content.isEmpty) {
      emit(CreatePostFailure("All fields are required"));
      return;
    }

    emit(CreatePostLoading());

    try {
      final author = SharedPrefsHelper().getString("userEmail") ?? "Unknown";

      await FirebaseFirestore.instance.collection("posts").add({
        'title': title,
        'content': content,
        'author': author,
        'timestamp': Timestamp.now(),
      });

      emit(CreatePostSuccess());
    } catch (e) {
      emit(CreatePostFailure("Failed to create post"));
    }
  }
}

// ---------------- States ----------------

abstract class CreatePostState {}

class CreatePostInitial extends CreatePostState {}

class CreatePostLoading extends CreatePostState {}

class CreatePostSuccess extends CreatePostState {}

class CreatePostFailure extends CreatePostState {
  final String errorMessage;
  CreatePostFailure(this.errorMessage);
}
