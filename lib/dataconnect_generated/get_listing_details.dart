part of 'generated.dart';

class GetListingDetailsVariablesBuilder {
  String id;

  final FirebaseDataConnect _dataConnect;
  GetListingDetailsVariablesBuilder(this._dataConnect, {required  this.id,});
  Deserializer<GetListingDetailsData> dataDeserializer = (dynamic json)  => GetListingDetailsData.fromJson(jsonDecode(json));
  Serializer<GetListingDetailsVariables> varsSerializer = (GetListingDetailsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetListingDetailsData, GetListingDetailsVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetListingDetailsData, GetListingDetailsVariables> ref() {
    GetListingDetailsVariables vars= GetListingDetailsVariables(id: id,);
    return _dataConnect.query("GetListingDetails", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetListingDetailsListings {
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
  final GetListingDetailsListingsSeller seller;
  final GetListingDetailsListingsSellerDetails sellerDetails;
  final List<GetListingDetailsListingsGallery> gallery;
  GetListingDetailsListings.fromJson(dynamic json):
  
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
  seller = GetListingDetailsListingsSeller.fromJson(json['seller']),
  sellerDetails = GetListingDetailsListingsSellerDetails.fromJson(json['sellerDetails']),
  gallery = (json['gallery'] as List<dynamic>)
        .map((e) => GetListingDetailsListingsGallery.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetListingDetailsListings otherTyped = other as GetListingDetailsListings;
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
    sellerDetails == otherTyped.sellerDetails && 
    gallery == otherTyped.gallery;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, description.hashCode, price.hashCode, uniformType.hashCode, size.hashCode, setType.hashCode, previousOwnerGender.hashCode, hasAssignedNumber.hashCode, condition.hashCode, status.hashCode, seller.hashCode, sellerDetails.hashCode, gallery.hashCode]);
  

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
    json['sellerDetails'] = sellerDetails.toJson();
    json['gallery'] = gallery.map((e) => e.toJson()).toList();
    return json;
  }

  GetListingDetailsListings({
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
    required this.sellerDetails,
    required this.gallery,
  });
}

@immutable
class GetListingDetailsListingsSeller {
  final String id;
  final String fullName;
  final String? collegeOrFaculty;
  final EnumValue<VerificationStatus> verificationStatus;
  GetListingDetailsListingsSeller.fromJson(dynamic json):
  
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

    final GetListingDetailsListingsSeller otherTyped = other as GetListingDetailsListingsSeller;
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

  GetListingDetailsListingsSeller({
    required this.id,
    required this.fullName,
    this.collegeOrFaculty,
    required this.verificationStatus,
  });
}

@immutable
class GetListingDetailsListingsSellerDetails {
  final String? avatarUrl;
  GetListingDetailsListingsSellerDetails.fromJson(dynamic json):
  
  avatarUrl = json['avatarUrl'] == null ? null : nativeFromJson<String>(json['avatarUrl']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetListingDetailsListingsSellerDetails otherTyped = other as GetListingDetailsListingsSellerDetails;
    return avatarUrl == otherTyped.avatarUrl;
    
  }
  @override
  int get hashCode => avatarUrl.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (avatarUrl != null) {
      json['avatarUrl'] = nativeToJson<String?>(avatarUrl);
    }
    return json;
  }

  GetListingDetailsListingsSellerDetails({
    this.avatarUrl,
  });
}

@immutable
class GetListingDetailsListingsGallery {
  final String id;
  final String imageUrl;
  final int displayOrder;
  GetListingDetailsListingsGallery.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  imageUrl = nativeFromJson<String>(json['imageUrl']),
  displayOrder = nativeFromJson<int>(json['displayOrder']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetListingDetailsListingsGallery otherTyped = other as GetListingDetailsListingsGallery;
    return id == otherTyped.id && 
    imageUrl == otherTyped.imageUrl && 
    displayOrder == otherTyped.displayOrder;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, imageUrl.hashCode, displayOrder.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['imageUrl'] = nativeToJson<String>(imageUrl);
    json['displayOrder'] = nativeToJson<int>(displayOrder);
    return json;
  }

  GetListingDetailsListingsGallery({
    required this.id,
    required this.imageUrl,
    required this.displayOrder,
  });
}

@immutable
class GetListingDetailsData {
  final List<GetListingDetailsListings> listings;
  GetListingDetailsData.fromJson(dynamic json):
  
  listings = (json['listings'] as List<dynamic>)
        .map((e) => GetListingDetailsListings.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetListingDetailsData otherTyped = other as GetListingDetailsData;
    return listings == otherTyped.listings;
    
  }
  @override
  int get hashCode => listings.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['listings'] = listings.map((e) => e.toJson()).toList();
    return json;
  }

  GetListingDetailsData({
    required this.listings,
  });
}

@immutable
class GetListingDetailsVariables {
  final String id;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetListingDetailsVariables.fromJson(Map<String, dynamic> json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetListingDetailsVariables otherTyped = other as GetListingDetailsVariables;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  GetListingDetailsVariables({
    required this.id,
  });
}

