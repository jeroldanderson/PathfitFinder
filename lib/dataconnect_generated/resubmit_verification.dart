part of 'generated.dart';

class ResubmitVerificationVariablesBuilder {
  String userId;
  VerificationDocType documentType;
  String documentUrl;

  final FirebaseDataConnect _dataConnect;
  ResubmitVerificationVariablesBuilder(this._dataConnect, {required  this.userId,required  this.documentType,required  this.documentUrl,});
  Deserializer<ResubmitVerificationData> dataDeserializer = (dynamic json)  => ResubmitVerificationData.fromJson(jsonDecode(json));
  Serializer<ResubmitVerificationVariables> varsSerializer = (ResubmitVerificationVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<ResubmitVerificationData, ResubmitVerificationVariables>> execute() {
    return ref().execute();
  }

  MutationRef<ResubmitVerificationData, ResubmitVerificationVariables> ref() {
    ResubmitVerificationVariables vars= ResubmitVerificationVariables(userId: userId,documentType: documentType,documentUrl: documentUrl,);
    return _dataConnect.mutation("ResubmitVerification", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ResubmitVerificationVerificationSubmissionInsert {
  final String id;
  ResubmitVerificationVerificationSubmissionInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ResubmitVerificationVerificationSubmissionInsert otherTyped = other as ResubmitVerificationVerificationSubmissionInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  ResubmitVerificationVerificationSubmissionInsert({
    required this.id,
  });
}

@immutable
class ResubmitVerificationData {
  final int user_updateMany;
  final ResubmitVerificationVerificationSubmissionInsert verificationSubmission_insert;
  ResubmitVerificationData.fromJson(dynamic json):
  
  user_updateMany = nativeFromJson<int>(json['user_updateMany']),
  verificationSubmission_insert = ResubmitVerificationVerificationSubmissionInsert.fromJson(json['verificationSubmission_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ResubmitVerificationData otherTyped = other as ResubmitVerificationData;
    return user_updateMany == otherTyped.user_updateMany && 
    verificationSubmission_insert == otherTyped.verificationSubmission_insert;
    
  }
  @override
  int get hashCode => Object.hashAll([user_updateMany.hashCode, verificationSubmission_insert.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['user_updateMany'] = nativeToJson<int>(user_updateMany);
    json['verificationSubmission_insert'] = verificationSubmission_insert.toJson();
    return json;
  }

  ResubmitVerificationData({
    required this.user_updateMany,
    required this.verificationSubmission_insert,
  });
}

@immutable
class ResubmitVerificationVariables {
  final String userId;
  final VerificationDocType documentType;
  final String documentUrl;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ResubmitVerificationVariables.fromJson(Map<String, dynamic> json):
  
  userId = nativeFromJson<String>(json['userId']),
  documentType = VerificationDocType.values.byName(json['documentType']),
  documentUrl = nativeFromJson<String>(json['documentUrl']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ResubmitVerificationVariables otherTyped = other as ResubmitVerificationVariables;
    return userId == otherTyped.userId && 
    documentType == otherTyped.documentType && 
    documentUrl == otherTyped.documentUrl;
    
  }
  @override
  int get hashCode => Object.hashAll([userId.hashCode, documentType.hashCode, documentUrl.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['userId'] = nativeToJson<String>(userId);
    json['documentType'] = 
    documentType.name
    ;
    json['documentUrl'] = nativeToJson<String>(documentUrl);
    return json;
  }

  ResubmitVerificationVariables({
    required this.userId,
    required this.documentType,
    required this.documentUrl,
  });
}

