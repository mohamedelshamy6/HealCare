import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heal_care/features/patient_home/data/models/appointement_schedual_model.dart';
import 'package:heal_care/features/patient_home/data/repos/add_payment_repo.dart';
import 'package:heal_care/features/patient_home/data/repos/appointenent_schedual_repositorie.dart';
import 'package:heal_care/features/patient_home/data/repos/book_appointment_repository.dart';
part 'appointenent_schedual_state.dart';

class AppointenentSchedualCubit extends Cubit<AppointenentSchedualState> {
  AppointenentSchedualCubit(
    this.appointenentSchedualRepositorie,
    this.bookAppointmentRepository,
    this.addPaymentRepo,
  ) : super(AppointenentSchedualInitial());

  final AppointenentSchedualRepositorie appointenentSchedualRepositorie;
  final BookAppointmentRepository bookAppointmentRepository;
  AppointementScheduleModel? _schedule;
  String? _selectedDay;

  Future<void> fetchSchedule(String path, String doctorId) async {
    emit(AppointmentScheduleLoading());

    final result = await appointenentSchedualRepositorie
        .getAppointementSchedule(path, doctorId);

    result.fold(
      (error) => emit(AppointenentSchedualError(error)),
      (data) {
        _schedule = data;
        if (data.days.isNotEmpty) {
          _selectedDay = data.days.keys.first;
        }
        emit(AppointenentSchedualSuccess(data));
      },
    );
  }

  void selectDay(String selectedDay) {
    _selectedDay = selectedDay;
    if (_schedule != null) {
      emit(AppointenentSchedualSuccess(_schedule!));
    }
  }

  List<TimeSlot> get selectedDaySlots {
    if (_selectedDay == null || _schedule == null) {
      return [];
    }

    try {
      final slots = _schedule!.days[_selectedDay!];
      return slots ?? [];
    } catch (e) {
      log('Error getting time slots: $e');
      return [];
    }
  }

  String? _selectedTime;

  void selectTime(String time) {
    _selectedTime = time;
    if (_schedule != null) {
      emit(AppointenentSchedualSuccess(_schedule!));
    }
  }

  String? get selectedTime => _selectedTime;

  String? get selectedDay => _selectedDay;

  Future<String?> bookAppointment({
    required dynamic data,
    required String path,
  }) async {
    emit(AppointmentBookingLoading());

    final result = await bookAppointmentRepository.createAppointment(
        path: path, body: data);

    return result.fold(
      (error) {
        emit(AppointmentBookingError(error));
        return error;
      },
      (_) {
        emit(AppointmentBookingSuccess());
        return null;
      },
    );
  }

  final AddPaymentRepo addPaymentRepo;

  Future<String?> addPayment({
    required dynamic data,
    required String path,
  }) async {
    emit(AddPaymentLoading());

    final result = await addPaymentRepo.addPayment(path, data);
    return result.fold(
      (error) {
        emit(AddPaymentError(error: error));
        return error;
      },
      (response) {
        emit(AddPaymentSuccess(status: response.message.toString()));
        return null;
      },
    );
  }
}
