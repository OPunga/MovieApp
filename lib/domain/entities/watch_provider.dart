class WatchProvider {
  final int providerId;
  final String providerName;
  final String logoPath;

  WatchProvider({
    required this.providerId,
    required this.providerName,
    required this.logoPath,
  });

  factory WatchProvider.fromJson(Map<String, dynamic> json) {
    return WatchProvider(
      providerId: json['provider_id'],
      providerName: json['provider_name'],
      logoPath: json['logo_path'],
    );
  }
}
