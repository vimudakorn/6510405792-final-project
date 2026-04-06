// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_info_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$AdminInfoResponse {
  String get profileId => throw _privateConstructorUsedError;
  String get firstName => throw _privateConstructorUsedError;
  String get lastName => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get phoneNumber => throw _privateConstructorUsedError;
  String? get profileImageUrl => throw _privateConstructorUsedError;

  /// Create a copy of AdminInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AdminInfoResponseCopyWith<AdminInfoResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AdminInfoResponseCopyWith<$Res> {
  factory $AdminInfoResponseCopyWith(
    AdminInfoResponse value,
    $Res Function(AdminInfoResponse) then,
  ) = _$AdminInfoResponseCopyWithImpl<$Res, AdminInfoResponse>;
  @useResult
  $Res call({
    String profileId,
    String firstName,
    String lastName,
    String email,
    String phoneNumber,
    String? profileImageUrl,
  });
}

/// @nodoc
class _$AdminInfoResponseCopyWithImpl<$Res, $Val extends AdminInfoResponse>
    implements $AdminInfoResponseCopyWith<$Res> {
  _$AdminInfoResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AdminInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profileId = null,
    Object? firstName = null,
    Object? lastName = null,
    Object? email = null,
    Object? phoneNumber = null,
    Object? profileImageUrl = freezed,
  }) {
    return _then(
      _value.copyWith(
            profileId: null == profileId
                ? _value.profileId
                : profileId // ignore: cast_nullable_to_non_nullable
                      as String,
            firstName: null == firstName
                ? _value.firstName
                : firstName // ignore: cast_nullable_to_non_nullable
                      as String,
            lastName: null == lastName
                ? _value.lastName
                : lastName // ignore: cast_nullable_to_non_nullable
                      as String,
            email: null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String,
            phoneNumber: null == phoneNumber
                ? _value.phoneNumber
                : phoneNumber // ignore: cast_nullable_to_non_nullable
                      as String,
            profileImageUrl: freezed == profileImageUrl
                ? _value.profileImageUrl
                : profileImageUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AdminInfoResponseImplCopyWith<$Res>
    implements $AdminInfoResponseCopyWith<$Res> {
  factory _$$AdminInfoResponseImplCopyWith(
    _$AdminInfoResponseImpl value,
    $Res Function(_$AdminInfoResponseImpl) then,
  ) = __$$AdminInfoResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String profileId,
    String firstName,
    String lastName,
    String email,
    String phoneNumber,
    String? profileImageUrl,
  });
}

/// @nodoc
class __$$AdminInfoResponseImplCopyWithImpl<$Res>
    extends _$AdminInfoResponseCopyWithImpl<$Res, _$AdminInfoResponseImpl>
    implements _$$AdminInfoResponseImplCopyWith<$Res> {
  __$$AdminInfoResponseImplCopyWithImpl(
    _$AdminInfoResponseImpl _value,
    $Res Function(_$AdminInfoResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AdminInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profileId = null,
    Object? firstName = null,
    Object? lastName = null,
    Object? email = null,
    Object? phoneNumber = null,
    Object? profileImageUrl = freezed,
  }) {
    return _then(
      _$AdminInfoResponseImpl(
        profileId: null == profileId
            ? _value.profileId
            : profileId // ignore: cast_nullable_to_non_nullable
                  as String,
        firstName: null == firstName
            ? _value.firstName
            : firstName // ignore: cast_nullable_to_non_nullable
                  as String,
        lastName: null == lastName
            ? _value.lastName
            : lastName // ignore: cast_nullable_to_non_nullable
                  as String,
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        phoneNumber: null == phoneNumber
            ? _value.phoneNumber
            : phoneNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        profileImageUrl: freezed == profileImageUrl
            ? _value.profileImageUrl
            : profileImageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$AdminInfoResponseImpl extends _AdminInfoResponse {
  const _$AdminInfoResponseImpl({
    required this.profileId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.profileImageUrl,
  }) : super._();

  @override
  final String profileId;
  @override
  final String firstName;
  @override
  final String lastName;
  @override
  final String email;
  @override
  final String phoneNumber;
  @override
  final String? profileImageUrl;

  @override
  String toString() {
    return 'AdminInfoResponse(profileId: $profileId, firstName: $firstName, lastName: $lastName, email: $email, phoneNumber: $phoneNumber, profileImageUrl: $profileImageUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AdminInfoResponseImpl &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId) &&
            (identical(other.firstName, firstName) ||
                other.firstName == firstName) &&
            (identical(other.lastName, lastName) ||
                other.lastName == lastName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.profileImageUrl, profileImageUrl) ||
                other.profileImageUrl == profileImageUrl));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    profileId,
    firstName,
    lastName,
    email,
    phoneNumber,
    profileImageUrl,
  );

  /// Create a copy of AdminInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AdminInfoResponseImplCopyWith<_$AdminInfoResponseImpl> get copyWith =>
      __$$AdminInfoResponseImplCopyWithImpl<_$AdminInfoResponseImpl>(
        this,
        _$identity,
      );
}

abstract class _AdminInfoResponse extends AdminInfoResponse {
  const factory _AdminInfoResponse({
    required final String profileId,
    required final String firstName,
    required final String lastName,
    required final String email,
    required final String phoneNumber,
    final String? profileImageUrl,
  }) = _$AdminInfoResponseImpl;
  const _AdminInfoResponse._() : super._();

  @override
  String get profileId;
  @override
  String get firstName;
  @override
  String get lastName;
  @override
  String get email;
  @override
  String get phoneNumber;
  @override
  String? get profileImageUrl;

  /// Create a copy of AdminInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AdminInfoResponseImplCopyWith<_$AdminInfoResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
