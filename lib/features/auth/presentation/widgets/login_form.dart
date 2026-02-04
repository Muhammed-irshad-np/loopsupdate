import 'package:f2cflutter/shared/widgets/buttons/solid_button.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/core/constants/app_strings.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:provider/provider.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  GlobalKey<FormState> loginformkey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool checkValue = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> loginUser({bool? checkValue}) async {
    if (loginformkey.currentState!.validate()) {
      final String username = emailController.text.trim();
      final String password = passwordController.text.trim();
      await Provider.of<UserProvider>(context, listen: false)
          .login(username, password, context, checkValue: checkValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;
    return Form(
      key: loginformkey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              text: Strings.login,
              style: kfDisplayTitleExtraLargeSB.copyWith(
                  color: theme.secondaryHeaderColor,),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          SizedBox(
            width: 300,
            child: kTextInputField(
              capitalization: TextCapitalization.none,
              fillColor: theme.primaryColorLight,
              cursorColour: theme.secondaryHeaderColor,
              controller: emailController,
              keyboard: TextInputType.emailAddress,
              title: 'Enter username',
              titleStyle: kBodyTitleRS.copyWith(color: theme.cardColor),
              validator: MultiValidator(
                [RequiredValidator(errorText: 'Enter the loopsCLOUD ID')],
              ).call,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 300,
            child: kTextInputField(
              contentPadding: const EdgeInsets.only(bottom: 0.0, top: 5.0),
              prefix: const Padding(padding: EdgeInsets.only(left: 15.0)),
              isDense: true,
              capitalization: TextCapitalization.none,
              controller: passwordController,
              cursorColour: theme.secondaryHeaderColor,
              password: true,
              title: 'Enter password',
              titleStyle: kBodyTitleRS.copyWith(color: theme.cardColor),
              fillColor: theme.primaryColorLight,
              validator: RequiredValidator(
                errorText: 'Please enter Password',
              ).call,
            ),
          ),
          const SizedBox(
            height: 20,
          ),

          SizedBox(
            width: 150,
            child: Row(
              children: [
                Theme(
                  data:
                      ThemeData(unselectedWidgetColor: theme.cardColor),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: checkValue,
                      onChanged: (bool? val) {
                        setState(() {
                          checkValue = val!;
                        });
                      },
                      checkColor: theme.cardColor,
                      activeColor: Colors.transparent,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text(
                    "Remember me",
                    style:
                        TextStyle(color: theme.cardColor, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          Provider.of<UserProvider>(context, listen: true).isLoading
              ? CircularProgressIndicator(
                  strokeWidth: 1.2,
                  color: themeProvider.accentColor,
                  backgroundColor: theme.secondaryHeaderColor,
                )
              : SizedBox(
                  width: 300,
                  child: kSolidButton(
                    onPress: () async =>
                        loginUser(checkValue: checkValue),
                    title: 'Login',
                    backgroundColor: theme.secondaryHeaderColor,
                    titleStyle: kSubHeadingSB.copyWith(
                        color: themeProvider.accentColor,),
                  ),
                ),
        ],
      ),
    );
  }
}
