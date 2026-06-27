class UserModel {
  final String userId;
  final String userName;
  final String profileImage;
  final bool isOnline;

  UserModel({
    required this.userId,
    required this.userName,
    required this.profileImage,
    required this.isOnline,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'],
      userName: json['userName'],
      profileImage: json['profileImage'],
      isOnline: json['isOnline'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'profileImage': profileImage,
      'isOnline': isOnline,
    };
  }
}