const List<String> kPathFitSports = [
  'Fitness',
  'Arnis',
  'Badminton',
  'Pickle Ball',
  'Spike Ball',
  'Swimming',
  'Table Tennis',
  'Taekwondo',
  'Track and Field',
  'Folk Dance',
  'Social Dance',
  'Philippine Games',
  'Adapted PE',
  'Basketball',
  'Beach Volleyball',
  'Football',
  'Futsal',
  'Handball',
  'Korfball',
  'Sepak Takraw',
  'Softball',
  'Volleyball',
];

/// "What's included" choices. Each maps to one UniformSetType in the database
/// (COMPLETE_SET, TOP_ONLY, BOTTOM_ONLY); see _setTypeToEnum in
/// marketplace_repository.dart. The Browse filter's "Separates" means
/// "Top only or Bottom only".
const List<String> kIncludedOptions = [
  'Complete set',
  'Top only',
  'Bottom only',
];

class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.price,
    required this.sport,
    required this.size,
    required this.wornBy,
    required this.condition,
    required this.images,
    this.number = '',
    this.included = 'Complete set',
    this.description = '',
    this.sellerName = 'Thomasian Seller',
    this.sellerCollege = '',
    this.sellerAvatarUrl,
    this.sellerVerified = false,
    this.owned = false,
    this.sold = false,
    this.reserved = false,
    this.deleted = false,
  });
  final String id,
      title,
      sport,
      size,
      wornBy,
      condition,
      number,
      included,
      description,
      sellerName,
      sellerCollege;
  final String? sellerAvatarUrl;
  final int price;
  final List<String> images;
  final bool sellerVerified, owned, sold, reserved, deleted;

  Listing copyWith({
    String? title,
    int? price,
    String? sport,
    String? size,
    String? wornBy,
    String? condition,
    String? number,
    String? included,
    String? description,
    String? sellerName,
    String? sellerCollege,
    String? sellerAvatarUrl,
    bool? sellerVerified,
    List<String>? images,
    bool? sold,
    bool? reserved,
    bool? deleted,
  }) => Listing(
    id: id,
    title: title ?? this.title,
    price: price ?? this.price,
    sport: sport ?? this.sport,
    size: size ?? this.size,
    wornBy: wornBy ?? this.wornBy,
    condition: condition ?? this.condition,
    number: number ?? this.number,
    included: included ?? this.included,
    description: description ?? this.description,
    sellerName: sellerName ?? this.sellerName,
    sellerCollege: sellerCollege ?? this.sellerCollege,
    sellerAvatarUrl: sellerAvatarUrl ?? this.sellerAvatarUrl,
    sellerVerified: sellerVerified ?? this.sellerVerified,
    images: images ?? this.images,
    owned: owned,
    sold: sold ?? this.sold,
    reserved: reserved ?? this.reserved,
    deleted: deleted ?? this.deleted,
  );
}

class ListingFilter {
  const ListingFilter({
    this.sport = 'All sports',
    this.wornBy = 'Any',
    this.sizes = const <String>{},
    this.number = 'Any',
    this.condition = 'Any',
    this.included = 'Any',
    this.sort = 'Newest',
  });
  final String sport, wornBy, number, condition, included, sort;
  final Set<String> sizes;

  ListingFilter copyWith({
    String? sport,
    Set<String>? sizes,
    String? wornBy,
    String? number,
    String? condition,
    String? included,
    String? sort,
  }) => ListingFilter(
    sport: sport ?? this.sport,
    sizes: sizes ?? this.sizes,
    wornBy: wornBy ?? this.wornBy,
    number: number ?? this.number,
    condition: condition ?? this.condition,
    included: included ?? this.included,
    sort: sort ?? this.sort,
  );

  bool matches(Listing l) =>
      !l.sold &&
      !l.reserved &&
      (sport == 'All sports' || l.sport == sport) &&
      (wornBy == 'Any' || l.wornBy == wornBy) &&
      (sizes.isEmpty || sizes.contains(l.size)) &&
      (number == 'Any' ||
          (number == 'With number' ? l.number.isNotEmpty : l.number.isEmpty)) &&
      (condition == 'Any' || l.condition == condition) &&
      (included == 'Any' ||
          l.included == included ||
          (included == 'Separates' && l.included != 'Complete set'));
}
