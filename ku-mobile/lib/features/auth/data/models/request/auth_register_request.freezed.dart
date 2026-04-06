// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_register_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$AuthRegisterRequest {
  String get email => throw _privateConstructorUsedError;
  String get password => throw _privateConstructorUsedError;
  String get firstName => throw _privateConstructorUsedError;
  String get lastName => throw _privateConstructorUsedError;
  DateTime get dob => throw _privateConstructorUsedError;
  String get gender => throw _privateConstructorUsedError;
  String get phoneNumber => throw _privateConstructorUsedError;
  String? get profileImagePath => throw _privateConstructorUsedError;

  /// Create a copy of AuthRegisterRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthRegisterRequestCopyWith<AuthRegisterRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthRegisterRequestCopyWith<$Res> {
  factory $AuthRegisterRequestCopyWith(
    AuthRegisterRequest value,
    $Res Function(AuthRegisterRequest) then,
  ) = _$AuthRegisterRequestCopyWithImpl<$Res, AuthRegisterRequest>;
  @useResult
  $Res call({
    String email,
    String password,
    String firstName,
    String lastName,
    DateTime dob,
    String gender,
    String phoneNumber,
    String? profileImagePath,
  });
}

/// @nodoc
class _$AuthRegisterRequestCopyWithImpl<$Res, $Val extends AuthRegisterRequest>
    implements $AuthRegisterRequestCopyWith<$Res> {
  _$AuthRegisterRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthRegisterRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? email = null,
    Object? password = null,
    Object? firstName = null,
    Object? lastName = null,
    Object? dob = null,
    Object? gender = null,
    Object? phoneNumber = null,
    Object? profileImagePath = freezed,
  }) {
    return _then(
      _value.copyWith(
            email: null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String,
            password: null == password
                ? _value.password
                : password // ignore: cast_nullable_to_non_nullable
                      as String,
            firstName: null == firstName
                ? _value.firstName
                : firstName // ignore: cast_nullable_to_non_nullable
                      as String,
            lastName: null == lastName
                ? _value.lastName
                : lastName // ignore: cast_nullable_to_non_nullable
                      as String,
            dob: null == dob
                ? _value.dob
                : dob // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            gender: null == gender
                ? _value.gender
                : gender // ignore: cast_nullable_to_non_nullable
                      as String,
            phoneNumber: null == phoneNumber
                ? _value.phoneNumber
                : phoneNumber // ignore: cast_nullable_to_non_nullable
                      as String,
            profileImagePath: freezed == profileImagePath
                ? _value.profileImagePath
                : profileImagePath // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AuthRegisterRequestImplCopyWith<$Res>
    implements $AuthRegisterRequestCopyWith<$Res> {
  factory _$$AuthRegisterRequestImplCopyWith(
    _$AuthRegisterRequestImpl value,
    $Res Function(_$AuthRegisterRequestImpl) then,
  ) = __$$AuthRegisterRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String email,
    String password,
    String firstName,
    String lastName,
    DateTime dob,
    String gender,
    String phoneNumber,
    String? profileImagePath,
  });
}

/// @nodoc
class __$$AuthRegisterRequestImplCopyWithImpl<$Res>
    extends _$AuthRegisterRequestCopyWithImpl<$Res, _$AuthRegisterRequestImpl>
    implements _$$AuthRegisterRequestImplCopyWith<$Res> {
  __$$AuthRegisterRequestImplCopyWithImpl(
    _$AuthRegisterRequestImpl _value,
    $Res Function(_$AuthRegisterRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AuthRegisterRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? email = null,
    Object? password = null,
    Object? firstName = null,
    Object? lastName = null,
    Object? dob = null,
    Object? gender = null,
    Object? phoneNumber = null,
    Object? profileImagePath = freezed,
  }) {
    return _then(
      _$AuthRegisterRequestImpl(
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        password: null == password
            ? _value.password
            : password // ignore: cast_nullable_to_non_nullable
                  as String,
        firstName: null == firstName
            ? _value.firstName
            : firstName // ignore: cast_nullable_to_non_nullable
                  as String,
        lastName: null == lastName
            ? _value.lastName
            : lastName // ignore: cast_nullable_to_non_nullable
                  as String,
        dob: null == dob
            ? _value.dob
            : dob // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        gender: null == gender
            ? _value.gender
            : gender // ignore: cast_nullable_to_non_nullable
                  as String,
        phoneNumber: null == phoneNumber
            ? _value.phoneNumber
            : phoneNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        profileImagePath: freezed == profileImagePath
            ? _value.profileImagePath
            : profileImagePath // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$AuthRegisterRequestImpl extends _AuthRegisterRequest {
  const _$AuthRegisterRequestImpl({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.gender,
    required this.phoneNumber,
    this.profileImagePath,
  }) : super._();

  @override
  final String email;
  @override
  final String password;
  @override
  final String firstName;
  @override
  final String lastName;
  @override
  final DateTime dob;
  @override
  final String gender;
  @override
  final String phoneNumber;
  @override
  final String? profileImagePath;

  @override
  String toString() {
    return 'AuthRegisterRequest(email: $email, password: $password, firstName: $firstName, lastName: $lastName, dob: $dob, gender: $gender, phoneNumber: $phoneNumber, profileImagePath: $profileImagePath)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthRegisterRequestImpl &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.password, password) ||
                other.password == password) &&
            (identical(other.firstName, firstName) ||
                other.firstName == firstName) &&
            (identical(other.lastName, lastName) ||
                other.lastName == lastName) &&
            (identical(other.dob, dob) || other.dob == dob) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.profileImagePath, profileImagePath) ||
                other.profileImagePath == profileImagePath));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    email,
    password,
    firstName,
    lastName,
    dob,
    gender,
    phoneNumber,
    profileImagePath,
  );

  /// Create a copy of AuthRegisterRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthRegisterRequestImplCopyWith<_$AuthRegisterRequestImpl> get copyWith =>
      __$$AuthRegisterRequestImplCopyWithImpl<_$AuthRegisterRequestImpl>(
        this,
        _$identity,
      );
}

abstract class _AuthRegisterRequest extends AuthRegisterRequest {
  const factory _AuthRegisterRequest({
    required final String email,
    required final String password,
    required final String firstName,
    required final String lastName,
    required final DateTime dob,
    required final String gender,
    required final String phoneNumber,
    final String? profileImagePath,
  }) = _$AuthRegisterRequestImpl;
  const _AuthRegisterRequest._() : super._();

  @override
  String get email;
  @override
  String get password;
  @override
  String get firstName;
  @override
  String get lastName;
  @override
  DateTime get dob;
  @override
  String get gender;
  @override
  String get phoneNumber;
  @override
  String? get profileImagePath;

  /// Create a copy of AuthRegisterRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthRegisterRequestImplCopyWith<_$AuthRegisterRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
