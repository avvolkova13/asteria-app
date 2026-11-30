import 'package:asteria_app/core/ui_kit/widgets/modal_glass_surface.dart';
import 'package:asteria_app/core/ui_kit/widgets/asteria_entrance.dart';
import 'package:asteria_app/features/scenarios/first_session.dart';
import 'package:go_router/go_router.dart';
import 'package:asteria_app/app/data/models/user/user_model.dart';
import 'package:asteria_app/core/extensions/build_context_extensions.dart';
import 'package:asteria_app/core/localization/locale_formatters.dart';
import 'package:asteria_app/features/auth/localization/auth_localization_contract.dart';
import 'package:asteria_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:asteria_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:asteria_app/features/auth/domain/models/auth_identity.dart';
import 'package:asteria_app/features/auth/presentation/widgets/bottom_button_widget.dart';
import 'package:asteria_app/features/auth/presentation/widgets/data_entry_section_widget.dart';
import 'package:asteria_app/features/auth/presentation/widgets/auth_flow_widgets.dart';
import 'package:asteria_app/features/auth/presentation/widgets/date_picker_bottom_sheet.dart';
import 'package:asteria_app/features/auth/presentation/widgets/title_section_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonalInfoInputScreen extends StatefulWidget {
  final AuthIdentity identity;
  final AuthLocalizationContract authLocalization;

  const PersonalInfoInputScreen({
    super.key,
    required this.identity,
    required this.authLocalization,
  });

  @override
  State<PersonalInfoInputScreen> createState() =>
      _PersonalInfoInputScreenState();
}

class _PersonalInfoInputScreenState extends State<PersonalInfoInputScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  final GlobalKey _submitSection = GlobalKey();

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().initializeUser(widget.identity);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  void _showDatePicker() {
    showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: ModalGlassTokens.barrier,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return DateTimePickerBottomSheet(
          key: ObjectKey('date_picker'),
          mode: CupertinoDatePickerMode.date,
          initialDate: DateTime(2000, 1, 1),
          minimumDate: DateTime(1900, 1, 1),
          maximumDate: DateTime.now(),
          title: widget.authLocalization.birthDatePickerTitle(context),
          onDateChanged: (DateTime newDate) {
            context.read<AuthCubit>().updateUserBirthDate(newDate);
          },
        );
      },
    );
  }

  void _showTimePicker() {
    showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: ModalGlassTokens.barrier,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return DateTimePickerBottomSheet(
          key: ObjectKey('time_picker'),
          mode: CupertinoDatePickerMode.time,
          initialDate: DateTime(0, 0, 0, 12, 0),
          title: widget.authLocalization.birthTimePickerTitle(context),
          use24hFormat: LocaleFormatters.uses24HourFormat(context),
          onDateChanged: (DateTime newDate) {},
          onTimeChanged: (TimeOfDay newTime) {
            context.read<AuthCubit>().updateUserBirthTime(
              birthTime: DateTime(0, 0, 0, newTime.hour, newTime.minute),
              isTimeUnknown: false,
            );
          },
        );
      },
    );
  }

  void _onTimeOptionChanged(TimeOfDayEnum option) {
    DateTime birthTime;

    if (option == TimeOfDayEnum.morning) {
      birthTime = DateTime(0, 0, 0, 12, 0);
    } else {
      birthTime = DateTime(0, 0, 0, 0, 0);
    }

    context.read<AuthCubit>().updateUserBirthTime(
      birthTime: birthTime,
      isTimeUnknown: true,
      timeOption: option,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is UserSaved) {
          context.go(FirstSession.path);
        } else if (state is UserSaveError) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final section = _submitSection.currentContext;
            if (section == null ||
                context.read<AuthCubit>().state is! UserSaveError) {
              return;
            }
            Scrollable.ensureVisible(
              section,
              alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
            );
          });
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        buildWhen: (previous, current) => current is! UserSaveError,
        builder: (context, state) {
          UserModel? currentUser;
          bool isFormValid = false;
          bool isTimeUnknown = false;

          if (state is UserInitialized) {
            currentUser = state.user;
            isFormValid = state.isFormValid;
            isTimeUnknown = state.isTimeUnknown;
          } else if (state is UserUpdated) {
            currentUser = state.user;
            isFormValid = state.isFormValid;
            isTimeUnknown = state.isTimeUnknown;
          }

          if (currentUser != null) {
            if (_nameController.text != (currentUser.name ?? '')) {
              _nameController.text = currentUser.name ?? '';
            }
            if (_placeController.text !=
                (currentUser.personalInfo?.birthPlace?.location ?? '')) {
              _placeController.text =
                  currentUser.personalInfo?.birthPlace?.location ?? '';
            }
          }

          return AuthFlowScaffold(
            tabletFormHeight: 790,
            background: const AuthSilkBackground(),
            child: SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 24),
                            const TitleSectionWidget(),
                            const SizedBox(height: 24),
                            DataEntrySectionWidget(
                              currentUser: currentUser,
                              isTimeUnknown: isTimeUnknown,
                              nameController: _nameController,
                              placeController: _placeController,
                              onShowDatePicker: _showDatePicker,
                              onShowTimePicker: _showTimePicker,
                              onTimeOptionChanged: _onTimeOptionChanged,
                              authLocalization: widget.authLocalization,
                            ),
                            const SizedBox(height: 24),
                            BlocSelector<AuthCubit, AuthState, AuthErrorCode?>(
                              selector: (state) =>
                                  state is UserSaveError ? state.code : null,
                              builder: (context, error) => Column(
                                key: _submitSection,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (error != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: Semantics(
                                        liveRegion: true,
                                        child: Text(
                                          _authErrorMessage(context, error),
                                          style: context
                                              .textTheme
                                              .inverseUrbanistRegular16,
                                        ),
                                      ),
                                    ),
                                  BottomButtonWidget(
                                    isFormValid: isFormValid,
                                    isLoading: false,
                                    text: error == null
                                        ? widget.authLocalization
                                              .saveButtonText(context)
                                        : context.l10n.retry,
                                    loadingText: widget.authLocalization
                                        .saveButtonLoadingText(context),
                                    onPressed: () {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      context.read<AuthCubit>().saveUser();
                                    },
                                  ).withEntrance(),
                                  const SizedBox(height: 40),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

String _authErrorMessage(BuildContext context, AuthErrorCode code) {
  return switch (code) {
    AuthErrorCode.userNotInitialized => context.l10n.authUserNotInitialized,
    AuthErrorCode.saveUser => context.l10n.authSaveUserError,
  };
}
