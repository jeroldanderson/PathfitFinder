part of 'generated.dart';

class DeleteListingImagesVariablesBuilder {
  String listingId;
  List<String> ids;

  final FirebaseDataConnect _dataConnect;
  DeleteListingImagesVariablesBuilder(this._dataConnect, {required  this.listingId,required  this.ids,});
  Deserializer<DeleteListingImagesData> dataDeserializer = (dynamic json)  => DeleteListingImagesData.fromJson(jsonDecode(json));
  Serializer<DeleteListingImagesVariables> varsSerializer = (DeleteListingImagesVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<DeleteListingImagesData, DeleteListingImagesVariables>> execute() {
    return ref().execute();
  }

  MutationRef<DeleteListingImagesData, DeleteListingImagesVariables> ref() {
    DeleteListingImagesVariables vars= DeleteListingImagesVariables(listingId: listingId,ids: ids,);
    return _dataConnect.mutation("DeleteListingImages", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class DeleteListingImagesData {
  final int listingImage_deleteMany;
  DeleteListingImagesData.fromJson(dynamic json):
  
  listingImage_deleteMany = nativeFromJson<int>(json['listingImage_deleteMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeleteListingImagesData otherTyped = other as DeleteListingImagesData;
    return listingImage_deleteMany == otherTyped.listingImage_deleteMany;
    
  }
  @override
  int get hashCode => listingImage_deleteMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['listingImage_deleteMany'] = nativeToJson<int>(listingImage_deleteMany);
    return json;
  }

  DeleteListingImagesData({
    required this.listingImage_deleteMany,
  });
}

@immutable
class DeleteListingImagesVariables {
  final String listingId;
  final List<String> ids;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  DeleteListingImagesVariables.fromJson(Map<String, dynamic> json):
  
  listingId = nativeFromJson<String>(json['listingId']),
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

    final DeleteListingImagesVariables otherTyped = other as DeleteListingImagesVariables;
    return listingId == otherTyped.listingId && 
    ids == otherTyped.ids;
    
  }
  @override
  int get hashCode => Object.hashAll([listingId.hashCode, ids.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['listingId'] = nativeToJson<String>(listingId);
    json['ids'] = ids.map((e) => nativeToJson<String>(e)).toList();
    return json;
  }

  DeleteListingImagesVariables({
    required this.listingId,
    required this.ids,
  });
}

