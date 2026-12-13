import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:heal_care/features/auth/logic/cubit/auth_cubit.dart';
import '../../../../core/errors/messages/error_messages.dart';
import '../../../../core/errors/messages/validation_error_messages.dart';
import '../../../../core/helpers/app_constants.dart';
import '../../../../core/helpers/cache_helper.dart';
import '../../../../core/helpers/helper_methods.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../widgets/auth_continue_question.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/custom_app_header.dart';
import '../../../../core/widgets/custom_button.dart';
import '../widgets/continue_with_google.dart';
import 'package:heal_care/core/helpers/user_cache_helper.dart';
import 'package:heal_care/features/auth/data/models/doctors_model.dart';
import 'package:heal_care/features/auth/data/models/patients_model.dart';

class LoginScreen extends StatelessWidget {
  final String type;
  const LoginScreen({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    TextEditingController emailController = TextEditingController();
    TextEditingController passwordController = TextEditingController();
    GlobalKey<FormState> formKey = GlobalKey<FormState>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(top: 24.h, left: 24.w, right: 24.w),
          child: SingleChildScrollView(
            child: BlocListener<AuthCubit, AuthState>(
              listener: (context, state) async {
                if (state is LoginLoading) {
                  HelperMethods.showLoadingAlertDialog(context);
                }
                if (state is LoginSuccess) {
                  Navigator.pop(context);
                  await CacheHelper().saveSecuredData(
                      key: 'accessToken',
                      value: state.loginModel!.accessToken!);
                  await CacheHelper().saveSecuredData(
                      key: 'refreshToken',
                      value: state.loginModel!.refreshToken!);

                  // Cache user data based on type
                  final actualRole =
                      state.loginModel!.user!.userMetadata!.type == 'doctor'
                          ? 'doctor'
                          : 'patient';
                  if (actualRole == 'doctor') {
                    final doctor = DoctorsModel(
                      id: state.loginModel!.user!.id,
                      name: state.loginModel!.user!.userMetadata!.name ?? '',
                      email: state.loginModel!.user!.email ?? '',
                      specialization: state
                              .loginModel!.user!.userMetadata!.specialization ??
                          '',
                      bio: state.loginModel!.user!.userMetadata!.bio ?? '',
                      address:
                          state.loginModel!.user!.userMetadata!.address ?? '',
                      experience:
                          state.loginModel!.user!.userMetadata!.experience ??
                              '',
                      education:
                          state.loginModel!.user!.userMetadata!.education ?? '',
                      gender:
                          state.loginModel!.user!.userMetadata!.gender ?? '',
                      instapayLink:
                          state.loginModel!.user!.userMetadata!.instaPayLink ??
                              '',
                    );
                    await UserCacheHelper.cacheDoctorData(doctor);
                    CacheHelper()
                        .saveData(key: 'doctorName', value: doctor.name);
                    CacheHelper().saveData(key: 'doctorId', value: doctor.id);
                    CacheHelper().saveData(key: 'doctor_Id', value: doctor.id);
                  } else {
                    final patient = PatientsModel(
                      id: state.loginModel!.user!.id,
                      name: state.loginModel!.user!.userMetadata!.name ?? '',
                      email: state.loginModel!.user!.email,
                      image: state.loginModel!.user!.userMetadata!.image ?? '',
                      age: int.tryParse(
                              state.loginModel!.user!.userMetadata!.age ??
                                  '0') ??
                          0,
                      gender:
                          state.loginModel!.user!.userMetadata!.gender ?? '',
                      bloodType:
                          state.loginModel!.user!.userMetadata!.bloodType ?? '',
                      weight: int.tryParse(
                              state.loginModel!.user!.userMetadata!.weight ??
                                  '0') ??
                          0,
                      height: int.tryParse(
                              state.loginModel!.user!.userMetadata!.height ??
                                  '0') ??
                          0,
                      address:
                          state.loginModel!.user!.userMetadata!.address ?? '',
                    );
                    UserCacheHelper.cachePatientData(patient);
                    CacheHelper()
                        .saveData(key: 'patientName', value: patient.name);
                    CacheHelper()
                        .saveData(key: 'patient_Id', value: patient.id);
                  }

                  actualRole == 'doctor'
                      ? Navigator.pushNamedAndRemoveUntil(
                          context, Routes.bottomNavBar, (route) => false,
                          arguments: 'doctor')
                      : Navigator.pushNamedAndRemoveUntil(
                          context, Routes.bottomNavBar, (route) => false,
                          arguments: 'patient');
                  CacheHelper().saveData(key: 'role', value: actualRole);
                  CacheHelper().saveData(
                      key: 'userId', value: state.loginModel!.user!.id);
                }
                if (state is LoginFailure) {
                  Navigator.pop(context);
                  HelperMethods.showCustomSnackBarError(
                      context, ErrorMessages.errorMessage(state.error));
                }
              },
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomAppHeader(
                      canBack: true,
                      horizSpace:
                          MediaQuery.sizeOf(context).width < 400 ? 46 : null,
                      title: 'Let\'s Sign In',
                    ),
                    verticalSpace(48),
                    Text(
                      'Welcome!',
                      style: AppTextStyles.poppinsBlack(30, FontWeight.w500),
                    ),
                    verticalSpace(86),
                    CustomTFF(
                      hintText: 'Email',
                      kbType: TextInputType.emailAddress,
                      validate: (email) =>
                          ValidationErrorTexts.emailValidation(email),
                      controller: emailController,
                    ),
                    verticalSpace(20),
                    CustomTFF(
                      hintText: 'Password',
                      kbType: TextInputType.visiblePassword,
                      validate: (password) =>
                          ValidationErrorTexts.loginPasswordValidation(
                              password),
                      controller: passwordController,
                    ),
                    verticalSpace(8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, Routes.forgetPassword);
                        },
                        style: const ButtonStyle(
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                          overlayColor:
                              WidgetStatePropertyAll(Colors.transparent),
                          surfaceTintColor:
                              WidgetStatePropertyAll(Colors.transparent),
                          splashFactory: NoSplash.splashFactory,
                        ),
                        child: Text(
                          'Forgot Password?',
                          style: AppTextStyles.poppinsMainColor(
                              13, FontWeight.w500),
                        ),
                      ),
                    ),
                    verticalSpace(72),
                    CustomButton(
                      buttonAction: () {
                        if (formKey.currentState!.validate()) {
                          context.read<AuthCubit>().login(
                              '${AppConstants.baseAuthUrl}token', {
                            "email": emailController.text,
                            "password": passwordController.text
                          });
                        }
                      },
                      buttonText: 'Sign In',
                      height: 50.h,
                      borderRadius: 10,
                      textStyle:
                          AppTextStyles.poppinsWhite(15, FontWeight.w500),
                    ),
                    verticalSpace(16),
                    AuthContinueQuestion(
                      label: 'Don\'t have an account?',
                      action: 'Sign Up',
                      route: Routes.signUpScreen,
                      type: type,
                    ),
                    verticalSpace(32),
                    ContinueWithGoogle(),
                    verticalSpace(24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
