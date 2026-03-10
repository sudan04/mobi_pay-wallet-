import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobi_pay/dto/user_dto.dart';
import 'package:mobi_pay/features/auth/bloc/auth_bloc.dart';
import 'package:mobi_pay/features/auth/screens/login_page.dart';
import 'package:mobi_pay/features/profile/repository/user_details_repository.dart';
import 'package:mobi_pay/features/profile/widgets/change_password_dialog.dart';
import 'package:mobi_pay/features/profile/widgets/profile_header.dart';
import 'package:mobi_pay/features/profile/widgets/section_title.dart';
import 'package:mobi_pay/features/profile/widgets/settings_tile.dart';
import 'package:mobi_pay/features/profile/widgets/signout_button.dart';
import 'package:mobi_pay/features/profile/widgets/user_info_tile.dart';
import 'package:mobi_pay/helpers/bottom_nav_helper.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';
import 'package:mobi_pay/network/user_details_api_client.dart';
import 'package:mobi_pay/shared/widgets/app_bottom_nav.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final JwtStorage storage = JwtStorage();
  final UserDetailsRepository repository = UserDetailsRepository(
    userDetailsApiClient: UserDetailsApiClient(),
  );

  UserDto? user;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final token = await storage.getToken();
    if (token == null) {
      setState(() => loading = false);
      return;
    }

    try {
      final data = await repository.userDetails(token);
      setState(() {
        user = data;
        loading = false;
      });
    } catch (_) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Failed to load profile")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Profile", style: TextStyle(fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        centerTitle: true,
        actions: [
          BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthInitial) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: IconButton(
                onPressed: () => context.read<AuthBloc>().add(LogoutRequested()),
                icon: Icon(Icons.logout, color: Colors.red,),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ProfileHeader(user: user!),

            const SizedBox(height: 16),

            Center(
              child: UserInfoTile(icon: Icons.phone, value: user!.phoneNumber),
            ),
            Center(
              child: UserInfoTile(icon: Icons.email, value: user!.email),
            ),
            Center(
              child: UserInfoTile(
                icon: Icons.calendar_today,
                value: "Joined ${user!.createdAt.substring(0, 10)}",
              ),
            ),

            const SizedBox(height: 24),
            const SectionTitle(title: "ACCOUNT SETTINGS"),

            const SizedBox(height: 12),
            SettingsTile(
              icon: Icons.lock_outline,
              title: "Change Password",
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => ChangePasswordDialog(repository: repository),
                );
              },
            ),

            const SizedBox(height: 24),

            BlocListener<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is AuthInitial) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                  );
                }
              },
              child: SignOutButton(
                onPressed: () async {
                  await storage.removeToken();
                  if (!context.mounted) return;
                  context.read<AuthBloc>().add(LogoutRequested());
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 3,
        onChanged: (i) {
          BottomNavHelper.handleBottomNavTap(
            context: context,
            currentIndex: 3,
            tappedIndex: i,
          );
        },
      ),
    );
  }
}
