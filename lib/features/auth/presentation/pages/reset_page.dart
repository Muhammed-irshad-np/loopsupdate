import 'dart:convert';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/features/auth/data/models/message_model.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';

import 'package:f2cflutter/shared/widgets/buttons/solid_button.dart';
import 'package:f2cflutter/shared/widgets/misc/countdown_widget.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/utils/random_number.dart';
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/shared/services/snackbar_service.dart';

class ResetPage extends StatefulWidget {
  const ResetPage({super.key});

  @override
  State<ResetPage> createState() => _ResetPageState();
}

class _ResetPageState extends State<ResetPage> with TickerProviderStateMixin {

  final FlutterSecureStorage storage = const FlutterSecureStorage();
  final NavigationService navigation = NavigationService();

  GlobalKey<FormState> formkey = GlobalKey<FormState>();
  GlobalKey<FormState> formkey2 = GlobalKey<FormState>();

  TextEditingController loopsController = TextEditingController();
  TextEditingController codeController = TextEditingController();

  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  AnimationController? _controller;

  bool isLoading = false;
  String code = '';
  String title = 'Send loopsCODE';
  String? email;
  int check = 1;
  int countDown = 290;
  bool verified = false;

  Future<void> checkUser() async {
    if (formkey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });
      final String id = loopsController.text.trim();
      final Response res = await Provider.of<UserProvider>(context, listen: false)
          .resetPassword(id, check, context, code: '');
      if (!mounted) return;
      final data = jsonDecode(res.body) as List;
      final MessageModel message = MessageModel.fromJson(data[0] as Map<String, dynamic>);
      if (message.messageId == "2") {
        setState(() {
          isLoading = false;
        });
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: message.message,
          duration: const Duration(seconds: 2),
          );
        return;
      }
      if (message.messageId == "1") {
        setState(() {
          email = message.name as String?;
        });
      }
      return setCode();
    }
  }

  Future<void> setCode() async {
    setState(() {
      check = 2;
    });
    final String generated = generate6digit();
    final String id = loopsController.text.trim();
    final Response res = await Provider.of<UserProvider>(context, listen: false)
        .resetPassword(id, check, context, code: generated);
    if (!mounted) return;
    final data = jsonDecode(res.body) as List;
    final MessageModel message = MessageModel.fromJson(data[0] as Map<String, dynamic>);
    if (message.messageId == "1") {
      if (!mounted) return;
      await Provider.of<UserProvider>(context, listen: false)
          .sendEmail(email!, 1, context, code: generated);
      if (!mounted) return;
      if (mounted) {
        setState(() {
          title = 'SUBMIT';
          check = 3;
          countDown = 290;
          code = generated;
          isLoading = false;
        });
        _controller?.forward().whenComplete(() {
          if (mounted) {
            setState(() {
              countDown = 0;
            });
          }
        },);
      }
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.green,
        message: 'loopsCODE has been sent to registered email address',
        duration: const Duration(milliseconds: 2000),
        );
      return;
    }
  }

  Future<void> resendCode() async {
    final String generated = generate6digit();

    final String id = loopsController.text.trim();
    final Response res = await Provider.of<UserProvider>(context, listen: false)
        .resetPassword(id, 2, context, code: generated);
    if (!mounted) return;
    final data = jsonDecode(res.body) as List;
    final MessageModel message = MessageModel.fromJson(data[0] as Map<String, dynamic>);
    if (message.messageId == "1") {
      if (!mounted) return;
      await Provider.of<UserProvider>(context, listen: false)
          .sendEmail(email!, 1, context, code: generated);
      if (!mounted) return;
      _controller?.reset();
      setState(() {
        check = 3;
        countDown = 290;
        code = generated;
      });
      _controller?.forward().whenComplete(() {
        if (mounted) {
          setState(() {
            countDown = 0;
          });
        }
      },);
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.green,
        message: 'loopsCODE has been sent to registered email address',
        duration: const Duration(milliseconds: 2000),
        );
      return;
    }
  }

  Future<void> validateCode() async {
    setState(() {
      isLoading = true;
    });
    final String id = loopsController.text.trim();
    final String localCode = codeController.text.trim();

    final Response res = await Provider.of<UserProvider>(context, listen: false)
        .resetPassword(id, check, context, code: localCode);
    if (!mounted) return;
    final data = jsonDecode(res.body) as List;
    final MessageModel message = MessageModel.fromJson(data[0] as Map<String, dynamic>);
    if (message.messageId == "2") {
      setState(() {
        isLoading = false;
      });
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: message.message,
        duration: const Duration(milliseconds: 2000),
        );
      return;
    }
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.green,
      message: 'loopsCODE verified successfuly',
      duration: const Duration(milliseconds: 2000),
      );
    return setState(() {
      check = 4;
      verified = true;
      isLoading = false;
    });
  }

  Future<void> updatePassword() async {
    if (formkey2.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });
      final String id = loopsController.text.trim();
      final String password = passwordController.text.trim();
      final Response res = await Provider.of<UserProvider>(context, listen: false)
          .resetPassword(id, check, context, code: password);
      if (!mounted) return;
      final data = jsonDecode(res.body) as List;
      final MessageModel message = MessageModel.fromJson(data[0] as Map<String, dynamic>);
      if (message.messageId == "2") {
        setState(() {
          isLoading = false;
        });
        SnackbarService.showSnackbar(
          message: message.message ?? '',
          duration: const Duration(milliseconds: 2000),
        );
        return;
      }
      if (!mounted) return;
      await Provider.of<UserProvider>(context, listen: false).sendEmail(
        message.name as String,
        4,
        context,
      );
      if (!mounted) return;
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.green,
        message: 'Password Updated Successfuly, Login with new credentials',
        duration: const Duration(milliseconds: 2000),
        );
      setState(() {
        isLoading = false;
      });
      return navigation.pop();
    }
  }

  void changelooopsID() {
    _controller?.reset();
    loopsController.clear();
    setState(() {
      check = 1;
      verified = false;
      code = '';
      countDown = 290;
      title = 'Send loopsCODE';
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        seconds: countDown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Scaffold(
      backgroundColor: kWhite,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: kWhite,
        elevation: 0,
        leadingWidth: 100,
        leading: Padding(
          padding: const EdgeInsets.all(13.0),
          child: Image.asset(
            'assets/images/loop.png',
            width: 100,
            height: 60,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.close_rounded,
              color: themeProvider.primaryColor,
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: ConstrainedBox(
            constraints: const BoxConstraints(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            text: 'loops',
                            style: kSubHeadingR,
                            children: <TextSpan>[
                              TextSpan(text: 'CLOUD', style: kSubHeadingB),
                            ],
                          ),
                        ),
                        RichText(
                          text: const TextSpan(
                            text: "PASSWORD",
                            style: kSubHeadingB,
                            children: <TextSpan>[
                              TextSpan(text: '  RESET', style: kSubHeadingB),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(
                  height: 30,
                  thickness: 1,
                  endIndent: 120,
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 500),
                  crossFadeState: verified == false
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  firstChild: Form(
                    key: formkey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        kTextInputField(
                          autoFocus: true,
                          enabled: check == 1 ? true : false,
                          prefix: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: SvgPicture.asset(
                              'assets/svg/user.svg',
                              height: 18,
                              width: 18,
                              colorFilter: ColorFilter.mode(themeProvider.primaryColor, BlendMode.srcIn),
                            ),
                          ),
                          capitalization: TextCapitalization.none,
                          controller: loopsController,
                          keyboard: TextInputType.emailAddress,
                          title: 'Enter loopsID',
                          titleStyle: kBodyTitleR.copyWith(color: kGrey),
                          fillColor: kWhite,
                          validator: MultiValidator(
                            [
                              RequiredValidator(
                                  errorText: 'Please enter loopsClOUD ID',),
                            ],
                          ).call,
                        ),
                        Visibility(
                          visible: check == 3,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              kTextInputField(
                                autoFocus: true,
                                prefix: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10,),
                                  child: SvgPicture.asset(
                                    'assets/svg/lock-alt.svg',
                                    height: 18,
                                    width: 18,
                                    colorFilter: ColorFilter.mode(themeProvider.primaryColor, BlendMode.srcIn),
                                  ),
                                ),
                                capitalization: TextCapitalization.none,
                                controller: codeController,
                                keyboard: TextInputType.number,
                                title: 'Enter loopsCODE',
                                suffix: Visibility(
                                  visible: countDown != 0,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 8.0),
                                    child: Countdown(
                                        animation: StepTween(
                                      begin: countDown,
                                      end: 0,
                                    ).animate(_controller!),),
                                  ),
                                ),
                                maxLength: 6,
                                titleStyle: kBodyTitleR.copyWith(color: kGrey),
                                fillColor: kWhite,
                                validator: MultiValidator(
                                  [
                                    RequiredValidator(
                                        errorText:
                                            'Please enter loopsCODE code',),
                                  ],
                                ).call,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      minimumSize: Size.zero,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 4,),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () => changelooopsID(),
                                    child: Text(
                                      'Change loopsID',
                                      style: kSmallTitleR.copyWith(
                                          color: Colors.red[800],),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      minimumSize: Size.zero,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 4,),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: countDown == 0
                                        ? () => resendCode()
                                        : null,
                                    child: const Text('Resend'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        kSolidButton(
                          loading: isLoading,
                          onPress: () =>
                              check == 3 ? validateCode() : checkUser(),
                          title: title,
                          backgroundColor: themeProvider.primaryColor,
                          titleStyle: kSubHeadingSB.copyWith(color: kWhite),
                        ),
                        const SizedBox(
                          height: 100,
                        ),
                      ],
                    ),
                  ),
                  secondChild: Form(
                    key: formkey2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        kTextInputField(
                          password: true,
                          prefix: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: SvgPicture.asset(
                              'assets/svg/lock.svg',
                              height: 18,
                              width: 18,
                            ),
                          ),
                          capitalization: TextCapitalization.none,
                          controller: passwordController,
                          keyboard: TextInputType.visiblePassword,
                          title: 'Enter new password',
                          titleStyle: kBodyTitleR.copyWith(color: kGrey),
                          fillColor: kWhite,
                          validator: MultiValidator(
                            [
                              RequiredValidator(
                                  errorText: 'Please enter new password',),
                            ],
                          ).call,
                        ),
                        kTextInputField(
                            password: true,
                            prefix: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: SvgPicture.asset(
                                'assets/svg/lock.svg',
                                height: 18,
                                width: 18,
                              ),
                            ),
                            capitalization: TextCapitalization.none,
                            controller: confirmPasswordController,
                            keyboard: TextInputType.text,
                            title: 'Confirm new password',
                            titleStyle: kBodyTitleR.copyWith(color: kGrey),
                            fillColor: kWhite,
                            validator: (String? val) {
                              if (val == null || val.isEmpty) {
                                return 'Please enter confirm password';
                              }
                              if (val != passwordController.text) {
                                return 'Confirm password does not match with new pasword';
                              }
                              return null;
                            },),
                        const SizedBox(
                          height: 20,
                        ),
                        kSolidButton(
                          loading: isLoading,
                          onPress: () => updatePassword(),
                          title: 'Reset',
                          backgroundColor: themeProvider.primaryColor,
                          titleStyle: kSubHeadingSB.copyWith(color: kWhite),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
