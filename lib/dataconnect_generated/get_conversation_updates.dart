part of 'generated.dart';

class GetConversationUpdatesVariablesBuilder {
  String conversationId;
  Timestamp after;
  List<String> knownIds;
  String senderId;

  final FirebaseDataConnect _dataConnect;
  GetConversationUpdatesVariablesBuilder(this._dataConnect, {required  this.conversationId,required  this.after,required  this.knownIds,required  this.senderId,});
  Deserializer<GetConversationUpdatesData> dataDeserializer = (dynamic json)  => GetConversationUpdatesData.fromJson(jsonDecode(json));
  Serializer<GetConversationUpdatesVariables> varsSerializer = (GetConversationUpdatesVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetConversationUpdatesData, GetConversationUpdatesVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetConversationUpdatesData, GetConversationUpdatesVariables> ref() {
    GetConversationUpdatesVariables vars= GetConversationUpdatesVariables(conversationId: conversationId,after: after,knownIds: knownIds,senderId: senderId,);
    return _dataConnect.query("GetConversationUpdates", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetConversationUpdatesNewMessages {
  final String id;
  final String content;
  final bool isRead;
  final Timestamp sentAt;
  final GetConversationUpdatesNewMessagesSender sender;
  GetConversationUpdatesNewMessages.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  content = nativeFromJson<String>(json['content']),
  isRead = nativeFromJson<bool>(json['isRead']),
  sentAt = Timestamp.fromJson(json['sentAt']),
  sender = GetConversationUpdatesNewMessagesSender.fromJson(json['sender']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetConversationUpdatesNewMessages otherTyped = other as GetConversationUpdatesNewMessages;
    return id == otherTyped.id && 
    content == otherTyped.content && 
    isRead == otherTyped.isRead && 
    sentAt == otherTyped.sentAt && 
    sender == otherTyped.sender;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, content.hashCode, isRead.hashCode, sentAt.hashCode, sender.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['content'] = nativeToJson<String>(content);
    json['isRead'] = nativeToJson<bool>(isRead);
    json['sentAt'] = sentAt.toJson();
    json['sender'] = sender.toJson();
    return json;
  }

  GetConversationUpdatesNewMessages({
    required this.id,
    required this.content,
    required this.isRead,
    required this.sentAt,
    required this.sender,
  });
}

@immutable
class GetConversationUpdatesNewMessagesSender {
  final String id;
  GetConversationUpdatesNewMessagesSender.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetConversationUpdatesNewMessagesSender otherTyped = other as GetConversationUpdatesNewMessagesSender;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  GetConversationUpdatesNewMessagesSender({
    required this.id,
  });
}

@immutable
class GetConversationUpdatesLastRead {
  final Timestamp sentAt;
  GetConversationUpdatesLastRead.fromJson(dynamic json):
  
  sentAt = Timestamp.fromJson(json['sentAt']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetConversationUpdatesLastRead otherTyped = other as GetConversationUpdatesLastRead;
    return sentAt == otherTyped.sentAt;
    
  }
  @override
  int get hashCode => sentAt.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['sentAt'] = sentAt.toJson();
    return json;
  }

  GetConversationUpdatesLastRead({
    required this.sentAt,
  });
}

@immutable
class GetConversationUpdatesData {
  final List<GetConversationUpdatesNewMessages> newMessages;
  final List<GetConversationUpdatesLastRead> lastRead;
  GetConversationUpdatesData.fromJson(dynamic json):
  
  newMessages = (json['newMessages'] as List<dynamic>)
        .map((e) => GetConversationUpdatesNewMessages.fromJson(e))
        .toList(),
  lastRead = (json['lastRead'] as List<dynamic>)
        .map((e) => GetConversationUpdatesLastRead.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetConversationUpdatesData otherTyped = other as GetConversationUpdatesData;
    return newMessages == otherTyped.newMessages && 
    lastRead == otherTyped.lastRead;
    
  }
  @override
  int get hashCode => Object.hashAll([newMessages.hashCode, lastRead.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['newMessages'] = newMessages.map((e) => e.toJson()).toList();
    json['lastRead'] = lastRead.map((e) => e.toJson()).toList();
    return json;
  }

  GetConversationUpdatesData({
    required this.newMessages,
    required this.lastRead,
  });
}

@immutable
class GetConversationUpdatesVariables {
  final String conversationId;
  final Timestamp after;
  final List<String> knownIds;
  final String senderId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetConversationUpdatesVariables.fromJson(Map<String, dynamic> json):
  
  conversationId = nativeFromJson<String>(json['conversationId']),
  after = Timestamp.fromJson(json['after']),
  knownIds = (json['knownIds'] as List<dynamic>)
        .map((e) => nativeFromJson<String>(e))
        .toList(),
  senderId = nativeFromJson<String>(json['senderId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetConversationUpdatesVariables otherTyped = other as GetConversationUpdatesVariables;
    return conversationId == otherTyped.conversationId && 
    after == otherTyped.after && 
    knownIds == otherTyped.knownIds && 
    senderId == otherTyped.senderId;
    
  }
  @override
  int get hashCode => Object.hashAll([conversationId.hashCode, after.hashCode, knownIds.hashCode, senderId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['conversationId'] = nativeToJson<String>(conversationId);
    json['after'] = after.toJson();
    json['knownIds'] = knownIds.map((e) => nativeToJson<String>(e)).toList();
    json['senderId'] = nativeToJson<String>(senderId);
    return json;
  }

  GetConversationUpdatesVariables({
    required this.conversationId,
    required this.after,
    required this.knownIds,
    required this.senderId,
  });
}

