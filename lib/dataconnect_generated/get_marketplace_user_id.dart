part of 'generated.dart';

class GetMarketplaceUserIdVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  GetMarketplaceUserIdVariablesBuilder(this._dataConnect, );
  Deserializer<GetMarketplaceUserIdData> dataDeserializer = (dynamic json)  => GetMarketplaceUserIdData.fromJson(jsonDecode(json));
  
  Future<QueryResult<GetMarketplaceUserIdData, void>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetMarketplaceUserIdData, void> ref() {
    
    return _dataConnect.query("GetMarketplaceUserId", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class GetMarketplaceUserIdUsers {
  final String id;
  GetMarketplaceUserIdUsers.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMarketplaceUserIdUsers otherTyped = other as GetMarketplaceUserIdUsers;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  GetMarketplaceUserIdUsers({
    required this.id,
  });
}

@immutable
class GetMarketplaceUserIdData {
  final List<GetMarketplaceUserIdUsers> users;
  GetMarketplaceUserIdData.fromJson(dynamic json):
  
  users = (json['users'] as List<dynamic>)
        .map((e) => GetMarketplaceUserIdUsers.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMarketplaceUserIdData otherTyped = other as GetMarketplaceUserIdData;
    return users == otherTyped.users;
    
  }
  @override
  int get hashCode => users.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['users'] = users.map((e) => e.toJson()).toList();
    return json;
  }

  GetMarketplaceUserIdData({
    required this.users,
  });
}

