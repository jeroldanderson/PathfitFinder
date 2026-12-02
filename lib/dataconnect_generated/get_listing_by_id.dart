part of 'generated.dart';

class GetListingByIdVariablesBuilder {
  String id;

  final FirebaseDataConnect _dataConnect;
  GetListingByIdVariablesBuilder(this._dataConnect, {required  this.id,});
  Deserializer<GetListingByIdData> dataDeserializer = (dynamic json)  => GetListingByIdData.fromJson(jsonDecode(json));
  Serializer<GetListingByIdVariables> varsSerializer = (GetListingByIdVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetListingByIdData, GetListingByIdVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetListingByIdData, GetListingByIdVariables> ref() {
    GetListingByIdVariables vars= GetListingByIdVariables(id: id,);
    return _dataConnect.query("GetListingById", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetListingByIdListing {
  final String id;
  final String title;
  final EnumValue<ListingStatus> status;
  final GetListingByIdListingSeller seller;
  GetListingByIdListing.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  title = nativeFromJson<String>(json['title']),
  status = listingStatusDeserializer(json['status']),
  seller = GetListingByIdListingSeller.fromJson(json['seller']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetListingByIdListing otherTyped = other as GetListingByIdListing;
    return id == otherTyped.id && 
    title == otherTyped.title && 
    status == otherTyped.status && 
    seller == otherTyped.seller;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, status.hashCode, seller.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    json['status'] = 
    listingStatusSerializer(status)
    ;
    json['seller'] = seller.toJson();
    return json;
  }

  GetListingByIdListing({
    required this.id,
    required this.title,
    required this.status,
    required this.seller,
  });
}

@immutable
class GetListingByIdListingSeller {
  final String id;
  final String fullName;
  GetListingByIdListingSeller.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  fullName = nativeFromJson<String>(json['fullName']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetListingByIdListingSeller otherTyped = other as GetListingByIdListingSeller;
    return id == otherTyped.id && 
    fullName == otherTyped.fullName;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, fullName.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['fullName'] = nativeToJson<String>(fullName);
    return json;
  }

  GetListingByIdListingSeller({
    required this.id,
    required this.fullName,
  });
}

@immutable
class GetListingByIdData {
  final GetListingByIdListing? listing;
  GetListingByIdData.fromJson(dynamic json):
  
  listing = json['listing'] == null ? null : GetListingByIdListing.fromJson(json['listing']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetListingByIdData otherTyped = other as GetListingByIdData;
    return listing == otherTyped.listing;
    
  }
  @override
  int get hashCode => listing.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (listing != null) {
      json['listing'] = listing!.toJson();
    }
    return json;
  }

  GetListingByIdData({
    this.listing,
  });
}

@immutable
class GetListingByIdVariables {
  final String id;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetListingByIdVariables.fromJson(Map<String, dynamic> json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetListingByIdVariables otherTyped = other as GetListingByIdVariables;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  GetListingByIdVariables({
    required this.id,
  });
}

