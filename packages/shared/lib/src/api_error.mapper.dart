// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'api_error.dart';

class ApiErrorCodeMapper extends EnumMapper<ApiErrorCode> {
  ApiErrorCodeMapper._();

  static ApiErrorCodeMapper? _instance;
  static ApiErrorCodeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ApiErrorCodeMapper._());
    }
    return _instance!;
  }

  static ApiErrorCode fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  ApiErrorCode decode(dynamic value) {
    switch (value) {
      case r'invalidRequest':
        return ApiErrorCode.invalidRequest;
      case r'unauthorized':
        return ApiErrorCode.unauthorized;
      case r'companyNameLength':
        return ApiErrorCode.companyNameLength;
      case r'companyNameReserved':
        return ApiErrorCode.companyNameReserved;
      case r'companyNameUnusable':
        return ApiErrorCode.companyNameUnusable;
      case r'companyNameTaken':
        return ApiErrorCode.companyNameTaken;
      case r'unknownJoinCode':
        return ApiErrorCode.unknownJoinCode;
      case r'wrongPassword':
        return ApiErrorCode.wrongPassword;
      case r'actionNotPossible':
        return ApiErrorCode.actionNotPossible;
      case r'notACsr':
        return ApiErrorCode.notACsr;
      case r'csrSignatureInvalid':
        return ApiErrorCode.csrSignatureInvalid;
      case r'csrKeyUnsuitable':
        return ApiErrorCode.csrKeyUnsuitable;
      case r'containsPrivateKey':
        return ApiErrorCode.containsPrivateKey;
      case r'notDuringRound':
        return ApiErrorCode.notDuringRound;
      case r'caseClosed':
        return ApiErrorCode.caseClosed;
      case r'notACertificate':
        return ApiErrorCode.notACertificate;
      case r'certificateKeyMismatch':
        return ApiErrorCode.certificateKeyMismatch;
      case r'notARevocationList':
        return ApiErrorCode.notARevocationList;
      case r'revocationListSignatureInvalid':
        return ApiErrorCode.revocationListSignatureInvalid;
      case r'unknownCompany':
        return ApiErrorCode.unknownCompany;
      case r'unknownAddress':
        return ApiErrorCode.unknownAddress;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(ApiErrorCode self) {
    switch (self) {
      case ApiErrorCode.invalidRequest:
        return r'invalidRequest';
      case ApiErrorCode.unauthorized:
        return r'unauthorized';
      case ApiErrorCode.companyNameLength:
        return r'companyNameLength';
      case ApiErrorCode.companyNameReserved:
        return r'companyNameReserved';
      case ApiErrorCode.companyNameUnusable:
        return r'companyNameUnusable';
      case ApiErrorCode.companyNameTaken:
        return r'companyNameTaken';
      case ApiErrorCode.unknownJoinCode:
        return r'unknownJoinCode';
      case ApiErrorCode.wrongPassword:
        return r'wrongPassword';
      case ApiErrorCode.actionNotPossible:
        return r'actionNotPossible';
      case ApiErrorCode.notACsr:
        return r'notACsr';
      case ApiErrorCode.csrSignatureInvalid:
        return r'csrSignatureInvalid';
      case ApiErrorCode.csrKeyUnsuitable:
        return r'csrKeyUnsuitable';
      case ApiErrorCode.containsPrivateKey:
        return r'containsPrivateKey';
      case ApiErrorCode.notDuringRound:
        return r'notDuringRound';
      case ApiErrorCode.caseClosed:
        return r'caseClosed';
      case ApiErrorCode.notACertificate:
        return r'notACertificate';
      case ApiErrorCode.certificateKeyMismatch:
        return r'certificateKeyMismatch';
      case ApiErrorCode.notARevocationList:
        return r'notARevocationList';
      case ApiErrorCode.revocationListSignatureInvalid:
        return r'revocationListSignatureInvalid';
      case ApiErrorCode.unknownCompany:
        return r'unknownCompany';
      case ApiErrorCode.unknownAddress:
        return r'unknownAddress';
    }
  }
}

extension ApiErrorCodeMapperExtension on ApiErrorCode {
  String toValue() {
    ApiErrorCodeMapper.ensureInitialized();
    return MapperContainer.globals.toValue<ApiErrorCode>(this) as String;
  }
}

class ApiErrorMapper extends ClassMapperBase<ApiError> {
  ApiErrorMapper._();

  static ApiErrorMapper? _instance;
  static ApiErrorMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ApiErrorMapper._());
      ApiErrorCodeMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ApiError';

  static ApiErrorCode _$code(ApiError v) => v.code;
  static const Field<ApiError, ApiErrorCode> _f$code = Field('code', _$code);

  @override
  final MappableFields<ApiError> fields = const {#code: _f$code};

  static ApiError _instantiate(DecodingData data) {
    return ApiError(data.dec(_f$code));
  }

  @override
  final Function instantiate = _instantiate;

  static ApiError fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ApiError>(map);
  }

  static ApiError fromJson(String json) {
    return ensureInitialized().decodeJson<ApiError>(json);
  }
}

mixin ApiErrorMappable {
  String toJson() {
    return ApiErrorMapper.ensureInitialized().encodeJson<ApiError>(
      this as ApiError,
    );
  }

  Map<String, dynamic> toMap() {
    return ApiErrorMapper.ensureInitialized().encodeMap<ApiError>(
      this as ApiError,
    );
  }

  ApiErrorCopyWith<ApiError, ApiError, ApiError> get copyWith =>
      _ApiErrorCopyWithImpl<ApiError, ApiError>(
        this as ApiError,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ApiErrorMapper.ensureInitialized().stringifyValue(this as ApiError);
  }

  @override
  bool operator ==(Object other) {
    return ApiErrorMapper.ensureInitialized().equalsValue(
      this as ApiError,
      other,
    );
  }

  @override
  int get hashCode {
    return ApiErrorMapper.ensureInitialized().hashValue(this as ApiError);
  }
}

extension ApiErrorValueCopy<$R, $Out> on ObjectCopyWith<$R, ApiError, $Out> {
  ApiErrorCopyWith<$R, ApiError, $Out> get $asApiError =>
      $base.as((v, t, t2) => _ApiErrorCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ApiErrorCopyWith<$R, $In extends ApiError, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({ApiErrorCode? code});
  ApiErrorCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ApiErrorCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ApiError, $Out>
    implements ApiErrorCopyWith<$R, ApiError, $Out> {
  _ApiErrorCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ApiError> $mapper =
      ApiErrorMapper.ensureInitialized();
  @override
  $R call({ApiErrorCode? code}) =>
      $apply(FieldCopyWithData({if (code != null) #code: code}));
  @override
  ApiError $make(CopyWithData data) =>
      ApiError(data.get(#code, or: $value.code));

  @override
  ApiErrorCopyWith<$R2, ApiError, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ApiErrorCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

