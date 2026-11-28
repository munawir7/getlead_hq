import 'asset_entity.dart';

/// Search box + Type / Status / Owner filters of the asset list.
class AssetFilter {
  final String query;
  final String? type;
  final AssetStatus? status;
  final String? owner;

  const AssetFilter({this.query = '', this.type, this.status, this.owner});

  bool get isEmpty => query.trim().isEmpty && type == null && status == null && owner == null;

  AssetFilter copyWith({
    String? query,
    String? Function()? type,
    AssetStatus? Function()? status,
    String? Function()? owner,
  }) {
    return AssetFilter(
      query: query ?? this.query,
      type: type != null ? type() : this.type,
      status: status != null ? status() : this.status,
      owner: owner != null ? owner() : this.owner,
    );
  }
}

/// One page of the asset list ("1–25 of 144").
class AssetPage {
  final List<AssetEntity> items;
  final int total;
  final int page;
  final int pageSize;

  const AssetPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  bool get hasMore => page * pageSize < total;
}

/// Values for the Type and Owner filter dropdowns.
class AssetFilterOptions {
  final List<String> types;
  final List<String> owners;

  const AssetFilterOptions({required this.types, required this.owners});
}
