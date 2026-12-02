part of 'generated.dart';

class GetSavedListingCardsVariablesBuilder {
  List<String> ids;

  final FirebaseDataConnect _dataConnect;
  GetSavedListingCardsVariablesBuilder(this._dataConnect, {required  this.ids,});
  Deserializer<GetSavedListingCardsData> dataDeserializer = (dynamic json)  => GetSavedListingCardsData.fromJson(jsonDecode(json));
  Serializer<GetSavedListingCardsVariables> varsSerializer = (GetSavedListingCardsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetSavedListingCardsData, GetSavedListingCardsVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetSavedListingCardsData, GetSavedListingCardsVariables> ref() {
    GetSavedListingCardsVariables vars= GetSavedListingCardsVariables(ids: ids,);
    return _dataConnect.query("GetSavedListingCards", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetSavedListingCardsListings {
  final String id;
  final String title;
  final String? description;
  final double price;
  final EnumValue<UniformType> uniformType;
  final EnumValue<UniformSizeType> size;
  final EnumValue<UniformSetType> setType;
  final EnumValue<OwnerGenderType> previousOwnerGender;
  final bool hasAssignedNumber;
  final EnumValue<ItemConditionType> condition;
  final EnumValue<ListingStatus> status;
  final GetSavedListingCardsListingsSeller seller;
  final List<GetSavedListingCardsListingsSavedCover> savedCover;
  GetSavedListingCardsListings.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  title = nativeFromJson<String>(json['title']),
  description = json['description'] == null ? null : nativeFromJson<String>(json['description']),
  price = nativeFromJson<double>(json['price']),
  uniformType = uniformTypeDeserializer(json['uniformType']),
  size = uniformSizeTypeDeserializer(json['size']),
  setType = uniformSetTypeDeserializer(json['setType']),
  previousOwnerGender = ownerGenderTypeDeserializer(json['previousOwnerGender']),
  hasAssignedNumber = nativeFromJson<bool>(json['hasAssignedNumber']),
  condition = itemConditionTypeDeserializer(json['condition']),
  status = listingStatusDeserializer(json['status']),
  seller = GetSavedListingCardsListingsSeller.fromJson(json['seller']),
  savedCover = (json['savedCover'] as List<dynamic>)
        .map((e) => GetSavedListingCardsListingsSavedCover.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetSavedListingCardsListings otherTyped = other as GetSavedListingCardsListings;
    return id == otherTyped.id && 
    title == otherTyped.title && 
    description == otherTyped.description && 
    price == otherTyped.price && 
    uniformType == otherTyped.uniformType && 
    size == otherTyped.size && 
    setType == otherTyped.setType && 
    previousOwnerGender == otherTyped.previousOwnerGender && 
    hasAssignedNumber == otherTyped.hasAssignedNumber && 
    condition == otherTyped.condition && 
    status == otherTyped.status && 
    seller == otherTyped.seller && 
    savedCover == otherTyped.savedCover;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, description.hashCode, price.hashCode, uniformType.hashCode, size.hashCode, setType.hashCode, previousOwnerGender.hashCode, hasAssignedNumber.hashCode, condition.hashCode, status.hashCode, seller.hashCode, savedCover.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    if (description != null) {
      json['description'] = nativeToJson<String?>(description);
    }
    json['price'] = nativeToJson<double>(price);
    json['uniformType'] = 
    uniformTypeSerializer(uniformType)
    ;
    json['size'] = 
    uniformSizeTypeSerializer(size)
    ;
    json['setType'] = 
    uniformSetTypeSerializer(setType)
    ;
    json['previousOwnerGender'] = 
    ownerGenderTypeSerializer(previousOwnerGender)
    ;
    json['hasAssignedNumber'] = nativeToJson<bool>(hasAssignedNumber);
    json['condition'] = 
    itemConditionTypeSerializer(condition)
    ;
    json['status'] = 
    listingStatusSerializer(status)
    ;
    json['seller'] = seller.toJson();
    json['savedCover'] = savedCover.map((e) => e.toJson()).toList();
    return json;
  }

  GetSavedListingCardsListings({
    required this.id,
    required this.title,
    this.description,
    required this.price,
    required this.uniformType,
    required this.size,
    required this.setType,
    required this.previousOwnerGender,
    required this.hasAssignedNumber,
    required this.condition,
    required this.status,
    required this.seller,
    required this.savedCover,
  });
}

@immutable
class GetSavedListingCardsListingsSeller {
  final String id;
  final String fullName;
  final String? collegeOrFaculty;
  final EnumValue<VerificationStatus> verificationStatus;
  GetSavedListingCardsListingsSeller.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  fullName = nativeFromJson<String>(json['fullName']),
  collegeOrFaculty = json['collegeOrFaculty'] == null ? null : nativeFromJson<String>(json['collegeOrFaculty']),
  verificationStatus = verificationStatusDeserializer(json['verificationStatus']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetSavedListingCardsListingsSeller otherTyped = other as GetSavedListingCardsListingsSeller;
    return id == otherTyped.id && 
    fullName == otherTyped.fullName && 
    collegeOrFaculty == otherTyped.collegeOrFaculty && 
    verificationStatus == otherTyped.verificationStatus;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, fullName.hashCode, collegeOrFaculty.hashCode, verificationStatus.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['fullName'] = nativeToJson<String>(fullName);
    if (collegeOrFaculty != null) {
      json['collegeOrFaculty'] = nativeToJson<String?>(collegeOrFaculty);
    }
    json['verificationStatus'] = 
    verificationStatusSerializer(verificationStatus)
    ;
    return json;
  }

  GetSavedListingCardsListingsSeller({
    required this.id,
    required this.fullName,
    this.collegeOrFaculty,
    required this.verificationStatus,
  });
}

@immutable
class GetSavedListingCardsListingsSavedCover {
  final String imageUrl;
  GetSavedListingCardsListingsSavedCover.fromJson(dynamic json):
  
  imageUrl = nativeFromJson<String>(json['imageUrl']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetSavedListingCardsListingsSavedCover otherTyped = other as GetSavedListingCardsListingsSavedCover;
    return imageUrl == otherTyped.imageUrl;
    
  }
  @override
  int get hashCode => imageUrl.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['imageUrl'] = nativeToJson<String>(imageUrl);
    return json;
  }

  GetSavedListingCardsListingsSavedCover({
    required this.imageUrl,
  });
}

@immutable
class GetSavedListingCardsData {
  final List<GetSavedListingCardsListings> listings;
  GetSavedListingCardsData.fromJson(dynamic json):
  
  listings = (json['listings'] as List<dynamic>)
        .map((e) => GetSavedListingCardsListings.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetSavedListingCardsData otherTyped = other as GetSavedListingCardsData;
    return listings == otherTyped.listings;
    
  }
  @override
  int get hashCode => listings.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['listings'] = listings.map((e) => e.toJson()).toList();
    return json;
  }

  GetSavedListingCardsData({
    required this.listings,
  });
}

@immutable
class GetSavedListingCardsVariables {
  final List<String> ids;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetSavedListingCardsVariables.fromJson(Map<String, dynamic> json):
  
  ids = (json['ids'] as List<dynamic>)
        .map((e) => nativeFromJson<String>(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetSavedListingCardsVariables otherTyped = other as GetSavedListingCardsVariables;
    return ids == otherTyped.ids;
    
  }
  @override
  int get hashCode => ids.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['ids'] = ids.map((e) => nativeToJson<String>(e)).toList();
    return json;
  }

  GetSavedListingCardsVariables({
    required this.ids,
  });
}

