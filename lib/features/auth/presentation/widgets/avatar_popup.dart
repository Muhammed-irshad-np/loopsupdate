
import 'package:f2cflutter/features/auth/auth.dart' show Avatars;
import 'package:f2cflutter/features/auth/auth.dart' show AvatarProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:flutter/material.dart';

import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

Widget avatarPopup(Avatars avatar, BuildContext context, StateSetter state) {
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
  final TextEditingController passwordController =
      TextEditingController(); // Added controller

  return Provider.of<AvatarProvider>(context, listen: false).isAvatarLoading ==
          false
      ? SizedBox(

          height: MediaQuery.of(context).size.height,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: themeProvider.secondaryHeaderColor,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        "Enter Your Password", // Changed text
                        style: TextStyle(
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      SizedBox(
                        width: 300,
                        child: TextField(
                          controller: passwordController,
                          obscureText: true,
                          autofocus: true,
                          style: TextStyle(
                              color: themeProvider.secondaryHeaderColor,),
                          decoration: InputDecoration(
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: themeProvider.secondaryHeaderColor,),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: themeProvider.secondaryHeaderColor,),
                            ),
                            hintText: 'Password',
                            hintStyle: TextStyle(
                                color: themeProvider.secondaryHeaderColor
                                    .withValues(alpha: 0.5),),
                            suffixIcon: IconButton(
                              icon: Icon(Icons.arrow_forward,
                                  color: themeProvider.secondaryHeaderColor,),
                              onPressed: () async {
                                context
                                    .read<AvatarProvider>()
                                    .changeLoaderOnAvatar(status: true);
                                try {
                                  await Provider.of<UserProvider>(context,
                                          listen: false,)
                                      .login(avatar.userId!,
                                          passwordController.text, context,
                                          fromAvatar: true,);
                                  if (context.mounted) {
                                    state(() {});
                                    FocusScope.of(context)
                                        .requestFocus(FocusNode());
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    context
                                        .read<AvatarProvider>()
                                        .changeLoaderOnAvatar(status: false);
                                  }
                                }
                              },
                            ),
                          ),
                          onSubmitted: (value) async {
                            context
                                .read<AvatarProvider>()
                                .changeLoaderOnAvatar(status: true);
                            try {
                              await Provider.of<UserProvider>(context,
                                      listen: false,)
                                  .login(avatar.userId!, value, context,
                                      fromAvatar: true,);
                              if (context.mounted) {
                                state(() {});
                                FocusScope.of(context).requestFocus(FocusNode());
                              }
                            } catch (e) {
                              if (context.mounted) {
                                context
                                    .read<AvatarProvider>()
                                    .changeLoaderOnAvatar(status: false);
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        )
      : Center(
          child: SpinKitDualRing(
          color: themeProvider.secondaryHeaderColor,
          size: 50,
        ),);
}
