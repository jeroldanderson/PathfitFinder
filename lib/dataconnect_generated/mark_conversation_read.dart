part of 'generated.dart';

class MarkConversationReadVariablesBuilder {
  String conversationId;
  String readerId;

  final FirebaseDataConnect _dataConnect;
  MarkConversationReadVariablesBuilder(this._dataConnect, {required  this.conversationId,required  this.readerId,});
  Deserializer<MarkConversationReadData> dataDeserializer = (dynamic json)  => MarkConversationReadData.fromJson(jsonDecode(json));
  Serializer<MarkConversationReadVariables> varsSerializer = (MarkConversationReadVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<MarkConversationReadData, MarkConversationReadVariables>> execute() {
    return ref().execute();
  }

  MutationRef<MarkConversationReadData, MarkConversationReadVariables> ref() {
    MarkConversationReadVariables vars= MarkConversationReadVariables(conversationId: conversationId,readerId: readerId,);
    return _dataConnect.mutation("MarkConversationRead", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class MarkConversationReadData {
  final int message_updateMany;
  MarkConversationReadData.fromJson(dynamic json):
  
  message_updateMany = nativeFromJson<int>(json['message_updateMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MarkConversationReadData otherTyped = other as MarkConversationReadData;
    return message_updateMany == otherTyped.message_updateMany;
    
  }
  @override
  int get hashCode => message_updateMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['message_updateMany'] = nativeToJson<int>(message_updateMany);
    return json;
  }

  MarkConversationReadData({
    required this.message_updateMany,
  });
}

@immutable
class MarkConversationReadVariables {
  final String conversationId;
  final String readerId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  MarkConversationReadVariables.fromJson(Map<String, dynamic> json):
  
  conversationId = nativeFromJson<String>(json['conversationId']),
  readerId = nativeFromJson<String>(json['readerId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MarkConversationReadVariables otherTyped = other as MarkConversationReadVariables;
    return conversationId == otherTyped.conversationId && 
    readerId == otherTyped.readerId;
    
  }
  @override
  int get hashCode => Object.hashAll([conversationId.hashCode, readerId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['conversationId'] = nativeToJson<String>(conversationId);
    json['readerId'] = nativeToJson<String>(readerId);
    return json;
  }

  MarkConversationReadVariables({
    required this.conversationId,
    required this.readerId,
  });
}

