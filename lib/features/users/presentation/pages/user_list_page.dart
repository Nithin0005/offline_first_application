import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mybookingmv/injection_container.dart';
import 'package:mybookingmv/features/users/presentation/bloc/user_bloc.dart';
import 'package:mybookingmv/features/users/domain/usecases/get_users.dart';
import 'package:mybookingmv/features/users/domain/repositories/user_repository.dart';
import 'package:mybookingmv/core/utils/constants.dart';
import 'package:mybookingmv/features/movies/presentation/pages/movie_list_page.dart';



class UserListPage extends StatelessWidget {
  const UserListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserBloc(getUsersUseCase: sl<GetUsersUseCase>())..add(FetchUsersEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('User List'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddUserDialog(context),
            )
          ],
        ),
        body: const UserListBody(),
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final nameController = TextEditingController();
    final jobController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add User'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: jobController, decoration: const InputDecoration(labelText: 'Job')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                final result = await sl<UserRepository>().addUserOffline(
                  nameController.text,
                  jobController.text,
                );
                result.fold(
                  (failure) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message))),
                  (_) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User added/queued for sync')));
                    Navigator.pop(dialogContext);
                  },
                );
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}

class UserListBody extends StatefulWidget {
  const UserListBody({super.key});

  @override
  State<UserListBody> createState() => _UserListBodyState();
}

class _UserListBodyState extends State<UserListBody> {
  final scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent * 0.9) {
        context.read<UserBloc>().add(LoadMoreUsersEvent());
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading && state.isFirstFetch) {
          return const Center(child: CircularProgressIndicator());
        }

        List users = [];
        bool isLoadingMore = false;
        bool hasReachedMax = false;

        if (state is UserLoaded) {
          users = state.users;
          hasReachedMax = state.hasReachedMax;
        } else if (state is UserLoading) {
          users = state.oldUsers;
          isLoadingMore = true;
        } else if (state is UserError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(state.message, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<UserBloc>().add(FetchUsersEvent(isRefresh: true)),
                  child: const Text('Retry'),
                )
              ],
            ),
          );
        }

        if (users.isEmpty && !isLoadingMore) {
          return const Center(child: Text('No users found'));
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<UserBloc>().add(FetchUsersEvent(isRefresh: true));
          },
          child: ListView.builder(
            controller: scrollController,
            itemCount: users.length + (isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index < users.length) {
                final user = users[index];

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: CachedNetworkImageProvider(user.avatar),
                  ),
                  title: Text('${user.firstName} ${user.lastName}'),
                  subtitle: Text(user.email),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovieListPage(userId: user.id),
                      ),
                    );
                  },
                );
              } else {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
            },
          )
        );
      },
    );
  }
}
