part of 'generated.dart';

class SendChatMessageVariablesBuilder {
  String conversationId;
  String senderId;
  String content;

  final FirebaseDataConnect _dataConnect;
  SendChatMessageVariablesBuilder(this._dataConnect, {required  this.conversationId,required  this.senderId,required  this.content,});
  Deserializer<SendChatMessageData> dataDeserializer = (dynamic json)  => SendChatMessageData.fromJson(jsonDecode(json));
  Serializer<SendChatMessageVariables> varsSerializer = (SendChatMessageVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<SendChatMessageData, SendChatMessageVariables>> execute() {
    return ref().execute();
  }

  MutationRef<SendChatMessageData, SendChatMessageVariables> ref() {
    SendChatMessageVariables vars= SendChatMessageVariables(conversationId: conversationId,senderId: senderId,content: content,);
    return _dataConnect.mutation("SendChatMessage", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class SendChatMessageMessageInsert {
  final String id;
  SendChatMessageMessageInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SendChatMessageMessageInsert otherTyped = other as SendChatMessageMessageInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  SendChatMessageMessageInsert({
    required this.id,
  });
}

@immutable
class SendChatMessageConversationUpdate {
  final String id;
  SendChatMessageConversationUpdate.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SendChatMessageConversationUpdate otherTyped = other as SendChatMessageConversationUpdate;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  SendChatMessageConversationUpdate({
    required this.id,
  });
}

@immutable
class SendChatMessageData {
  final SendChatMessageMessageInsert message_insert;
  final SendChatMessageConversationUpdate? conversation_update;
  SendChatMessageData.fromJson(dynamic json):
  
  message_insert = SendChatMessageMessageInsert.fromJson(json['message_insert']),
  conversation_update = json['conversation_update'] == null ? null : SendChatMessageConversationUpdate.fromJson(json['conversation_update']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SendChatMessageData otherTyped = other as SendChatMessageData;
    return message_insert == otherTyped.message_insert && 
    conversation_update == otherTyped.conversation_update;
    
  }
  @override
  int get hashCode => Object.hashAll([message_insert.hashCode, conversation_update.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['message_insert'] = message_insert.toJson();
    if (conversation_update != null) {
      json['conversation_update'] = conversation_update!.toJson();
    }
    return json;
  }

  SendChatMessageData({
    required this.message_insert,
    this.conversation_update,
  });
}

@immutable
class SendChatMessageVariables {
  final String conversationId;
  final String senderId;
  final String content;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  SendChatMessageVariables.fromJson(Map<String, dynamic> json):
  
  conversationId = nativeFromJson<String>(json['conversationId']),
  senderId = nativeFromJson<String>(json['senderId']),
  content = nativeFromJson<String>(json['content']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SendChatMessageVariables otherTyped = other as SendChatMessageVariables;
    return conversationId == otherTyped.conversationId && 
    senderId == otherTyped.senderId && 
    content == otherTyped.content;
    
  }
  @override
  int get hashCode => Object.hashAll([conversationId.hashCode, senderId.hashCode, content.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['conversationId'] = nativeToJson<String>(conversationId);
    json['senderId'] = nativeToJson<String>(senderId);
    json['content'] = nativeToJson<String>(content);
    return json;
  }

  SendChatMessageVariables({
    required this.conversationId,
    required this.senderId,
    required this.content,
  });
}

