part of 'generated.dart';

class GetOwnListingsVariablesBuilder {
  int offset;

  final FirebaseDataConnect _dataConnect;
  GetOwnListingsVariablesBuilder(this._dataConnect, {required  this.offset,});
  Deserializer<GetOwnListingsData> dataDeserializer = (dynamic json)  => GetOwnListingsData.fromJson(jsonDecode(json));
  Serializer<GetOwnListingsVariables> varsSerializer = (GetOwnListingsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetOwnListingsData, GetOwnListingsVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetOwnListingsData, GetOwnListingsVariables> ref() {
    GetOwnListingsVariables vars= GetOwnListingsVariables(offset: offset,);
    return _dataConnect.query("GetOwnListings", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetOwnListingsListings {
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
  final GetOwnListingsListingsSeller seller;
  final List<GetOwnListingsListingsProfileCover> profileCover;
  GetOwnListingsListings.fromJson(dynamic json):
  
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
  seller = GetOwnListingsListingsSeller.fromJson(json['seller']),
  profileCover = (json['profileCover'] as List<dynamic>)
        .map((e) => GetOwnListingsListingsProfileCover.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetOwnListingsListings otherTyped = other as GetOwnListingsListings;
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
    profileCover == otherTyped.profileCover;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, description.hashCode, price.hashCode, uniformType.hashCode, size.hashCode, setType.hashCode, previousOwnerGender.hashCode, hasAssignedNumber.hashCode, condition.hashCode, status.hashCode, seller.hashCode, profileCover.hashCode]);
  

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
    json['profileCover'] = profileCover.map((e) => e.toJson()).toList();
    return json;
  }

  GetOwnListingsListings({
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
    required this.profileCover,
  });
}

@immutable
class GetOwnListingsListingsSeller {
  final String id;
  final String fullName;
  final String? collegeOrFaculty;
  final EnumValue<VerificationStatus> verificationStatus;
  GetOwnListingsListingsSeller.fromJson(dynamic json):
  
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

    final GetOwnListingsListingsSeller otherTyped = other as GetOwnListingsListingsSeller;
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

  GetOwnListingsListingsSeller({
    required this.id,
    required this.fullName,
    this.collegeOrFaculty,
    required this.verificationStatus,
  });
}

@immutable
class GetOwnListingsListingsProfileCover {
  final String imageUrl;
  GetOwnListingsListingsProfileCover.fromJson(dynamic json):
  
  imageUrl = nativeFromJson<String>(json['imageUrl']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetOwnListingsListingsProfileCover otherTyped = other as GetOwnListingsListingsProfileCover;
    return imageUrl == otherTyped.imageUrl;
    
  }
  @override
  int get hashCode => imageUrl.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['imageUrl'] = nativeToJson<String>(imageUrl);
    return json;
  }

  GetOwnListingsListingsProfileCover({
    required this.imageUrl,
  });
}

@immutable
class GetOwnListingsData {
  final List<GetOwnListingsListings> listings;
  GetOwnListingsData.fromJson(dynamic json):
  
  listings = (json['listings'] as List<dynamic>)
        .map((e) => GetOwnListingsListings.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetOwnListingsData otherTyped = other as GetOwnListingsData;
    return listings == otherTyped.listings;
    
  }
  @override
  int get hashCode => listings.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['listings'] = listings.map((e) => e.toJson()).toList();
    return json;
  }

  GetOwnListingsData({
    required this.listings,
  });
}

@immutable
class GetOwnListingsVariables {
  final int offset;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetOwnListingsVariables.fromJson(Map<String, dynamic> json):
  
  offset = nativeFromJson<int>(json['offset']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetOwnListingsVariables otherTyped = other as GetOwnListingsVariables;
    return offset == otherTyped.offset;
    
  }
  @override
  int get hashCode => offset.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['offset'] = nativeToJson<int>(offset);
    return json;
  }

  GetOwnListingsVariables({
    required this.offset,
  });
}

