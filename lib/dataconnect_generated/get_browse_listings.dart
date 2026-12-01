part of 'generated.dart';

class GetBrowseListingsVariablesBuilder {
  int limit;
  int offset;
  Optional<OrderDirection> _priceOrder = Optional.optional(orderDirectionDeserializer, enumSerializer);
  Optional<List<UniformSizeType>> _sizes = Optional.optional(listDeserializer((data) => UniformSizeType.values.byName(data)), listSerializer(enumSerializer));
  Optional<OwnerGenderType> _gender = Optional.optional((data) => OwnerGenderType.values.byName(data), enumSerializer);
  Optional<bool> _numbered = Optional.optional(nativeFromJson, nativeToJson);
  Optional<ItemConditionType> _condition = Optional.optional((data) => ItemConditionType.values.byName(data), enumSerializer);
  Optional<List<UniformSetType>> _setTypes = Optional.optional(listDeserializer((data) => UniformSetType.values.byName(data)), listSerializer(enumSerializer));
  String sportPrefix;
  List<UniformType> legacySports;
  String titleSearch;
  String sportSearch;
  List<UniformType> legacySearchSports;

  final FirebaseDataConnect _dataConnect;  GetBrowseListingsVariablesBuilder priceOrder(OrderDirection? t) {
   _priceOrder.value = t;
   return this;
  }
  GetBrowseListingsVariablesBuilder sizes(List<UniformSizeType>? t) {
   _sizes.value = t;
   return this;
  }
  GetBrowseListingsVariablesBuilder gender(OwnerGenderType? t) {
   _gender.value = t;
   return this;
  }
  GetBrowseListingsVariablesBuilder numbered(bool? t) {
   _numbered.value = t;
   return this;
  }
  GetBrowseListingsVariablesBuilder condition(ItemConditionType? t) {
   _condition.value = t;
   return this;
  }
  GetBrowseListingsVariablesBuilder setTypes(List<UniformSetType>? t) {
   _setTypes.value = t;
   return this;
  }

  GetBrowseListingsVariablesBuilder(this._dataConnect, {required  this.limit,required  this.offset,required  this.sportPrefix,required  this.legacySports,required  this.titleSearch,required  this.sportSearch,required  this.legacySearchSports,});
  Deserializer<GetBrowseListingsData> dataDeserializer = (dynamic json)  => GetBrowseListingsData.fromJson(jsonDecode(json));
  Serializer<GetBrowseListingsVariables> varsSerializer = (GetBrowseListingsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetBrowseListingsData, GetBrowseListingsVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetBrowseListingsData, GetBrowseListingsVariables> ref() {
    GetBrowseListingsVariables vars= GetBrowseListingsVariables(limit: limit,offset: offset,priceOrder: _priceOrder,sizes: _sizes,gender: _gender,numbered: _numbered,condition: _condition,setTypes: _setTypes,sportPrefix: sportPrefix,legacySports: legacySports,titleSearch: titleSearch,sportSearch: sportSearch,legacySearchSports: legacySearchSports,);
    return _dataConnect.query("GetBrowseListings", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetBrowseListingsListings {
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
  final GetBrowseListingsListingsSeller seller;
  final List<GetBrowseListingsListingsCover> cover;
  GetBrowseListingsListings.fromJson(dynamic json):
  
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
  seller = GetBrowseListingsListingsSeller.fromJson(json['seller']),
  cover = (json['cover'] as List<dynamic>)
        .map((e) => GetBrowseListingsListingsCover.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetBrowseListingsListings otherTyped = other as GetBrowseListingsListings;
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
    cover == otherTyped.cover;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, description.hashCode, price.hashCode, uniformType.hashCode, size.hashCode, setType.hashCode, previousOwnerGender.hashCode, hasAssignedNumber.hashCode, condition.hashCode, status.hashCode, seller.hashCode, cover.hashCode]);
  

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
    json['cover'] = cover.map((e) => e.toJson()).toList();
    return json;
  }

  GetBrowseListingsListings({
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
    required this.cover,
  });
}

@immutable
class GetBrowseListingsListingsSeller {
  final String id;
  final String fullName;
  final String? collegeOrFaculty;
  final EnumValue<VerificationStatus> verificationStatus;
  GetBrowseListingsListingsSeller.fromJson(dynamic json):
  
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

    final GetBrowseListingsListingsSeller otherTyped = other as GetBrowseListingsListingsSeller;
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

  GetBrowseListingsListingsSeller({
    required this.id,
    required this.fullName,
    this.collegeOrFaculty,
    required this.verificationStatus,
  });
}

@immutable
class GetBrowseListingsListingsCover {
  final String imageUrl;
  GetBrowseListingsListingsCover.fromJson(dynamic json):
  
  imageUrl = nativeFromJson<String>(json['imageUrl']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetBrowseListingsListingsCover otherTyped = other as GetBrowseListingsListingsCover;
    return imageUrl == otherTyped.imageUrl;
    
  }
  @override
  int get hashCode => imageUrl.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['imageUrl'] = nativeToJson<String>(imageUrl);
    return json;
  }

  GetBrowseListingsListingsCover({
    required this.imageUrl,
  });
}

@immutable
class GetBrowseListingsData {
  final List<GetBrowseListingsListings> listings;
  GetBrowseListingsData.fromJson(dynamic json):
  
  listings = (json['listings'] as List<dynamic>)
        .map((e) => GetBrowseListingsListings.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetBrowseListingsData otherTyped = other as GetBrowseListingsData;
    return listings == otherTyped.listings;
    
  }
  @override
  int get hashCode => listings.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['listings'] = listings.map((e) => e.toJson()).toList();
    return json;
  }

  GetBrowseListingsData({
    required this.listings,
  });
}

@immutable
class GetBrowseListingsVariables {
  final int limit;
  final int offset;
  late final Optional<OrderDirection>priceOrder;
  late final Optional<List<UniformSizeType>>sizes;
  late final Optional<OwnerGenderType>gender;
  late final Optional<bool>numbered;
  late final Optional<ItemConditionType>condition;
  late final Optional<List<UniformSetType>>setTypes;
  final String sportPrefix;
  final List<UniformType> legacySports;
  final String titleSearch;
  final String sportSearch;
  final List<UniformType> legacySearchSports;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetBrowseListingsVariables.fromJson(Map<String, dynamic> json):
  
  limit = nativeFromJson<int>(json['limit']),
  offset = nativeFromJson<int>(json['offset']),
  sportPrefix = nativeFromJson<String>(json['sportPrefix']),
  legacySports = (json['legacySports'] as List<dynamic>)
        .map((e) => UniformType.values.byName(e))
        .toList(),
  titleSearch = nativeFromJson<String>(json['titleSearch']),
  sportSearch = nativeFromJson<String>(json['sportSearch']),
  legacySearchSports = (json['legacySearchSports'] as List<dynamic>)
        .map((e) => UniformType.values.byName(e))
        .toList() {
  
  
  
  
    priceOrder = Optional.optional(orderDirectionDeserializer, enumSerializer);
    priceOrder.value = json['priceOrder'] == null ? null : OrderDirection.values.byName(json['priceOrder']);
  
  
    sizes = Optional.optional(listDeserializer((data) => UniformSizeType.values.byName(data)), listSerializer(enumSerializer));
    sizes.value = json['sizes'] == null ? null : (json['sizes'] as List<dynamic>)
        .map((e) => UniformSizeType.values.byName(e))
        .toList();
  
  
    gender = Optional.optional((data) => OwnerGenderType.values.byName(data), enumSerializer);
    gender.value = json['gender'] == null ? null : OwnerGenderType.values.byName(json['gender']);
  
  
    numbered = Optional.optional(nativeFromJson, nativeToJson);
    numbered.value = json['numbered'] == null ? null : nativeFromJson<bool>(json['numbered']);
  
  
    condition = Optional.optional((data) => ItemConditionType.values.byName(data), enumSerializer);
    condition.value = json['condition'] == null ? null : ItemConditionType.values.byName(json['condition']);
  
  
    setTypes = Optional.optional(listDeserializer((data) => UniformSetType.values.byName(data)), listSerializer(enumSerializer));
    setTypes.value = json['setTypes'] == null ? null : (json['setTypes'] as List<dynamic>)
        .map((e) => UniformSetType.values.byName(e))
        .toList();
  
  
  
  
  
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetBrowseListingsVariables otherTyped = other as GetBrowseListingsVariables;
    return limit == otherTyped.limit && 
    offset == otherTyped.offset && 
    priceOrder == otherTyped.priceOrder && 
    sizes == otherTyped.sizes && 
    gender == otherTyped.gender && 
    numbered == otherTyped.numbered && 
    condition == otherTyped.condition && 
    setTypes == otherTyped.setTypes && 
    sportPrefix == otherTyped.sportPrefix && 
    legacySports == otherTyped.legacySports && 
    titleSearch == otherTyped.titleSearch && 
    sportSearch == otherTyped.sportSearch && 
    legacySearchSports == otherTyped.legacySearchSports;
    
  }
  @override
  int get hashCode => Object.hashAll([limit.hashCode, offset.hashCode, priceOrder.hashCode, sizes.hashCode, gender.hashCode, numbered.hashCode, condition.hashCode, setTypes.hashCode, sportPrefix.hashCode, legacySports.hashCode, titleSearch.hashCode, sportSearch.hashCode, legacySearchSports.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['limit'] = nativeToJson<int>(limit);
    json['offset'] = nativeToJson<int>(offset);
    if(priceOrder.state == OptionalState.set) {
      json['priceOrder'] = priceOrder.toJson();
    }
    if(sizes.state == OptionalState.set) {
      json['sizes'] = sizes.toJson();
    }
    if(gender.state == OptionalState.set) {
      json['gender'] = gender.toJson();
    }
    if(numbered.state == OptionalState.set) {
      json['numbered'] = numbered.toJson();
    }
    if(condition.state == OptionalState.set) {
      json['condition'] = condition.toJson();
    }
    if(setTypes.state == OptionalState.set) {
      json['setTypes'] = setTypes.toJson();
    }
    json['sportPrefix'] = nativeToJson<String>(sportPrefix);
    json['legacySports'] = legacySports.map((e) => e.name).toList();
    json['titleSearch'] = nativeToJson<String>(titleSearch);
    json['sportSearch'] = nativeToJson<String>(sportSearch);
    json['legacySearchSports'] = legacySearchSports.map((e) => e.name).toList();
    return json;
  }

  GetBrowseListingsVariables({
    required this.limit,
    required this.offset,
    required this.priceOrder,
    required this.sizes,
    required this.gender,
    required this.numbered,
    required this.condition,
    required this.setTypes,
    required this.sportPrefix,
    required this.legacySports,
    required this.titleSearch,
    required this.sportSearch,
    required this.legacySearchSports,
  });
}

