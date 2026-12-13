import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:heal_care/core/dependency_injection/dependency_injection.dart';
import 'package:heal_care/core/helpers/app_constants.dart';
import 'package:heal_care/core/helpers/cache_helper.dart';
import 'package:heal_care/core/helpers/helper_methods.dart';
import 'package:heal_care/core/helpers/spacing.dart';
import 'package:heal_care/core/networking/supabase_web_socket_services.dart';
import 'package:heal_care/core/routing/routes.dart';
import 'package:heal_care/core/theme/app_text_styles.dart';
import 'package:heal_care/core/utils/payment_method_type.dart';
import 'package:heal_care/core/widgets/custom_app_header.dart';
import 'package:heal_care/core/widgets/custom_button.dart';
import 'package:heal_care/features/auth/data/models/doctors_model.dart';
import 'package:heal_care/features/auth/logic/cubit/doctors_cubit.dart';
import 'package:heal_care/features/auth/logic/cubit/patients_cubit.dart';
import 'package:heal_care/features/chat/data/repos/create_conversition_repository.dart';
import 'package:heal_care/features/chat/data/repos/get_all_messages_for_aspecific_conversation_repo.dart';
import 'package:heal_care/features/chat/data/repos/get_conversation_repo.dart';
import 'package:heal_care/features/chat/data/repos/send_message_in_conversation.dart';
import 'package:heal_care/features/chat/logic/cubit/chat_cubit.dart';
import 'package:heal_care/features/patient_home/logic/cubit/appointenent_schedual_cubit.dart';
import 'package:heal_care/features/patient_home/view/widgets/payment_header.dart';
import 'package:heal_care/features/patient_home/view/widgets/payment_method.dart';
import 'package:heal_care/features/patient_home/view/widgets/schedule_date.dart';
import 'package:heal_care/features/patient_home/view/widgets/summary_section.dart';

class BookingPayment extends StatefulWidget {
  final Map<String, dynamic> data;
  final String? instaPayLink;

  const BookingPayment({super.key, required this.data, this.instaPayLink});

  @override
  State<BookingPayment> createState() => _BookingPaymentState();
}

class _BookingPaymentState extends State<BookingPayment> {
  PaymentMethodType? selectedMethod;
  bool isLoading = false;

  late AppointenentSchedualCubit appointmentCubit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    appointmentCubit = context.read<AppointenentSchedualCubit>();
  }

  Future<void> makePayment() async {
    if (isLoading) return;

    final DoctorsModel doctor = widget.data['doctor'];
    final String date = widget.data['appointment_date'];
    final String time = widget.data['appointment_time'];

    final String patientId =
        (CacheHelper().getData(key: 'patient_Id').toString());
    final String? userId = CacheHelper().getData(key: 'userId');

    String? patientIdCheck() {
      if (patientId.isNotEmpty && patientId != "null") {
        return patientId;
      } else if (userId != null && userId.isNotEmpty && userId != "null") {
        return userId;
      }
      return null;
    }

    final String? finalPatientId = patientIdCheck();

    // Validate patient ID before proceeding
    if (finalPatientId == null) {
      HelperMethods.showCustomSnackBarError(
          context, "Patient ID not found. Please log in again.");
      return;
    }

    final appointmentData = {
      "doctor_id": doctor.id,
      "patient_id": finalPatientId,
      "appointment_date": date,
      "appointment_time": time,
    };
    log("Appointment Data: $appointmentData");

    if (selectedMethod == null) {
      HelperMethods.showCustomSnackBarError(
          context, "Please select a payment method");
      return;
    }

    setState(() => isLoading = true);
    try {
      final bookingError = await appointmentCubit.bookAppointment(
        data: appointmentData,
        path: "${AppConstants.baseRestUrl}appointments",
      );
      if (bookingError != null) {
        throw Exception(bookingError);
      }

      final paymentError = await appointmentCubit.addPayment(
        data: {
          "doctor": doctor.id,
          "patient": finalPatientId,
          "price": "200",
          "payment_status": "success",
        },
        path: "${AppConstants.baseRestUrl}rpc/add_payment_history",
      );
      if (paymentError != null) {
        throw Exception(paymentError);
      }

      if (!mounted) return;
      await context.read<ChatCubit>().createConversation(
            doctorId: doctor.id ?? '',
            patientId: finalPatientId,
          );

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.paymentSuccess,
        (route) => false,
        arguments: doctor,
      );
      HelperMethods.showCustomSnackBarSuccess(
          context, 'Test payment completed successfully!');
    } catch (e) {
      log("Test payment error: $e");
      if (mounted) {
        HelperMethods.showCustomSnackBarError(
            context, 'Could not complete the booking. Please try again.');
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.data['doctor'] as DoctorsModel;

    return BlocProvider(
      create: (context) => ChatCubit(
        DependencyInjection.getIt<CreateConversitionRepository>(),
        DependencyInjection.getIt<GetConversationRepo>(),
        DependencyInjection.getIt<GetAllMessagesForAspecificConversationRepo>(),
        DependencyInjection.getIt<SendMessageInConversation>(),
        context.read<DoctorsCubit>(),
        context.read<PatientsCubit>(),
        DependencyInjection.getIt<SupabaseWebSocketService>(),
      ),
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                CustomAppHeader(
                  horizSpace: MediaQuery.sizeOf(context).width < 400 ? 24 : 40,
                  canBack: true,
                  title: 'Booking Payment',
                ),
                verticalSpace(24),
                PaymentHeader(doctorsModel: doctor),
                verticalSpace(24),
                ScheduleDate(
                  appointmentDate: widget.data['appointment_date'],
                  appointmentTime: widget.data['appointment_time'],
                ),
                verticalSpace(24),
                PaymentMethod(
                  selectedMethod: selectedMethod,
                  onChanged: (method) {
                    setState(() {
                      selectedMethod = method;
                    });
                  },
                ),
                verticalSpace(24),
                SummarySection(),
                verticalSpace(24),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: CustomButton(
                    buttonAction: isLoading ? () {} : makePayment,
                    buttonText: isLoading ? 'Processing...' : 'Pay Now',
                    borderRadius: 12.r,
                    textStyle: AppTextStyles.poppinsWhite(16, FontWeight.w500),
                    height: 48.h,
                  ),
                ),
                verticalSpace(24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
